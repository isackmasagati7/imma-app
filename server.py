"""IMMA V17 local static preview server. Supabase operations run from the browser client."""
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlparse
import json, os
ROOT=Path(__file__).resolve().parent
class Handler(SimpleHTTPRequestHandler):
 def __init__(self,*a,**kw): super().__init__(*a,directory=str(ROOT),**kw)
 def do_GET(self):
  if urlparse(self.path).path=='/api/health':
   raw=json.dumps({'service':'imma-v17-local','status':'ok','supabase_auth':'browser-configured','ai':'deferred','marketplace':'deferred','business_profiles':'deferred','payments':'deferred','live_calls':False,'push_delivery':False}).encode()
   self.send_response(200); self.send_header('Content-Type','application/json; charset=utf-8'); self.send_header('Cache-Control','no-store'); self.send_header('Content-Length',str(len(raw))); self.end_headers(); self.wfile.write(raw); return
  return super().do_GET()
 def log_message(self,fmt,*args):
  if os.environ.get('IMMA_ACCESS_LOG')=='1': super().log_message(fmt,*args)
if __name__=='__main__':
 port=int(os.environ.get('PORT','8000')); print(f'IMMA V17 local preview: http://127.0.0.1:{port}'); ThreadingHTTPServer(('127.0.0.1',port),Handler).serve_forever()
