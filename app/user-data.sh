#!/bin/bash
set -e

dnf update -y
dnf install -y python3

mkdir -p /var/www/html

cat > /var/www/html/index.html << 'HTMLEOF'
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Cloud Lab</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            background: linear-gradient(135deg, #0f0c29, #302b63, #24243e);
            color: #fff;
        }
        .container { max-width: 700px; padding: 40px; }
        h1 { font-size: 2.5rem; text-align: center; margin-bottom: 30px; }
        .card {
            background: rgba(255,255,255,0.05);
            border: 1px solid rgba(255,255,255,0.1);
            border-radius: 12px;
            padding: 25px;
            margin: 15px 0;
            backdrop-filter: blur(10px);
        }
        .card h2 { font-size: 1.2rem; margin-bottom: 15px; color: #a78bfa; }
        .status { color: #4ade80; margin: 8px 0; }
        .status::before { content: "✓ "; }
        .label { color: #94a3b8; font-size: 0.85rem; }
        .value { color: #e2e8f0; font-family: monospace; }
        hr { border: none; border-top: 1px solid rgba(255,255,255,0.1); margin: 15px 0; }
        .footer { text-align: center; color: #64748b; font-size: 0.85rem; margin-top: 30px; }
    </style>
</head>
<body>
    <div class="container">
        <h1>☁️ Cloud Lab</h1>
        <div class="card">
            <h2>Serveur opérationnel</h2>
            <p class="status">Instance EC2 active (t2.micro)</p>
            <p class="status">VPC & networking configurés</p>
            <p class="status">Security group actif</p>
            <p class="status">User data exécuté avec succès</p>
        </div>
        <div class="card">
            <h2>Infrastructure</h2>
            <p><span class="label">Provider :</span> <span class="value">AWS</span></p>
            <p><span class="label">Région   :</span> <span class="value">eu-west-3 (Paris)</span></p>
            <p><span class="label">OS      :</span> <span class="value">Amazon Linux 2023</span></p>
            <p><span class="label">IaC     :</span> <span class="value">Terraform</span></p>
        </div>
        <div class="card">
            <h2>Concepts illustrés</h2>
            <p>Virtualisation • Réseau (VPC) • Stockage (EBS) • Sécurité (SG) • User data • Cloud computing</p>
        </div>
        <div class="footer">
            Lab créé avec Terraform — 2026
        </div>
    </div>
</body>
</html>
HTMLEOF

nohup python3 -m http.server 80 --directory /var/www/html > /var/log/webapp.log 2>&1 &
