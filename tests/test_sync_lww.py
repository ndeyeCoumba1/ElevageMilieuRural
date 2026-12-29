from datetime import datetime, timedelta, timezone

from app.models import Ferme, Utilisateur
from app.routers.sync import _upsert
from app.schemas import FermeSync
from app.security import hash_pin


def _register_and_token(client, telephone: str, nom: str = "Éleveur") -> tuple[str, str]:
    res = client.post(
        "/auth/register",
        json={"nom_utilisateur": nom, "telephone": telephone, "pin": "123456"},
    )
    assert res.status_code == 201
    data = res.json()
    return data["user_id"], data["access_token"]


def test_upsert_strategie_last_write_wins(db_session):
    db_session.add(
        Utilisateur(
            id="u-lww",
            nom_utilisateur="Test LWW",
            telephone="775550001",
            pin_hash=hash_pin("123456"),
            role="eleveur",
        )
    )
    db_session.commit()

    t0 = datetime(2026, 6, 1, 12, 0, tzinfo=timezone.utc)

    # 1. Création initiale
    item_initial = FermeSync(
        id="f-lww",
        nom_ferme="Ferme Initiale",
        type_ferme="Bovins",
        date_mise_a_jour=t0,
    )
    assert _upsert(db_session, Ferme, item_initial, {"id_eleveur": "u-lww"}) is True
    db_session.commit()

    # 2. Donnée plus ancienne -> ignorée
    item_ancien = FermeSync(
        id="f-lww",
        nom_ferme="Ferme Ancienne",
        type_ferme="Bovins",
        date_mise_a_jour=t0 - timedelta(minutes=10),
    )
    assert _upsert(db_session, Ferme, item_ancien, {"id_eleveur": "u-lww"}) is False
    assert db_session.get(Ferme, "f-lww").nom_ferme == "Ferme Initiale"

    # 3. Horodatage identique -> ignorée
    item_egal = FermeSync(
        id="f-lww",
        nom_ferme="Ferme Égale",
        type_ferme="Bovins",
        date_mise_a_jour=t0,
    )
    assert _upsert(db_session, Ferme, item_egal, {"id_eleveur": "u-lww"}) is False

    # 4. Donnée plus récente -> acceptée et mise à jour
    item_recent = FermeSync(
        id="f-lww",
        nom_ferme="Ferme Mise à Jour",
        type_ferme="Bovins",
        date_mise_a_jour=t0 + timedelta(minutes=10),
    )
    assert _upsert(db_session, Ferme, item_recent, {"id_eleveur": "u-lww"}) is True
    db_session.commit()
    assert db_session.get(Ferme, "f-lww").nom_ferme == "Ferme Mise à Jour"


def test_sync_push_hierarchique_et_pull_incremental(client):
    _, token = _register_and_token(client, "776660001", "Ousmane")
    now_iso = datetime.now(timezone.utc).isoformat()

    payload = {
        "fermes": [
            {
                "id": "ferme-1",
                "nom_ferme": "Ferme du Ferlo",
                "description": "Linguère, Louga",
                "type_ferme": "Bovins",
                "produit_lait": True,
                "date_mise_a_jour": now_iso,
            }
        ],
        "animaux": [
            {
                "id": "animal-1",
                "id_ferme": "ferme-1",
                "numero_boucle": "SN-101",
                "type_animal": "Bovins",
                "sexe": "Femelle",
                "race": "Gobra",
                "statut_sante": "Sain",
                "date_mise_a_jour": now_iso,
            }
        ],
        "naissances": [
            {
                "id": "naiss-1",
                "id_ferme": "ferme-1",
                "id_mere": "animal-1",
                "date_naissance": now_iso,
                "taille_portee": 1,
                "issue_naissance": "Vivant",
                "date_mise_a_jour": now_iso,
            }
        ],
        "productions_lait": [
            {
                "id": "lait-1",
                "id_ferme": "ferme-1",
                "id_animal": "animal-1",
                "date_traite": now_iso,
                "periode": "Matin",
                "quantite_litres": 12.5,
                "date_mise_a_jour": now_iso,
            }
        ],
        "vaccinations": [
            {
                "id": "vacc-1",
                "id_animal": "animal-1",
                "nom_vaccin": "PPCB",
                "date_vaccination": now_iso,
                "date_mise_a_jour": now_iso,
            }
        ],
    }

    push_res = client.post(
        "/sync/push", json=payload, headers={"Authorization": f"Bearer {token}"}
    )
    assert push_res.status_code == 200
    assert push_res.json()["acceptes"] == 5
    assert push_res.json()["ignores_plus_recents_cote_serveur"] == 0

    # Pull complet
    pull_all = client.get("/sync/pull", headers={"Authorization": f"Bearer {token}"})
    assert pull_all.status_code == 200
    data = pull_all.json()
    assert len(data["fermes"]) == 1
    assert len(data["animaux"]) == 1
    assert len(data["naissances"]) == 1
    assert len(data["productions_lait"]) == 1
    assert len(data["vaccinations"]) == 1

    # Pull incrémental depuis server_time -> aucune nouveauté
    pull_since = client.get(
        "/sync/pull",
        params={"since": data["server_time"]},
        headers={"Authorization": f"Bearer {token}"},
    )
    assert pull_since.status_code == 200
    assert pull_since.json()["fermes"] == []


def test_sync_push_interdit_ferme_autre_eleveur_403(client):
    _, token_a = _register_and_token(client, "777770001", "Éleveur A")
    _, token_b = _register_and_token(client, "777770002", "Éleveur B")
    now_iso = datetime.now(timezone.utc).isoformat()

    # Éleveur A crée sa ferme
    res_a = client.post(
        "/sync/push",
        json={
            "fermes": [
                {
                    "id": "ferme-a",
                    "nom_ferme": "Ferme A",
                    "type_ferme": "Ovins",
                    "date_mise_a_jour": now_iso,
                }
            ]
        },
        headers={"Authorization": f"Bearer {token_a}"},
    )
    assert res_a.status_code == 200

    # Éleveur B tente d'ajouter un animal dans la ferme de A -> 403
    res_b = client.post(
        "/sync/push",
        json={
            "animaux": [
                {
                    "id": "animal-intrus",
                    "id_ferme": "ferme-a",
                    "numero_boucle": "SN-999",
                    "type_animal": "Ovins",
                    "date_mise_a_jour": now_iso,
                }
            ]
        },
        headers={"Authorization": f"Bearer {token_b}"},
    )
    assert res_b.status_code == 403
