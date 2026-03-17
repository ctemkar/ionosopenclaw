#!/usr/bin/env python3
"""
Simple HTTP server for Happy Hours website.
Run this script and open http://localhost:8080 in your browser.
"""

import http.server
import socketserver
import os
import webbrowser
import sys

PORT = 8080
DIRECTORY = os.path.dirname(os.path.abspath(__file__))

class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=DIRECTORY, **kwargs)
    
    def end_headers(self):
        # Add CORS headers
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Cache-Control', 'no-cache, no-store, must-revalidate')
        self.send_header('Pragma', 'no-cache')
        self.send_header('Expires', '0')
        super().end_headers()

def main():
    os.chdir(DIRECTORY)
    
    print("=" * 60)
    print("Happy Hours Website Server")
    print("=" * 60)
    print(f"Serving directory: {DIRECTORY}")
    print(f"Server URL: http://localhost:{PORT}")
    print("=" * 60)
    print("\nFeatures available:")
    print("1. Interactive map with business locations")
    print("2. Filter by city (Bangkok/Mumbai)")
    print("3. Search functionality")
    print("4. Business cards with details")
    print("5. Geolocation support")
    print("6. Statistics dashboard")
    print("\nPress Ctrl+C to stop the server")
    print("=" * 60)
    
    # Try to open browser automatically
    try:
        webbrowser.open(f'http://localhost:{PORT}')
        print("\n✓ Browser opened automatically")
    except:
        print(f"\n⚠ Please open http://localhost:{PORT} in your browser")
    
    try:
        with socketserver.TCPServer(("", PORT), Handler) as httpd:
            print(f"\n✅ Server started on port {PORT}")
            print("✅ Serving Happy Hours website...")
            httpd.serve_forever()
    except OSError as e:
        if e.errno == 98:  # Address already in use
            print(f"\n❌ Port {PORT} is already in use.")
            print("Please close any other server using this port or use a different port.")
            sys.exit(1)
        else:
            raise
    except KeyboardInterrupt:
        print("\n\n✅ Server stopped.")
        sys.exit(0)

if __name__ == "__main__":
    main()