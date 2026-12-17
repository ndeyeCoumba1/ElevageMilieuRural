from collections import defaultdict
from datetime import datetime, timedelta, timezone
import uuid

from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import OAuth2PasswordRequestForm
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import Utilisateur
from app.schemas import LoginIn, RegisterIn, TokenOut
from app.security import create_access_token, hash_pin, verify_pin

router = APIRouter(prefix="/auth", tags=["Authentification"])

# Protection contre la force brute sur le PIN à 6 chiffres (5 essais max -> blocage 5 min)
MAX_TENTATIVES_PIN = 5
DUREE_BLOCAGE = timedelta(minutes=5)
_tentatives_echec: dict[str, list[datetime]] = defaultdict(list)


def _verifier_blocage(telephone: str) -> None:
    maintenant = datetime.now(timezone.utc)
    limite = maintenant - DUREE_BLOCAGE
    recentes = [t for t in _tentatives_echec[telephone] if t > limite]
    _tentatives_echec[telephone] = recentes
    if len(recentes) >= MAX_TENTATIVES_PIN:
        secondes_restantes = int((recentes[0] + DUREE_BLOCAGE - maintenant).total_seconds()) + 1
        raise HTTPException(
            status.HTTP_429_TOO_MANY_REQUESTS,
            f"Trop de tentatives incorrectes. Réessayez dans {secondes_restantes} secondes.",
        )


def _enregistrer_echec(telephone: str) -> None:
    _tentatives_echec[telephone].append(datetime.now(timezone.utc))


def _reinitialiser_echecs(telephone: str) -> None:
    _tentatives_echec.pop(telephone, None)


def _token(user: Utilisateur) -> TokenOut:
    return TokenOut(
        access_token=create_access_token(user.id, user.role),
        user_id=user.id,
        nom_utilisateur=user.nom_utilisateur,
        role=user.role,
    )


@router.post("/register", response_model=TokenOut, status_code=201)
def register(data: RegisterIn, db: Session = Depends(get_db)):
    """Inscription d'un éleveur (téléphone + PIN à 6 chiffres)."""
    if db.scalar(select(Utilisateur).where(Utilisateur.telephone == data.telephone)):
        raise HTTPException(status.HTTP_409_CONFLICT, "Ce numéro est déjà enregistré")
    user = Utilisateur(
        id=data.id or str(uuid.uuid4()),
        nom_utilisateur=data.nom_utilisateur,
        telephone=data.telephone,
        pin_hash=hash_pin(data.pin),
        role="eleveur",
        zone=data.zone,
    )
    db.add(user)
    db.commit()
    return _token(user)


@router.post("/login", response_model=TokenOut)
def login(data: LoginIn, db: Session = Depends(get_db)):
    _verifier_blocage(data.telephone)
    user = db.scalar(select(Utilisateur).where(Utilisateur.telephone == data.telephone))
    if not user or not verify_pin(data.pin, user.pin_hash):
        _enregistrer_echec(data.telephone)
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "Téléphone ou PIN incorrect")
    _reinitialiser_echecs(data.telephone)
    return _token(user)


@router.post("/login-form", include_in_schema=False)
def login_form(form: OAuth2PasswordRequestForm = Depends(), db: Session = Depends(get_db)):
    """Utilisé par le bouton « Authorize » de Swagger (username = téléphone)."""
    _verifier_blocage(form.username)
    user = db.scalar(select(Utilisateur).where(Utilisateur.telephone == form.username))
    if not user or not verify_pin(form.password, user.pin_hash):
        _enregistrer_echec(form.username)
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "Téléphone ou PIN incorrect")
    _reinitialiser_echecs(form.username)
    return {"access_token": create_access_token(user.id, user.role), "token_type": "bearer"}
