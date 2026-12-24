import sys
from pathlib import Path

sys.path.insert(
    0,
    str(Path(__file__).resolve().parents[1])
)

from app.app import app


def test_health():
    client = app.test_client()

    response = client.get("/health")

    assert response.status_code == 200
    assert response.json["status"] == "healthy"


def test_facilities():
    client = app.test_client()

    response = client.get("/api/facilities")

    assert response.status_code == 200
    assert len(response.json) == 3

    assert response.json[0]["name"] == "Coimbatore Solar Park"
    assert response.json[1]["name"] == "Madurai Solar Park"
    assert response.json[2]["name"] == "Tirunelveli Solar Park"


def test_total_generation():
    client = app.test_client()

    response = client.get("/api/summary")

    assert response.status_code == 200
    assert response.json["total_facilities"] == 3
    assert response.json["total_generation"] == 690
    assert response.json["offline_facilities"] == 1


def test_failure_detection(monkeypatch):
    client = app.test_client()

    monkeypatch.setenv("SIMULATE_FAILURE", "true")

    response = client.get("/health")

    assert response.status_code == 503
    assert response.json["status"] == "unhealthy"


def test_dashboard():
    client = app.test_client()

    response = client.get("/")

    assert response.status_code == 200
    assert b"GreenGrid Energy" in response.data