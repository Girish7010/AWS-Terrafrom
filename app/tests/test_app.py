import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))

from app import app  # noqa: E402

client = app.test_client()


def test_home():
    response = client.get("/")
    assert response.status_code == 200
    assert b"Hello" in response.data


def test_health():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.get_json() == {"status": "healthy"}


def test_db_check_skipped_without_db():
    response = client.get("/db-check")
    assert response.status_code == 200
    assert response.get_json()["db_connection"] == "skipped"
