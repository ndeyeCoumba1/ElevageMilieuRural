from fastapi import APIRouter, Depends
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import Animal, Ferme, Naissance, ProductionLait, Utilisateur, Vaccination
from app.security import require_role

# Superviseur : suivi et analyse globale (uniquement des GET en lecture seule)
router = APIRouter(
    prefix="/supervision",
    tags=["Supervision (lecture seule)"],
    dependencies=[Depends(require_role("superviseur"))],
)

STATUTS_MALADES = ("Malade", "malade", "Sick", "sick")


@router.get("/overview")
def overview(db: Session = Depends(get_db)):
    def n(model, *cond):
        return db.scalar(select(func.count()).select_from(model).where(*cond)) or 0

    litres_total = (
        db.scalar(
            select(func.coalesce(func.sum(ProductionLait.quantite_litres), 0.0)).where(
                ProductionLait.supprime.is_(False)
            )
        )
        or 0.0
    )

    return {
        "eleveurs": n(Utilisateur, Utilisateur.role == "eleveur"),
        "fermes": n(Ferme, Ferme.supprime.is_(False)),
        "fermes_laitieres": n(Ferme, Ferme.supprime.is_(False), Ferme.produit_lait.is_(True)),
        "animaux": n(Animal, Animal.supprime.is_(False)),
        "animaux_malades": n(
            Animal, Animal.supprime.is_(False), Animal.statut_sante.in_(STATUTS_MALADES)
        ),
        "naissances": n(Naissance, Naissance.supprime.is_(False)),
        "vaccinations": n(Vaccination, Vaccination.supprime.is_(False)),
        "litres_lait_total": round(float(litres_total), 2),
    }


@router.get("/par-zone")
def par_zone(db: Session = Depends(get_db)):
    """Nombre d'éleveurs, fermes et animaux par zone."""
    rows = db.execute(
        select(
            func.coalesce(Utilisateur.zone, "Non précisée").label("zone"),
            func.count(func.distinct(Utilisateur.id)).label("eleveurs"),
            func.count(func.distinct(Ferme.id)).label("fermes"),
            func.count(func.distinct(Animal.id)).label("animaux"),
        )
        .select_from(Utilisateur)
        .outerjoin(Ferme, Ferme.id_eleveur == Utilisateur.id)
        .outerjoin(Animal, Animal.id_ferme == Ferme.id)
        .where(Utilisateur.role == "eleveur")
        .group_by(func.coalesce(Utilisateur.zone, "Non précisée"))
    ).all()
    return [dict(r._mapping) for r in rows]


@router.get("/maladies")
def maladies(db: Session = Depends(get_db)):
    """Animaux malades par zone et par type : suivi des épidémies."""
    rows = db.execute(
        select(
            func.coalesce(Utilisateur.zone, "Non précisée").label("zone"),
            Animal.type_animal,
            func.count(Animal.id).label("malades"),
        )
        .join(Ferme, Ferme.id == Animal.id_ferme)
        .join(Utilisateur, Utilisateur.id == Ferme.id_eleveur)
        .where(Animal.supprime.is_(False), Animal.statut_sante.in_(STATUTS_MALADES))
        .group_by(func.coalesce(Utilisateur.zone, "Non précisée"), Animal.type_animal)
        .order_by(func.count(Animal.id).desc())
    ).all()
    return [dict(r._mapping) for r in rows]


@router.get("/carte")
def carte(db: Session = Depends(get_db)):
    """Fermes géolocalisées (GPS) pour affichage sur la carte."""
    rows = db.execute(
        select(
            Ferme.id,
            Ferme.nom_ferme,
            Ferme.latitude,
            Ferme.longitude,
            Ferme.type_ferme,
            Utilisateur.nom_utilisateur.label("eleveur"),
            Utilisateur.zone,
        )
        .join(Utilisateur, Utilisateur.id == Ferme.id_eleveur)
        .where(Ferme.supprime.is_(False), Ferme.latitude.is_not(None))
    ).all()
    return [dict(r._mapping) for r in rows]


@router.get("/eleveurs")
def eleveurs(db: Session = Depends(get_db)):
    rows = db.execute(
        select(
            Utilisateur.id,
            Utilisateur.nom_utilisateur,
            Utilisateur.telephone,
            Utilisateur.zone,
            Utilisateur.date_creation,
        ).where(Utilisateur.role == "eleveur")
    ).all()
    return [dict(r._mapping) for r in rows]


@router.get("/production-lait")
def production_lait_par_zone(db: Session = Depends(get_db)):
    """Production totale de lait (litres) par zone."""
    rows = db.execute(
        select(
            func.coalesce(Utilisateur.zone, "Non précisée").label("zone"),
            func.count(ProductionLait.id).label("nb_traites"),
            func.coalesce(func.sum(ProductionLait.quantite_litres), 0.0).label("total_litres"),
        )
        .join(Ferme, Ferme.id == ProductionLait.id_ferme)
        .join(Utilisateur, Utilisateur.id == Ferme.id_eleveur)
        .where(ProductionLait.supprime.is_(False))
        .group_by(func.coalesce(Utilisateur.zone, "Non précisée"))
        .order_by(func.sum(ProductionLait.quantite_litres).desc())
    ).all()
    return [dict(r._mapping) for r in rows]


@router.get("/repartition-especes")
def repartition_especes(db: Session = Depends(get_db)):
    """Répartition du cheptel par espèce animale."""
    rows = db.execute(
        select(
            func.coalesce(Animal.type_animal, "Autre").label("espece"),
            func.count(Animal.id).label("effectif"),
        )
        .where(Animal.supprime.is_(False))
        .group_by(func.coalesce(Animal.type_animal, "Autre"))
        .order_by(func.count(Animal.id).desc())
    ).all()
    return [dict(r._mapping) for r in rows]


@router.get("/couverture-vaccinale")
def couverture_vaccinale(db: Session = Depends(get_db)):
    """Nombre de vaccinations enregistrées par type de vaccin."""
    rows = db.execute(
        select(
            Vaccination.nom_vaccin.label("vaccin"),
            func.count(Vaccination.id).label("doses"),
        )
        .where(Vaccination.supprime.is_(False))
        .group_by(Vaccination.nom_vaccin)
        .order_by(func.count(Vaccination.id).desc())
    ).all()
    return [dict(r._mapping) for r in rows]
