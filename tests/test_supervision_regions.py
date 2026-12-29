from datetime import datetime, timezone

from app.models import Animal, Ferme, ProductionLait, Utilisateur
from app.routers.supervision import _extraire_region
from app.security import hash_pin


def test_extraire_region_senegal():
    assert _extraire_region("Keur Massar, Keur Massar, Dakar") == "Dakar"
    assert _extraire_region("Ferme pastorale, Linguère, Louga") == "Louga"
    assert _extraire_region("Position GPS (Thies)") == "Thiès"
    assert _extraire_region("Exploitation rurale", "Kaolack") == "Kaolack"
    assert _extraire_region("Position GPS") == "Non précisée"
    assert _extraire_region(None, None) == "Non précisée"


def test_supervision_overview_agrege_donnees_actives(client, db_session):
    now = datetime.now(timezone.utc)
    db_session.add_all(
        [
            Utilisateur(
                id="sup-test",
                nom_utilisateur="Superviseur",
                telephone="770001122",
                pin_hash=hash_pin("654321"),
                role="superviseur",
            ),
            Utilisateur(
                id="el-1",
                nom_utilisateur="Éleveur 1",
                telephone="770003344",
                pin_hash=hash_pin("123456"),
                role="eleveur",
                zone="Louga",
            ),
            Ferme(
                id="f-active",
                id_eleveur="el-1",
                nom_ferme="Ferme Active",
                description="Linguère, Louga",
                type_ferme="Bovins",
                produit_lait=True,
                supprime=False,
            ),
            Ferme(
                id="f-suppr",
                id_eleveur="el-1",
                nom_ferme="Ferme Supprimée",
                type_ferme="Bovins",
                produit_lait=True,
                supprime=True,
            ),
            Animal(
                id="a-sain",
                id_ferme="f-active",
                numero_boucle="SN-101",
                type_animal="Bovins",
                statut_sante="Sain",
                supprime=False,
            ),
            Animal(
                id="a-malade",
                id_ferme="f-active",
                numero_boucle="SN-102",
                type_animal="Bovins",
                statut_sante="Malade",
                supprime=False,
            ),
            ProductionLait(
                id="l-1",
                id_ferme="f-active",
                date_traite=now,
                periode="Matin",
                quantite_litres=15.5,
                supprime=False,
            ),
        ]
    )
    db_session.commit()

    login = client.post("/auth/login", json={"telephone": "770001122", "pin": "654321"})
    assert login.status_code == 200
    token = login.json()["access_token"]

    overview = client.get(
        "/supervision/overview", headers={"Authorization": f"Bearer {token}"}
    )
    assert overview.status_code == 200
    data = overview.json()
    assert data["eleveurs"] == 1
    assert data["fermes"] == 1
    assert data["fermes_laitieres"] == 1
    assert data["animaux"] == 2
    assert data["animaux_malades"] == 1
    assert data["litres_lait_total"] == 15.5
