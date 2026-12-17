"""Crée un compte Superviseur (suivi web en lecture seule). Usage :
    python -m scripts.creer_superviseur 770000000 123456 "Nom Superviseur"
"""
import sys
import uuid

from sqlalchemy import select

from app.database import Base, SessionLocal, engine
from app.models import Utilisateur
from app.security import hash_pin

Base.metadata.create_all(bind=engine)

telephone = sys.argv[1] if len(sys.argv) > 1 else "770000000"
pin = sys.argv[2] if len(sys.argv) > 2 else "123456"
nom = sys.argv[3] if len(sys.argv) > 3 else "Superviseur"

with SessionLocal() as db:
    if db.scalar(select(Utilisateur).where(Utilisateur.telephone == telephone)):
        print("Ce numéro existe déjà.")
    else:
        db.add(
            Utilisateur(
                id=str(uuid.uuid4()),
                nom_utilisateur=nom,
                telephone=telephone,
                pin_hash=hash_pin(pin),
                role="superviseur",
            )
        )
        db.commit()
        print(f"Superviseur créé : {telephone} / PIN {pin}")
