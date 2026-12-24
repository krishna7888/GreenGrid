from flask import Flask, jsonify, render_template, request
import json
import logging
import os
import time
import uuid
from pathlib import Path

app = Flask(__name__)

APP_VERSION = os.getenv("APP_VERSION", "1.0.0")

BASE_DIR = Path(__file__).resolve().parent
DATA_FILE = BASE_DIR / "data" / "facilities.json"

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s"
)

logger = logging.getLogger("greengrid")


def load_facilities():
    with open(DATA_FILE, "r", encoding="utf-8") as file:
        return json.load(file)


def get_summary(facilities):
    return {
        "total_facilities": len(facilities),
        "total_generation": sum(
            facility["generation"] for facility in facilities
        ),
        "offline_facilities": sum(
            facility["status"] == "Offline"
            for facility in facilities
        )
    }


@app.before_request
def before_request():
    request.start_time = time.perf_counter()
    request.request_id = str(uuid.uuid4())


@app.after_request
def after_request(response):
    duration_ms = (
        time.perf_counter() - request.start_time
    ) * 1000

    logger.info(
        "request_id=%s method=%s path=%s status=%s duration_ms=%.2f",
        request.request_id,
        request.method,
        request.path,
        response.status_code,
        duration_ms
    )

    response.headers["X-Request-ID"] = request.request_id

    return response


@app.route("/")
def dashboard():
    facilities = load_facilities()
    summary = get_summary(facilities)

    return render_template(
        "index.html",
        facilities=facilities,
        summary=summary,
        version=APP_VERSION
    )


@app.route("/api/facilities")
def facilities_api():
    return jsonify(load_facilities())


@app.route("/api/summary")
def summary_api():
    facilities = load_facilities()
    return jsonify(get_summary(facilities))


@app.route("/health")
def health():
    if os.getenv("SIMULATE_FAILURE", "false").lower() == "true":
        logger.error("Controlled application failure detected")

        return jsonify({
            "status": "unhealthy",
            "version": APP_VERSION
        }), 503

    try:
        load_facilities()

        return jsonify({
            "status": "healthy",
            "version": APP_VERSION
        }), 200

    except Exception:
        logger.exception("Application health check failed")

        return jsonify({
            "status": "unhealthy",
            "version": APP_VERSION
        }), 503


@app.route("/version")
def version():
    return jsonify({
        "application": "GreenGrid Energy Portal",
        "version": APP_VERSION
    })


@app.errorhandler(404)
def not_found(error):
    logger.warning("Requested resource not found")

    return jsonify({
        "error": "Resource not found"
    }), 404


@app.errorhandler(500)
def internal_error(error):
    logger.error("Internal application error")

    return jsonify({
        "error": "Internal server error"
    }), 500


if __name__ == "__main__":
    app.run(
        host="127.0.0.1",
        port=5000,
        debug=False
    )