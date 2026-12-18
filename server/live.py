"""Newroz shared booking service. Run behind HTTPS outside localhost."""
import threading, json, os, secrets, sqlite3, time
from pathlib import Path
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

zones = json.loads(Path(__file__).with_name('zones.json').read_text())
db = os.getenv('NEWROZ_DB', 'newroz-live.sqlite')
staff = os.getenv('NEWROZ_STAFF', '')
def setup():
    with sqlite3.connect(db) as c:
        c.executescript("""
        CREATE TABLE IF NOT EXISTS updates(id INTEGER PRIMARY KEY AUTOINCREMENT,data TEXT);
        CREATE TABLE IF NOT EXISTS holds(m TEXT,k TEXT,session TEXT,until_ms INTEGER,PRIMARY KEY(m,k));
        CREATE TABLE IF NOT EXISTS tickets(id INTEGER PRIMARY KEY AUTOINCREMENT,m TEXT,k TEXT,
        owner TEXT,code TEXT UNIQUE,data TEXT,used INTEGER,UNIQUE(m,k));
        CREATE INDEX IF NOT EXISTS owners ON tickets(owner);
        """)

def send_push(item):
    if not os.getenv('GOOGLE_APPLICATION_CREDENTIALS'):
        return
    try:
        import firebase_admin
        from firebase_admin import messaging
        try:
            firebase_admin.get_app()
        except ValueError:
            firebase_admin.initialize_app()
        phases={'Live':('Live','ڕاستەوخۆ','مباشر'),
                'Half-time':('Half-time','پشووی نێوان دوو نیوە','استراحة الشوطين'),
                'Full-time':('Full-time','کۆتایی یاری','نهاية المباراة')}
        for index,suffix in enumerate(('', '_ku','_ar')):
            title=f"{item['home']} {item['h']} – {item['a']} {item['away']}".replace('Newroz',('Newroz','نەورۆز','نوروز')[index])
            body=(phases[item['phase']][index]+' · '+item['note']).strip(' ·')
            messaging.send(messaging.Message(topic='newroz_scores'+suffix,
                notification=messaging.Notification(title=title,body=body)))
    except Exception as error:
        print('Push unavailable',type(error).__name__,flush=True)

class Conflict(Exception): pass

def run(action, body):
    c = sqlite3.connect(db,timeout=5)
    try:
        with c:
            c.execute('BEGIN IMMEDIATE')
            now = int(time.time()*1000)
            c.execute('DELETE FROM holds WHERE until_ms<=?',(now,))
            return perform(c.execute,action,body,now)
    finally:
        c.close()

def perform(q,a,b,now):
    m,s,o = b.get('match',''),b['session'],b['owner']
    if not all(isinstance(v,str) and 30<=len(v)<=128 for v in (s,o)):
        raise ValueError
    if a=='feed':
        return dict(items=[dict(json.loads(d),id=i) for i,d in q('SELECT id,data FROM updates ORDER BY id DESC LIMIT 100')])
    if a=='publish':
        if not staff or not secrets.compare_digest(staff,b.get('staff','')): raise PermissionError
        item={k:b[k] for k in ('match','home','away','kickoff','h','a','phase','note')}
        if not all(isinstance(item[k],str) and len(item[k])<=160 for k in ('home','away','phase','note','match')): raise ValueError
        if not all(type(item[k])==int and 0<=item[k]<=99 for k in ('h','a')): raise ValueError
        if type(item['kickoff'])!=int or not 0<item['kickoff']<4102444800000: raise ValueError
        if item['phase'] not in ('Live','Half-time','Full-time'): raise ValueError
        item['time']=now
        q('INSERT INTO updates(data) VALUES(?)',(json.dumps(item),))
        return dict(item=item)
    if a in ('scan','stats'):
        if not staff or not secrets.compare_digest(staff,b.get('staff','')):
            raise PermissionError
        if a=='stats':
            rows=q("""SELECT json_extract(data,'$.match_title'),sum(json_extract(data,'$.price')),
                   count(*),count(used),m FROM tickets GROUP BY m ORDER BY max(id) DESC""")
            return dict(rows=rows.fetchall())
        row=q('SELECT data,used FROM tickets WHERE code=? AND m=?',(b['code'],m)).fetchone()
        if not row: return {}
        if row[1] is None:
            q('UPDATE tickets SET used=? WHERE code=?',(now,b['code']))
        t=json.loads(row[0])
        t['phone']=''
        return dict(ticket=t,used=row[1])
    if a=='mine':
        return dict(tickets=[dict(json.loads(d),id=i,used=u) for i,d,u in
            q('SELECT id,data,used FROM tickets WHERE owner=? ORDER BY id DESC',(o,))])
    if a=='cancel':
        if not q("DELETE FROM tickets WHERE owner=? AND code=? AND used IS NULL AND json_extract(data,'$.kickoff')>?",(o,b['code'],now)).rowcount:
            raise Conflict
        return {}
    if not m or a not in ('hold','state','book'): raise ValueError
    existing=dict(q('SELECT k,until_ms FROM holds WHERE m=? AND session=?',(m,s)))
    if a=='hold':
        keys=b['keys']
        if len(keys)>6 or len(set(keys))!=len(keys): raise ValueError
        until=min(existing.values(),default=now+600000)
        q('DELETE FROM holds WHERE m=? AND session=?',(m,s))
        for k in keys:
            zone,r,n=k.split('-')
            rows,cols,_=zones[zone]
            if not(1<=int(r)<=rows and 1<=int(n)<=cols and k==f'{zone}-{int(r)}-{int(n)}'): raise ValueError
            if q('SELECT 1 FROM tickets WHERE m=? AND k=?',(m,k)).fetchone(): raise Conflict
            q('INSERT INTO holds VALUES(?,?,?,?)',(m,k,s,until))
    if a=='book':
        tickets=b['tickets']
        if not existing or len(existing)!=len(tickets): raise Conflict
        for t in tickets:
            z=t['section_id']
            k=f"{z}-{t['seat_row']}-{t['seat_number']}"
            if k not in existing or t['match_id']!=m or t['kickoff']<=now: raise Conflict
            t.update(price=zones[z][2],created_at=now)
            q('INSERT INTO tickets(m,k,owner,code,data) VALUES(?,?,?,?,?)',(m,k,o,t['code'],json.dumps(t)))
        q('DELETE FROM holds WHERE m=? AND session=?',(m,s))
    return dict(sold=[r[0] for r in q('SELECT k FROM tickets WHERE m=?',(m,))],
                held=[r[0] for r in q('SELECT k FROM holds WHERE m=? AND session<>?',(m,s))],
                left=q('SELECT coalesce(max(until_ms)-?,0) FROM holds WHERE m=? AND session=?',(now,m,s)).fetchone()[0])

class Handler(BaseHTTPRequestHandler):
    def do_POST(self):
        try:
            size=int(self.headers['Content-Length'])
            if not 0<size<=32768: raise ValueError
            result=run(self.path.strip('/'),json.loads(self.rfile.read(size)))
            if 'item' in result:
                threading.Thread(target=send_push,args=(result['item'],),daemon=True).start()
        except (Conflict,sqlite3.IntegrityError): return self.send_error(409)
        except PermissionError: return self.send_error(403)
        except (KeyError,ValueError,TypeError,AttributeError): return self.send_error(400)
        self.send_response(200)
        self.send_header('Content-Type','application/json')
        self.end_headers()
        self.wfile.write(json.dumps(result).encode())

if __name__=='__main__':
    setup()
    ThreadingHTTPServer((os.getenv('NEWROZ_HOST','127.0.0.1'),8787),Handler).serve_forever()
