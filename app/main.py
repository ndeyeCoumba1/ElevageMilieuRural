from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy import text

from app.database import Base, engine
from app.routers import auth, supervision, sync

Base.metadata.create_all(bind=engine)

# Migrations douces sur une base PostgreSQL existante
with engine.begin() as conn:
    conn.execute(
        text(
            "ALTER TABLE fermes ADD COLUMN IF NOT EXISTS produit_lait BOOLEAN NOT NULL DEFAULT FALSE"
        )
    )
    conn.execute(
        text(
            "UPDATE utilisateurs SET role = 'superviseur' WHERE role = 'observateur'"
        )
    )

app = FastAPI(
    title="API Élevage Milieu Rural",
    description="Synchronisation des données d'élevage (mobile) et supervision (web).",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:5173",
        "http://127.0.0.1:5173",
        "http://localhost:5174",
        "http://127.0.0.1:5174",
        "http://localhost:3000",
        "http://127.0.0.1:3000",
    ],  # React (Vite / CRA)
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth.router)
app.include_router(sync.router)
app.include_router(supervision.router)


@app.get("/", tags=["Santé"])
def racine():
    return {"status": "ok", "message": "API Élevage Milieu Rural"}
