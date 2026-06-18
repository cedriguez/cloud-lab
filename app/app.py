import http.server
import json
import os
import psycopg2

DB_HOST = os.environ['DB_HOST']
DB_NAME = os.environ['DB_NAME']
DB_USER = os.environ['DB_USER']
DB_PASS = os.environ['DB_PASS']


def get_db():
    return psycopg2.connect(
        host=DB_HOST, dbname=DB_NAME, user=DB_USER, password=DB_PASS
    )


def init_db():
    conn = get_db()
    cur = conn.cursor()
    cur.execute('''CREATE TABLE IF NOT EXISTS messages (
        id SERIAL PRIMARY KEY,
        content TEXT NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    )''')
    conn.commit()
    cur.close()
    conn.close()


def db_status():
    try:
        conn = get_db()
        conn.close()
        return True
    except Exception:
        return False


class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == '/':
            self.send_response(200)
            self.send_header('Content-Type', 'text/html; charset=utf-8')
            self.end_headers()
            self.wfile.write(self.render_page().encode('utf-8'))
        elif self.path == '/api/messages':
            self.send_response(200)
            self.send_header('Content-Type', 'application/json')
            self.send_header('Access-Control-Allow-Origin', '*')
            self.end_headers()
            self.wfile.write(json.dumps(self.get_messages()).encode())
        else:
            self.send_error(404)

    def do_POST(self):
        if self.path == '/api/messages':
            length = int(self.headers['Content-Length'])
            data = json.loads(self.rfile.read(length))
            self.add_message(data['content'])
            self.send_response(201)
            self.send_header('Access-Control-Allow-Origin', '*')
            self.end_headers()
        else:
            self.send_error(404)

    def do_OPTIONS(self):
        self.send_response(200)
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
        self.send_header('Access-Control-Allow-Headers', 'Content-Type')
        self.end_headers()

    def render_page(self):
        connected = db_status()
        msgs = self.get_messages() if connected else []

        status_badge = (
            '<span style="color:#4ade80">✔ Connecté</span>'
            if connected
            else '<span style="color:#f87171">✘ Déconnecté</span>'
        )

        rows_html = ''
        for m in msgs:
            rows_html += f'''<div class="msg">
                <div class="msg-text">{m['content']}</div>
                <div class="msg-date">{m['created_at']}</div>
            </div>'''
        if not rows_html:
            rows_html = '<p style="color:#64748b">Aucun message pour le moment.</p>'

        return f'''<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Cloud Lab — PostgreSQL dans Docker</title>
<style>
* {{ margin:0; padding:0; box-sizing:border-box; }}
body {{
    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
    min-height: 100vh; background: linear-gradient(135deg, #0f0c29, #302b63, #24243e);
    color: #fff; display: flex; align-items: center; justify-content: center;
}}
.container {{ max-width: 700px; width: 100%; padding: 30px; }}
h1 {{ text-align: center; font-size: 2rem; margin-bottom: 5px; }}
.badge {{ display: inline-block; background: rgba(255,255,255,0.08); border-radius: 20px;
    padding: 3px 12px; font-size: 0.75rem; color: #a78bfa; }}
.subtitle {{ text-align: center; color: #94a3b8; margin-bottom: 25px; font-size: 0.9rem; }}
.card {{
    background: rgba(255,255,255,0.05); border: 1px solid rgba(255,255,255,0.1);
    border-radius: 12px; padding: 25px; margin-bottom: 20px; backdrop-filter: blur(10px);
}}
.card h2 {{ font-size: 1.1rem; margin-bottom: 15px; color: #a78bfa; }}
.row {{ display: flex; justify-content: space-between; margin: 8px 0; }}
.label {{ color: #94a3b8; }} .value {{ font-family: monospace; }}
.msg {{
    background: rgba(255,255,255,0.03); border-radius: 8px; padding: 12px 15px;
    margin-bottom: 8px; border-left: 3px solid #a78bfa;
}}
.msg-text {{ color: #e2e8f0; }} .msg-date {{ color: #64748b; font-size: 0.8rem; margin-top: 4px; }}
form {{ display: flex; gap: 10px; }}
input[type="text"] {{
    flex: 1; padding: 10px 15px; border-radius: 8px; border: 1px solid rgba(255,255,255,0.2);
    background: rgba(255,255,255,0.05); color: #fff; font-size: 0.95rem;
}}
button {{
    padding: 10px 20px; border-radius: 8px; border: none; background: #a78bfa;
    color: #fff; font-weight: 600; cursor: pointer; font-size: 0.95rem;
}}
button:hover {{ background: #8b5cf6; }}
.footer {{ text-align: center; color: #64748b; font-size: 0.8rem; margin-top: 20px; }}
</style>
</head>
<body>
<div class="container">
    <h1>☁️ Cloud Lab <span class="badge">Docker</span></h1>
    <p class="subtitle">Application conteneurisée connectée à PostgreSQL sur RDS</p>

    <div class="card">
        <h2>Statut</h2>
        <div class="row"><span class="label">Base de données :</span> {status_badge}</div>
        <div class="row"><span class="label">Hôte :</span> <span class="value">{DB_HOST}</span></div>
        <div class="row"><span class="label">Base :</span> <span class="value">{DB_NAME}</span></div>
        <div class="row"><span class="label">Runtime :</span> <span class="value">Docker</span></div>
    </div>

    <div class="card">
        <h2>Ajouter un message</h2>
        <form id="msgForm" onsubmit="event.preventDefault(); submitMessage();">
            <input type="text" id="msgInput" placeholder="Écris un message..." required>
            <button type="submit">Envoyer</button>
        </form>
    </div>

    <div class="card">
        <h2>Messages <span style="color:#64748b;font-size:0.85rem">({len(msgs)})</span></h2>
        <div id="messages">{rows_html}</div>
    </div>

    <div class="footer">Docker sur EC2 — PostgreSQL RDS — Terraform — 2026</div>
</div>
<script>
async function submitMessage() {{
    const input = document.getElementById('msgInput');
    const content = input.value.trim();
    if (!content) return;
    await fetch('/api/messages', {{
        method: 'POST',
        headers: {{ 'Content-Type': 'application/json' }},
        body: JSON.stringify({{ content }})
    }});
    input.value = '';
    location.reload();
}}
</script>
</body>
</html>'''

    def get_messages(self):
        try:
            conn = get_db()
            cur = conn.cursor()
            cur.execute(
                "SELECT content, created_at FROM messages "
                "ORDER BY created_at DESC LIMIT 50"
            )
            rows = [
                {
                    "content": r[0],
                    "created_at": r[1].strftime('%Y-%m-%d %H:%M'),
                }
                for r in cur.fetchall()
            ]
            cur.close()
            conn.close()
            return rows
        except Exception:
            return []

    def add_message(self, content):
        try:
            conn = get_db()
            cur = conn.cursor()
            cur.execute("INSERT INTO messages (content) VALUES (%s)", (content,))
            conn.commit()
            cur.close()
            conn.close()
        except Exception:
            pass


if __name__ == '__main__':
    init_db()
    srv = http.server.HTTPServer(('0.0.0.0', 80), Handler)
    srv.serve_forever()
