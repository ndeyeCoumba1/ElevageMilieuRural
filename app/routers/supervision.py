from collections import defaultdict
import unicodedata

from fastapi import APIRouter, Depends
from sqlalchemy import func, literal_column, select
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
ESPECE_EXPR = func.coalesce(Animal.type_animal, literal_column("'Autre'"))

REGIONS_SENEGAL = (
    "Dakar",
    "Diourbel",
    "Fatick",
    "Kaffrine",
    "Kaolack",
    "Kédougou",
    "Kolda",
    "Louga",
    "Matam",
    "Saint-Louis",
    "Sédhiou",
    "Tambacounda",
    "Thiès",
    "Ziguinchor",
)


def _normaliser(texte: str) -> str:
    sans_accents = "".join(
        c for c in unicodedata.normalize("NFD", texte) if unicodedata.category(c) != "Mn"
    )
    return sans_accents.lower().strip()


_REGIONS_INDEX = [(_normaliser(r), r) for r in REGIONS_SENEGAL]


def _extraire_region(ferme_description: str | None, user_zone: str | None = None) -> str:
    """Extrait la région du Sénégal depuis la localisation d'une ferme (ex: 'Keur Massar, Keur Massar, Dakar')."""
    for brut in (ferme_description, user_zone):
        if not brut:
            continue
        propre = brut.replace("Position GPS", "").strip("() \t\n")
        if not propre or propre.lower() == "exploitation rurale":
            continue

        norm = _normaliser(propre)
        for reg_norm, reg_officielle in _REGIONS_INDEX:
            if reg_norm in norm:
                return reg_officielle

        if "," in propre:
            dernier = propre.split(",")[-1].strip("() ").strip()
            if dernier:
                return dernier
        return propre

    return "Non précisée"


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
    """Nombre d'éleveurs, fermes et animaux par région / zone."""
    stats: dict[str, dict[str, set[str]]] = defaultdict(
        lambda: {"eleveurs": set(), "fermes": set(), "animaux": set()}
    )

    fermes_rows = db.execute(
        select(Ferme.id, Ferme.id_eleveur, Ferme.description, Utilisateur.zone)
        .join(Utilisateur, Utilisateur.id == Ferme.id_eleveur)
        .where(Ferme.supprime.is_(False), Utilisateur.role == "eleveur")
    ).all()

    region_par_ferme: dict[str, str] = {}
    eleveurs_avec_ferme: set[str] = set()
    for fid, eid, desc, uzone in fermes_rows:
        region = _extraire_region(desc, uzone)
        region_par_ferme[fid] = region
        eleveurs_avec_ferme.add(eid)
        stats[region]["fermes"].add(fid)
        stats[region]["eleveurs"].add(eid)

    animaux_rows = db.execute(
        select(Animal.id, Animal.id_ferme).where(Animal.supprime.is_(False))
    ).all()
    for aid, fid in animaux_rows:
        region = region_par_ferme.get(fid)
        if region:
            stats[region]["animaux"].add(aid)

    sans_ferme = db.execute(
        select(Utilisateur.id, Utilisateur.zone).where(Utilisateur.role == "eleveur")
    ).all()
    for eid, uzone in sans_ferme:
        if eid not in eleveurs_avec_ferme:
            stats[_extraire_region(None, uzone)]["eleveurs"].add(eid)

    return sorted(
        [
            {
                "zone": region,
                "eleveurs": len(d["eleveurs"]),
                "fermes": len(d["fermes"]),
                "animaux": len(d["animaux"]),
            }
            for region, d in stats.items()
        ],
        key=lambda x: (-x["animaux"], -x["fermes"], x["zone"]),
    )


@router.get("/maladies")
def maladies(db: Session = Depends(get_db)):
    """Animaux malades par région / zone et par espèce : suivi des épidémies."""
    rows = db.execute(
        select(Ferme.description, Utilisateur.zone, Animal.type_animal)
        .select_from(Animal)
        .join(Ferme, Ferme.id == Animal.id_ferme)
        .join(Utilisateur, Utilisateur.id == Ferme.id_eleveur)
        .where(Animal.supprime.is_(False), Animal.statut_sante.in_(STATUTS_MALADES))
    ).all()

    compteur: dict[tuple[str, str], int] = defaultdict(int)
    for desc, uzone, espece in rows:
        region = _extraire_region(desc, uzone)
        compteur[(region, espece or "Autre")] += 1

    return sorted(
        [
            {"zone": region, "type_animal": espece, "malades": total}
            for (region, espece), total in compteur.items()
        ],
        key=lambda x: -x["malades"],
    )


@router.get("/carte")
def carte(db: Session = Depends(get_db)):
    """Fermes géolocalisées (GPS) pour affichage sur la carte."""
    rows = db.execute(
        select(
            Ferme.id,
            Ferme.nom_ferme,
            Ferme.description,
            Ferme.latitude,
            Ferme.longitude,
            Ferme.type_ferme,
            Utilisateur.nom_utilisateur.label("eleveur"),
            Utilisateur.zone,
        )
        .join(Utilisateur, Utilisateur.id == Ferme.id_eleveur)
        .where(Ferme.supprime.is_(False), Ferme.latitude.is_not(None))
    ).all()
    return [
        {
            "id": r.id,
            "nom_ferme": r.nom_ferme,
            "localisation": r.description,
            "latitude": r.latitude,
            "longitude": r.longitude,
            "type_ferme": r.type_ferme,
            "eleveur": r.eleveur,
            "zone": _extraire_region(r.description, r.zone),
        }
        for r in rows
    ]


@router.get("/eleveurs")
def eleveurs(db: Session = Depends(get_db)):
    fermes_rows = db.execute(
        select(Ferme.id_eleveur, Ferme.description).where(Ferme.supprime.is_(False))
    ).all()
    desc_par_eleveur: dict[str, str] = {}
    for eid, desc in fermes_rows:
        if eid not in desc_par_eleveur and desc:
            desc_par_eleveur[eid] = desc

    rows = db.execute(
        select(
            Utilisateur.id,
            Utilisateur.nom_utilisateur,
            Utilisateur.telephone,
            Utilisateur.zone,
            Utilisateur.date_creation,
        ).where(Utilisateur.role == "eleveur")
    ).all()
    return [
        {
            "id": r.id,
            "nom_utilisateur": r.nom_utilisateur,
            "telephone": r.telephone,
            "zone": _extraire_region(desc_par_eleveur.get(r.id), r.zone),
            "date_creation": r.date_creation,
        }
        for r in rows
    ]


@router.get("/production-lait")
def production_lait_par_zone(db: Session = Depends(get_db)):
    """Production totale de lait (litres) par région du Sénégal (depuis la localisation des fermes)."""
    rows = db.execute(
        select(
            ProductionLait.quantite_litres,
            Ferme.description,
            Utilisateur.zone,
        )
        .select_from(ProductionLait)
        .join(Ferme, Ferme.id == ProductionLait.id_ferme)
        .join(Utilisateur, Utilisateur.id == Ferme.id_eleveur)
        .where(ProductionLait.supprime.is_(False), Ferme.supprime.is_(False))
    ).all()

    totaux: dict[str, dict[str, float | int]] = defaultdict(
        lambda: {"nb_traites": 0, "total_litres": 0.0}
    )
    for litres, desc, uzone in rows:
        region = _extraire_region(desc, uzone)
        totaux[region]["nb_traites"] += 1
        totaux[region]["total_litres"] += float(litres or 0.0)

    return sorted(
        [
            {
                "zone": region,
                "nb_traites": int(d["nb_traites"]),
                "total_litres": round(float(d["total_litres"]), 2),
            }
            for region, d in totaux.items()
        ],
        key=lambda x: (-x["total_litres"], x["zone"]),
    )


@router.get("/repartition-especes")
def repartition_especes(db: Session = Depends(get_db)):
    """Répartition du cheptel par espèce animale."""
    rows = db.execute(
        select(
            ESPECE_EXPR.label("espece"),
            func.count(Animal.id).label("effectif"),
        )
        .where(Animal.supprime.is_(False))
        .group_by(ESPECE_EXPR)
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
