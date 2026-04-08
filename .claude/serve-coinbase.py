import http.server
import socketserver
import os

PORT = 3400
DIRECTORY = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "coinbase-news")

class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=DIRECTORY, **kwargs)

    def log_message(self, format, *args):
        print(f"[{self.address_string()}] {format % args}", flush=True)

with socketserver.TCPServer(("", PORT), Handler) as httpd:
    print(f"Serving {DIRECTORY} on http://localhost:{PORT}", flush=True)
    httpd.serve_forever()
