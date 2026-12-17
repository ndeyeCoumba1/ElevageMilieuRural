# Backend – API Élevage Milieu Rural (FastAPI + PostgreSQL)

## Installation (PowerShell, depuis le dossier Backend)
```powershell
python -m venv venv
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
copy .env.example .env
```

## Base de données PostgreSQL
Option Docker : `docker compose up -d`
Option locale : créer l'utilisateur `elevage` / mot de passe `elevage` et la base `elevage_db`, ou adapter `DATABASE_URL` dans `.env`.

## Lancer
```powershell
python -m scripts.creer_superviseur 770000000 123456 "Superviseur"
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```
Documentation interactive : http://localhost:8000/docs

## Rôles
- `eleveur` : s'inscrit depuis le mobile, synchronise ses données (`/sync/push`, `/sync/pull`).
- `superviseur` : suivi analytique en lecture seule (`/supervision/*`), aucune modification sur les données des éleveurs.

## Depuis l'émulateur Android
L'API est joignable à `http://10.0.2.2:8000`.
