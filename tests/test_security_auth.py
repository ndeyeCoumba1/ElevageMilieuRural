from app.models import Utilisateur
from app.security import hash_pin, verify_pin


def test_hash_et_verification_pin():
    hashed = hash_pin("123456")
    assert hashed != "123456"
    assert verify_pin("123456", hashed) is True
    assert verify_pin("654321", hashed) is False


def test_inscription_eleveur_et_doublon_409(client):
    payload = {
        "nom_utilisateur": "Moussa Diop",
        "telephone": "771112233",
        "pin": "123456",
        "zone": "Louga",
    }
    res1 = client.post("/auth/register", json=payload)
    assert res1.status_code == 201
    body = res1.json()
    assert body["role"] == "eleveur"
    assert body["access_token"]

    res2 = client.post("/auth/register", json=payload)
    assert res2.status_code == 409


def test_isolation_roles_eleveur_vs_superviseur(client, db_session):
    # Compte éleveur
    reg = client.post(
        "/auth/register",
        json={
            "nom_utilisateur": "Awa Ndiaye",
            "telephone": "772223344",
            "pin": "246810",
            "zone": "Thiès",
        },
    )
    assert reg.status_code == 201
    token_eleveur = reg.json()["access_token"]

    # L'éleveur peut synchroniser, mais ne peut pas accéder à la supervision
    assert client.get(
        "/sync/pull", headers={"Authorization": f"Bearer {token_eleveur}"}
    ).status_code == 200
    assert client.get(
        "/supervision/overview", headers={"Authorization": f"Bearer {token_eleveur}"}
    ).status_code == 403

    # Compte superviseur créé côté administration
    db_session.add(
        Utilisateur(
            id="sup-1",
            nom_utilisateur="Maye Fall",
            telephone="779998877",
            pin_hash=hash_pin("654321"),
            role="superviseur",
            zone="Dakar",
        )
    )
    db_session.commit()

    login_sup = client.post(
        "/auth/login", json={"telephone": "779998877", "pin": "654321"}
    )
    assert login_sup.status_code == 200
    token_sup = login_sup.json()["access_token"]

    # Le superviseur accède au tableau de bord, mais pas au /sync/push éleveur
    assert client.get(
        "/supervision/overview", headers={"Authorization": f"Bearer {token_sup}"}
    ).status_code == 200
    assert client.post(
        "/sync/push",
        json={},
        headers={"Authorization": f"Bearer {token_sup}"},
    ).status_code == 403


def test_limitation_tentatives_pin_429(client):
    client.post(
        "/auth/register",
        json={
            "nom_utilisateur": "Ibrahima Ba",
            "telephone": "773334455",
            "pin": "112233",
        },
    )

    for _ in range(5):
        res = client.post(
            "/auth/login", json={"telephone": "773334455", "pin": "000000"}
        )
        assert res.status_code == 401

    # 6e tentative bloquée temporairement
    bloque = client.post(
        "/auth/login", json={"telephone": "773334455", "pin": "112233"}
    )
    assert bloque.status_code == 429


def test_login_valide_reinitialise_compteur_echecs(client):
    client.post(
        "/auth/register",
        json={
            "nom_utilisateur": "Fatou Sow",
            "telephone": "774445566",
            "pin": "987654",
        },
    )

    # 3 échecs puis succès
    for _ in range(3):
        assert (
            client.post(
                "/auth/login", json={"telephone": "774445566", "pin": "000000"}
            ).status_code
            == 401
        )

    assert (
        client.post(
            "/auth/login", json={"telephone": "774445566", "pin": "987654"}
        ).status_code
        == 200
    )

    # Le compteur ayant été réinitialisé, 3 nouveaux échecs restent en 401 (pas 429)
    for _ in range(3):
        assert (
            client.post(
                "/auth/login", json={"telephone": "774445566", "pin": "000000"}
            ).status_code
            == 401
        )
