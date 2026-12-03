import os
import socket

from flask import Flask, jsonify

app = Flask(__name__)

# Filled in by Terraform (see infra/user_data.sh.tftpl) or your shell when running locally.
DB_HOST = os.getenv("DB_HOST", "")
DB_USER = os.getenv("DB_USER", "")
DB_PASS = os.getenv("DB_PASS", "")
DB_NAME = os.getenv("DB_NAME", "")


@app.route("/")
def home():
    return f"Hello from the Flask app on AWS! Served by {socket.gethostname()}\n"


@app.route("/health")
def health():
    """Used by the ALB health check. Keep it fast and DB-free."""
    return jsonify(status="healthy")


@app.route("/db-check")
def db_check():
    if not DB_HOST:
        return jsonify(db_connection="skipped", reason="DB_HOST not set"), 200

    import pymysql  # imported here so tests/local runs work without a database

    try:
        conn = pymysql.connect(
            host=DB_HOST,
            user=DB_USER,
            password=DB_PASS,
            database=DB_NAME,
            connect_timeout=3,
        )
        conn.close()
        return jsonify(db_connection="success")
    except Exception as exc:  # noqa: BLE001 - we want to show any error
        return jsonify(db_connection="failed", error=str(exc)), 500


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.getenv("PORT", "5000")))
