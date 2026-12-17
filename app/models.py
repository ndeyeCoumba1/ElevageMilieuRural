from datetime import datetime, timezone

from sqlalchemy import Boolean, DateTime, Float, ForeignKey, Integer, String, Text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.database import Base


def now_utc() -> datetime:
    return datetime.now(timezone.utc)


class Utilisateur(Base):
    """Rôles : 'eleveur' (mobile) ou 'superviseur' (web, suivi et analyse en lecture seule)."""

    __tablename__ = "utilisateurs"

    id: Mapped[str] = mapped_column(String(36), primary_key=True)
    nom_utilisateur: Mapped[str] = mapped_column(String(100))
    telephone: Mapped[str] = mapped_column(String(20), unique=True, index=True)
    pin_hash: Mapped[str] = mapped_column(String(255))
    role: Mapped[str] = mapped_column(String(20), default="eleveur")
    zone: Mapped[str | None] = mapped_column(String(100), nullable=True)
    date_creation: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now_utc)
    date_mise_a_jour: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now_utc)


class Ferme(Base):
    __tablename__ = "fermes"

    id: Mapped[str] = mapped_column(String(36), primary_key=True)
    id_eleveur: Mapped[str] = mapped_column(ForeignKey("utilisateurs.id"), index=True)
    nom_ferme: Mapped[str] = mapped_column(String(150))
    description: Mapped[str | None] = mapped_column(Text, nullable=True)
    latitude: Mapped[float | None] = mapped_column(Float, nullable=True)
    longitude: Mapped[float | None] = mapped_column(Float, nullable=True)
    superficie_totale: Mapped[float | None] = mapped_column(Float, nullable=True)
    type_ferme: Mapped[str | None] = mapped_column(String(50), nullable=True)
    produit_lait: Mapped[bool] = mapped_column(Boolean, default=False)
    supprime: Mapped[bool] = mapped_column(Boolean, default=False)
    date_mise_a_jour: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now_utc)
    date_serveur: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now_utc, index=True)

    eleveur: Mapped[Utilisateur] = relationship()


class Animal(Base):
    __tablename__ = "animaux"

    id: Mapped[str] = mapped_column(String(36), primary_key=True)
    id_ferme: Mapped[str] = mapped_column(ForeignKey("fermes.id"), index=True)
    numero_boucle: Mapped[str] = mapped_column(String(50))
    type_animal: Mapped[str] = mapped_column(String(50))
    sexe: Mapped[str | None] = mapped_column(String(10), nullable=True)
    race: Mapped[str | None] = mapped_column(String(100), nullable=True)
    date_naissance: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
    id_mere: Mapped[str | None] = mapped_column(String(36), nullable=True)
    id_pere: Mapped[str | None] = mapped_column(String(36), nullable=True)
    statut_sante: Mapped[str | None] = mapped_column(String(50), nullable=True)
    poids: Mapped[float | None] = mapped_column(Float, nullable=True)
    supprime: Mapped[bool] = mapped_column(Boolean, default=False)
    date_mise_a_jour: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now_utc)
    date_serveur: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now_utc, index=True)

    ferme: Mapped[Ferme] = relationship()


class Vaccination(Base):
    __tablename__ = "vaccinations"

    id: Mapped[str] = mapped_column(String(36), primary_key=True)
    id_animal: Mapped[str] = mapped_column(ForeignKey("animaux.id"), index=True)
    nom_vaccin: Mapped[str] = mapped_column(String(150))
    date_vaccination: Mapped[datetime] = mapped_column(DateTime(timezone=True))
    date_prochain_vaccination: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )
    nom_veterinaire: Mapped[str | None] = mapped_column(String(150), nullable=True)
    supprime: Mapped[bool] = mapped_column(Boolean, default=False)
    date_mise_a_jour: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now_utc)
    date_serveur: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now_utc, index=True)

    animal: Mapped[Animal] = relationship()


class Naissance(Base):
    __tablename__ = "naissances"

    id: Mapped[str] = mapped_column(String(36), primary_key=True)
    id_ferme: Mapped[str] = mapped_column(ForeignKey("fermes.id"), index=True)
    id_mere: Mapped[str] = mapped_column(String(36))
    date_naissance: Mapped[datetime] = mapped_column(DateTime(timezone=True))
    taille_portee: Mapped[int] = mapped_column(Integer, default=1)
    issue_naissance: Mapped[str | None] = mapped_column(String(50), nullable=True)
    supprime: Mapped[bool] = mapped_column(Boolean, default=False)
    date_mise_a_jour: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now_utc)
    date_serveur: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now_utc, index=True)

    ferme: Mapped[Ferme] = relationship()


class ProductionLait(Base):
    __tablename__ = "productions_lait"

    id: Mapped[str] = mapped_column(String(36), primary_key=True)
    id_ferme: Mapped[str] = mapped_column(ForeignKey("fermes.id"), index=True)
    id_animal: Mapped[str | None] = mapped_column(String(36), nullable=True, index=True)
    date_traite: Mapped[datetime] = mapped_column(DateTime(timezone=True))
    periode: Mapped[str] = mapped_column(String(20), default="Matin")
    quantite_litres: Mapped[float] = mapped_column(Float)
    destination: Mapped[str | None] = mapped_column(String(50), nullable=True)
    observations: Mapped[str | None] = mapped_column(Text, nullable=True)
    supprime: Mapped[bool] = mapped_column(Boolean, default=False)
    date_mise_a_jour: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now_utc)
    date_serveur: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=now_utc, index=True)

    ferme: Mapped[Ferme] = relationship()
