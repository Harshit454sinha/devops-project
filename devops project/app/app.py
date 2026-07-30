import os
from datetime import datetime

from flask import Flask, jsonify, render_template

app = Flask(__name__)


@app.route("/")
def home():
    return render_template(
        "index.html",
        app_name="DevOps CI/CD Demo",
        version=os.getenv("APP_VERSION", "1.0.0"),
        environment=os.getenv("APP_ENV", "development"),
        hostname=os.getenv("HOSTNAME", "local"),
    )


@app.route("/health")
def health():
    return jsonify(
        {
            "status": "healthy",
            "timestamp": datetime.utcnow().isoformat() + "Z",
            "service": "devops-cicd-flask-app",
        }
    ), 200


@app.route("/api/info")
def info():
    return jsonify(
        {
            "application": "DevOps CI/CD Pipeline Automation",
            "stack": ["Python", "Flask", "Docker", "Jenkins", "Kubernetes", "AWS EC2"],
            "version": os.getenv("APP_VERSION", "1.0.0"),
            "environment": os.getenv("APP_ENV", "development"),
        }
    )


if __name__ == "__main__":
    port = int(os.getenv("PORT", 5000))
    app.run(host="0.0.0.0", port=port, debug=False)
