from datetime import datetime, timezone

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import select
from sqlalchemy.orm import Session

from app import models, schemas
from app.database import get_db
from app.models import Animal, Ferme, Naissance, ProductionLait, Utilisateur, Vaccination
from app.security import require_role

router = APIRouter(prefix="/sync", tags=["Synchronisation mobile"])
eleveur_only = require_role("eleveur")


def _upsert(db: Session, model, item, extra: dict) -> bool:
    """Insère ou met à jour. Last-write-wins sur date_mise_a_jour.
    Retourne True si accepté, False si le serveur a une version plus récente."""
    data = item.model_dump(exclude={"id_eleveur"} if model is Ferme else set())
    data.update(extra)
    existing = db.get(model, item.id)
    if existing is None:
        db.add(model(**data, date_serveur=datetime.now(timezone.utc)))
        return True
    ancienne = existing.date_mise_a_jour
    if ancienne.tzinfo is None:
        ancienne = ancienne.replace(tzinfo=timezone.utc)
    nouvelle = item.date_mise_a_jour
    if nouvelle.tzinfo is None:
        nouvelle = nouvelle.replace(tzinfo=timezone.utc)
    if nouvelle <= ancienne:
        return False
    for k, v in data.items():
        setattr(existing, k, v)
    existing.date_serveur = datetime.now(timezone.utc)
    return True


def _fermes_ids(db: Session, user: Utilisateur) -> set[str]:
    return set(db.scalars(select(Ferme.id).where(Ferme.id_eleveur == user.id)))


@router.post("/push", response_model=schemas.SyncPushOut)
def push(
    payload: schemas.SyncPayload,
    db: Session = Depends(get_db),
    user: Utilisateur = Depends(eleveur_only),
):
    """Reçoit les enregistrements créés/modifiés hors-ligne par l'éleveur."""
    ok = ignores = 0

    def count(accepted: bool):
        nonlocal ok, ignores
        ok, ignores = (ok + 1, ignores) if accepted else (ok, ignores + 1)

    # Ordre important : fermes -> animaux -> vaccinations / naissances
    for f in payload.fermes:
        existing = db.get(Ferme, f.id)
        if existing and existing.id_eleveur != user.id:
            raise HTTPException(403, f"Ferme {f.id} appartient à un autre éleveur")
        count(_upsert(db, Ferme, f, {"id_eleveur": user.id}))
    db.flush()

    mes_fermes = _fermes_ids(db, user)
    for a in payload.animaux:
        if a.id_ferme not in mes_fermes:
            raise HTTPException(403, f"Ferme {a.id_ferme} non autorisée")
        count(_upsert(db, Animal, a, {}))
    for n in payload.naissances:
        if n.id_ferme not in mes_fermes:
            raise HTTPException(403, f"Ferme {n.id_ferme} non autorisée")
        count(_upsert(db, Naissance, n, {}))
    for pl in payload.productions_lait:
        if pl.id_ferme not in mes_fermes:
            raise HTTPException(403, f"Ferme {pl.id_ferme} non autorisée")
        count(_upsert(db, ProductionLait, pl, {}))
    db.flush()

    mes_animaux = set(
        db.scalars(select(Animal.id).where(Animal.id_ferme.in_(mes_fermes)))
    ) if mes_fermes else set()
    for v in payload.vaccinations:
        if v.id_animal not in mes_animaux:
            raise HTTPException(403, f"Animal {v.id_animal} non autorisé")
        count(_upsert(db, Vaccination, v, {}))

    db.commit()
    return schemas.SyncPushOut(
        acceptes=ok,
        ignores_plus_recents_cote_serveur=ignores,
        server_time=datetime.now(timezone.utc),
    )


@router.get("/pull", response_model=schemas.SyncPullOut)
def pull(
    since: datetime | None = None,
    db: Session = Depends(get_db),
    user: Utilisateur = Depends(eleveur_only),
):
    """Retourne les données de l'éleveur modifiées depuis `since` (ISO 8601)."""
    def depuis(model):
        return [model.date_serveur > since] if since else []

    fermes = db.scalars(
        select(Ferme).where(Ferme.id_eleveur == user.id, *depuis(Ferme))
    ).all()
    ids = _fermes_ids(db, user)
    animaux = db.scalars(
        select(Animal).where(Animal.id_ferme.in_(ids), *depuis(Animal))
    ).all() if ids else []
    naissances = db.scalars(
        select(Naissance).where(Naissance.id_ferme.in_(ids), *depuis(Naissance))
    ).all() if ids else []
    animal_ids = set(db.scalars(select(Animal.id).where(Animal.id_ferme.in_(ids)))) if ids else set()
    vaccinations = db.scalars(
        select(Vaccination).where(Vaccination.id_animal.in_(animal_ids), *depuis(Vaccination))
    ).all() if animal_ids else []
    productions_lait = db.scalars(
        select(ProductionLait).where(ProductionLait.id_ferme.in_(ids), *depuis(ProductionLait))
    ).all() if ids else []

    return schemas.SyncPullOut(
        fermes=fermes,
        animaux=animaux,
        naissances=naissances,
        vaccinations=vaccinations,
        productions_lait=productions_lait,
        server_time=datetime.now(timezone.utc),
    )
