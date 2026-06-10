#!/bin/bash -eu
# Serves the current dir with the wasm MIME type and no-store (Safari caches
# main.wasm otherwise). Usage: ./run_web.sh [port]
[ -f main.wasm ] || ./build.sh
python3 -u - "${1:-8080}" <<'PY'
import http.server, socketserver, sys
http.server.SimpleHTTPRequestHandler.extensions_map.update({".wasm": "application/wasm"})
class H(http.server.SimpleHTTPRequestHandler):
	def end_headers(self):
		self.send_header("Cache-Control", "no-store")
		super().end_headers()
port = int(sys.argv[1])
print(f"http://localhost:{port}/")
socketserver.TCPServer(("127.0.0.1", port), H).serve_forever()
PY
