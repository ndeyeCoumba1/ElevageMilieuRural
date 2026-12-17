from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field


# ---------- Auth ----------
class RegisterIn(BaseModel):
    id: str | None = None
    nom_utilisateur: str
    telephone: str = Field(min_length=8, max_length=20)
    pin: str = Field(pattern=r"^\d{6}$")
    zone: str | None = None


class LoginIn(BaseModel):
    telephone: str
    pin: str


class TokenOut(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user_id: str
    nom_utilisateur: str
    role: str


# ---------- Enregistrements (clés identiques au mobile) ----------
class _Base(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: str
    date_mise_a_jour: datetime
    supprime: bool = False


class FermeSync(_Base):
    id_eleveur: str | None = None
    nom_ferme: str
    description: str | None = None
    latitude: float | None = None
    longitude: float | None = None
    superficie_totale: float | None = None
    type_ferme: str | None = None
    produit_lait: bool = False


class AnimalSync(_Base):
    id_ferme: str
    numero_boucle: str
    type_animal: str
    sexe: str | None = None
    race: str | None = None
    date_naissance: datetime | None = None
    id_mere: str | None = None
    id_pere: str | None = None
    statut_sante: str | None = None
    poids: float | None = None


class VaccinationSync(_Base):
    id_animal: str
    nom_vaccin: str
    date_vaccination: datetime
    date_prochain_vaccination: datetime | None = None
    nom_veterinaire: str | None = None


class NaissanceSync(_Base):
    id_ferme: str
    id_mere: str
    date_naissance: datetime
    taille_portee: int = 1
    issue_naissance: str | None = None


class ProductionLaitSync(_Base):
    id_ferme: str
    id_animal: str | None = None
    date_traite: datetime
    periode: str = "Matin"
    quantite_litres: float
    destination: str | None = None
    observations: str | None = None


class SyncPayload(BaseModel):
    fermes: list[FermeSync] = []
    animaux: list[AnimalSync] = []
    vaccinations: list[VaccinationSync] = []
    naissances: list[NaissanceSync] = []
    productions_lait: list[ProductionLaitSync] = []


class SyncPullOut(SyncPayload):
    server_time: datetime


class SyncPushOut(BaseModel):
    acceptes: int
    ignores_plus_recents_cote_serveur: int
    server_time: datetime
