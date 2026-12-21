#!/usr/bin/env python3
"""Rahbar Logistics demo API + operations dashboard for the AntonX AWS architecture capstone.

Endpoints used by the AWS tasks (health, release, canary and photo upload) are kept
compatible. Shipment data is dummy demo data held in memory, so the dashboard is
useful for ALB, canary, scaling and graceful-drain tests without a real database.
"""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlparse, parse_qs
from datetime import datetime, timedelta, timezone
import json, os, socket, time, logging, subprocess, re, threading, copy
try:
    import psycopg
except ImportError:
    psycopg = None

VERSION = os.getenv("APP_VERSION", "v1.0.0")
PORT = int(os.getenv("PORT", "8080"))
SERVICE = "rahbar-tracking-api"
STARTED = datetime.now(timezone.utc)
_log_format = "%(asctime)s %(levelname)s %(message)s"
try:
    logging.basicConfig(filename=os.getenv("LOG_FILE", "./rahbar-api.log"), level=logging.INFO,
                        format=_log_format)
except OSError:
    logging.basicConfig(level=logging.INFO, format=_log_format)

STATUS_FLOW = {
    "Booked": ["Picked up", "Delayed"],
    "Picked up": ["In transit", "Delayed"],
    "In transit": ["Out for delivery", "Delayed"],
    "Out for delivery": ["Delivered", "Delayed"],
    "Delayed": ["In transit"],
    "Delivered": [],
}
STATUS_ORDER = ["Booked", "Picked up", "In transit", "Out for delivery", "Delivered", "Delayed"]

CITIES = [
    {"name": "Peshawar", "province": "Khyber Pakhtunkhwa", "zone": 0},
    {"name": "Abbottabad", "province": "Khyber Pakhtunkhwa", "zone": 0},
    {"name": "Mingora", "province": "Khyber Pakhtunkhwa", "zone": 0},
    {"name": "Islamabad", "province": "Islamabad Capital Territory", "zone": 1},
    {"name": "Rawalpindi", "province": "Punjab", "zone": 1},
    {"name": "Lahore", "province": "Punjab", "zone": 1},
    {"name": "Faisalabad", "province": "Punjab", "zone": 1},
    {"name": "Multan", "province": "Punjab", "zone": 2},
    {"name": "Sukkur", "province": "Sindh", "zone": 2},
    {"name": "Karachi", "province": "Sindh", "zone": 3},
    {"name": "Hyderabad", "province": "Sindh", "zone": 3},
    {"name": "Quetta", "province": "Balochistan", "zone": 3},
]
CITY_BY_NAME = {c["name"]: c for c in CITIES}
SERVICES = {
    "Standard": {"label": "Standard", "hours": 24, "multiplier": 1.0},
    "Express": {"label": "Express", "hours": 12, "multiplier": 1.8},
    "Same-day": {"label": "Same-day", "hours": 6, "multiplier": 2.6},
    "COD": {"label": "Cash on delivery", "hours": 30, "multiplier": 1.1},
}

SEED = [
    ("RB-2026-1041", "Ayesha Traders", "Bilal Khan", "Peshawar", "Islamabad", "Express", 2.4, 0, "Out for delivery", 8),
    ("RB-2026-1042", "Khyber Textiles", "Rehman Store", "Peshawar", "Lahore", "Standard", 12.5, 18500, "In transit", 14),
    ("RB-2026-1043", "Imran Electronics", "Sana Mobile Hub", "Peshawar", "Karachi", "Express", 1.8, 0, "In transit", 11),
    ("RB-2026-1044", "Frontier Foods", "Green Mart", "Peshawar", "Abbottabad", "Standard", 5.0, 4200, "Delivered", 30),
    ("RB-2026-1045", "Pak Pharma", "City Care Pharmacy", "Islamabad", "Peshawar", "Express", 0.9, 0, "Delivered", 26),
    ("RB-2026-1046", "Hamza Books", "University Library", "Peshawar", "Mingora", "Standard", 3.2, 0, "Delayed", 22),
    ("RB-2026-1047", "Zarai Seeds", "Kisan Supply", "Multan", "Peshawar", "Standard", 8.0, 9600, "In transit", 16),
    ("RB-2026-1048", "Noor Garments", "Fashion Point", "Lahore", "Peshawar", "COD", 4.6, 12750, "Booked", 2),
    ("RB-2026-1049", "Swat Honey Co", "Organic Bazaar", "Mingora", "Islamabad", "Express", 1.5, 0, "Picked up", 4),
    ("RB-2026-1050", "Quetta Dry Fruits", "Peshawar Bazaar", "Quetta", "Peshawar", "Standard", 6.2, 8000, "Delayed", 28),
    ("RB-2026-1051", "Techno Hub", "Smart Computers", "Karachi", "Peshawar", "Express", 2.1, 0, "Delivered", 34),
    ("RB-2026-1052", "Rehman Sweets", "Family Orders", "Peshawar", "Rawalpindi", "Same-day", 1.2, 0, "Delivered", 20),
    ("RB-2026-1053", "Silk Route Carpets", "Home Decor", "Peshawar", "Faisalabad", "Standard", 9.4, 22000, "In transit", 19),
    ("RB-2026-1054", "City Optics", "Vision Care", "Islamabad", "Quetta", "Express", 0.7, 0, "Booked", 1),
    ("RB-2026-1055", "Dera Furniture", "Guest House", "Peshawar", "Hyderabad", "Standard", 15.0, 14500, "Booked", 3),
    ("RB-2026-1056", "Al-Noor Dairy", "Fresh Corner", "Peshawar", "Sukkur", "Express", 4.0, 5600, "Out for delivery", 9),
]

LOCK = threading.Lock()
NEXT_SEQ = [1057]
SHIPMENTS = []
DB_CONFIGURED = bool(os.getenv("DB_HOST")) and psycopg is not None


def db_connect():
    return psycopg.connect(
        host=os.getenv("DB_HOST"),
        port=int(os.getenv("DB_PORT", "5432")),
        dbname=os.getenv("DB_NAME", "rahbar"),
        user=os.getenv("DB_USER", "rahbar_admin"),
        password=os.getenv("DB_PASSWORD", ""),
        sslmode=os.getenv("DB_SSLMODE", "require"),
        connect_timeout=5,
    )


def db_ensure_schema(conn):
    with conn.cursor() as cur:
        cur.execute("""
            CREATE TABLE IF NOT EXISTS shipments (
                id   TEXT PRIMARY KEY,
                data JSONB NOT NULL
            )
        """)
        cur.execute("CREATE INDEX IF NOT EXISTS shipments_created_idx ON shipments ((data->>'created_at') DESC)")
    conn.commit()


def db_rows(conn):
    with conn.cursor() as cur:
        cur.execute("SELECT data FROM shipments ORDER BY (data->>'created_at') DESC, id DESC")
        return [dict(row[0]) for row in cur.fetchall()]


def db_seed_if_empty(conn):
    with conn.cursor() as cur:
        cur.execute("SELECT COUNT(*) FROM shipments")
        count = cur.fetchone()[0]
        if count == 0:
            for row in SEED:
                item = make_shipment(*row)
                cur.execute(
                    "INSERT INTO shipments (id, data) VALUES (%s, %s::jsonb) ON CONFLICT (id) DO NOTHING",
                    (item["id"], json.dumps(item)),
                )
    conn.commit()


def remember_shipments(items):
    SHIPMENTS[:] = [copy.deepcopy(x) for x in items]
    maxnum = 1056
    for item in SHIPMENTS:
        match = re.search(r"(\d+)$", str(item.get("id", "")))
        if match:
            maxnum = max(maxnum, int(match.group(1)))
    NEXT_SEQ[0] = max(1057, maxnum + 1)


def refresh_from_db():
    if not DB_CONFIGURED:
        return
    try:
        with db_connect() as conn:
            db_ensure_schema(conn)
            remember_shipments(db_rows(conn))
    except Exception:
        logging.exception("database refresh failed; serving cached data")


def init_storage():
    if DB_CONFIGURED:
        try:
            with db_connect() as conn:
                db_ensure_schema(conn)
                db_seed_if_empty(conn)
                remember_shipments(db_rows(conn))
            logging.info("storage=postgres rows=%d", len(SHIPMENTS))
            return
        except Exception:
            logging.exception("database init failed; using memory data")
    SHIPMENTS.clear()
    seed_data()
    logging.info("storage=memory rows=%d", len(SHIPMENTS))


def iso(dt):
    return dt.astimezone(timezone.utc).replace(microsecond=0).isoformat().replace("+00:00", "Z")


def quote(origin, destination, weight_kg, service):
    origin_city = CITY_BY_NAME.get(origin)
    destination_city = CITY_BY_NAME.get(destination)
    svc = SERVICES.get(service)
    if not origin_city or not destination_city or not svc:
        return None
    weight = max(float(weight_kg), 0.1)
    band_distance = abs(origin_city["zone"] - destination_city["zone"])
    band_rate = [200, 420, 650, 880][band_distance]
    weight_charge = round(120 * weight)
    base = round(band_rate * svc["multiplier"])
    total = round((base + weight_charge) / 10.0) * 10
    return {"currency": "PKR", "origin": origin, "destination": destination, "weight_kg": weight,
            "service": service, "route_band": band_distance, "base_pkr": base,
            "weight_charge_pkr": weight_charge, "total_pkr": total}


def build_events(created, origin, destination, status, delayed_reason=None):
    events = [{"status": "Booked", "at": iso(created), "location": origin,
               "note": "Shipment booked at the %s counter." % origin}]
    rank = {"Booked": 0, "Picked up": 1, "In transit": 2, "Out for delivery": 3, "Delivered": 4, "Delayed": 2}[status]
    if rank >= 1:
        events.append({"status": "Picked up", "at": iso(created + timedelta(hours=1, minutes=40)),
                       "location": origin, "note": "Parcel scanned and collected by the line rider."})
    if rank >= 2:
        events.append({"status": "In transit", "at": iso(created + timedelta(hours=5)),
                       "location": origin, "note": "Departed %s hub on the %s line." % (origin, destination)})
    if status == "Delayed":
        events.append({"status": "Delayed", "at": iso(created + timedelta(hours=11)),
                       "location": "Transit hub",
                       "note": delayed_reason or "Delayed on route. New ETA shared with sender and receiver."})
    if rank >= 3:
        events.append({"status": "Out for delivery", "at": iso(created + timedelta(hours=19)),
                       "location": destination, "note": "Out for delivery with the %s rider." % destination})
    if rank >= 4:
        events.append({"status": "Delivered", "at": iso(created + timedelta(hours=23)),
                       "location": destination, "note": "Delivered and signed by the receiver."})
    return events


def eta_for(created, service, status):
    hours = SERVICES[service]["hours"]
    if status == "Delayed":
        hours += 14
    return iso(created + timedelta(hours=hours))


def make_shipment(sid, sender, receiver, origin, destination, service, weight_kg, cod_pkr, status, age_hours):
    now = datetime.now(timezone.utc)
    created = now - timedelta(hours=age_hours)
    delayed_reason = None
    if status == "Delayed":
        delayed_reason = ("Road closure near the pass. Shipment is safe at the transit hub."
                          if origin in ("Peshawar", "Mingora", "Abbottabad", "Quetta")
                          else "Weather delay at the transit hub. Shipment is safe.")
    return {
        "id": sid, "sender": sender, "receiver": receiver, "origin": origin, "destination": destination,
        "service": service, "weight_kg": weight_kg, "cod_pkr": cod_pkr, "status": status,
        "created_at": iso(created), "eta": eta_for(created, service, status),
        "events": build_events(created, origin, destination, status, delayed_reason),
    }


def seed_data():
    for row in SEED:
        SHIPMENTS.append(make_shipment(*row))


def get_shipment(sid):
    refresh_from_db()
    with LOCK:
        for item in SHIPMENTS:
            if item["id"].lower() == sid.lower():
                return copy.deepcopy(item)
    return None


def advance_item(item):
    next_options = STATUS_FLOW.get(item["status"], [])
    if not next_options:
        return None, "already_delivered"
    old_status = item["status"]
    new_status = next_options[0]
    now = datetime.now(timezone.utc)
    item["status"] = new_status
    if new_status == "Delayed":
        note = "Delayed at the %s hub. The operations team updated the ETA." % (item["origin"] if old_status == "Booked" else "transit")
    elif new_status == "Delivered":
        note = "Delivered and signed by the receiver."
    elif new_status == "Out for delivery":
        note = "Out for delivery with the %s rider." % item["destination"]
    elif new_status == "In transit":
        note = "Departed %s hub on the %s line." % (item["origin"], item["destination"])
    else:
        note = "Parcel scanned and collected by the line rider."
    item["events"].append({
        "status": new_status,
        "at": iso(now),
        "location": item["destination"] if new_status in ("Out for delivery", "Delivered") else item["origin"],
        "note": note,
    })
    if new_status == "Delivered":
        item["eta"] = iso(now)
    elif new_status == "Delayed":
        item["eta"] = iso(now + timedelta(hours=SERVICES[item["service"]]["hours"] + 14))
    return item, None


def advance_shipment(sid):
    with LOCK:
        if DB_CONFIGURED:
            try:
                with db_connect() as conn:
                    with conn.cursor() as cur:
                        cur.execute("SELECT data FROM shipments WHERE upper(id) = upper(%s) FOR UPDATE", (sid,))
                        row = cur.fetchone()
                        if not row:
                            return None, "not_found"
                        item = dict(row[0])
                        updated, err = advance_item(item)
                        if err:
                            return None, err
                        cur.execute("UPDATE shipments SET data = %s::jsonb WHERE id = %s",
                                    (json.dumps(updated), updated["id"]))
                    conn.commit()
                for index, existing in enumerate(SHIPMENTS):
                    if existing["id"].lower() == updated["id"].lower():
                        SHIPMENTS[index] = copy.deepcopy(updated)
                        break
                return copy.deepcopy(updated), None
            except Exception:
                logging.exception("database advance failed id=%s", sid)
                return None, "database_error"
        for item in SHIPMENTS:
            if item["id"].lower() != sid.lower():
                continue
            updated, err = advance_item(item)
            if err:
                return None, err
            return copy.deepcopy(updated), None
    return None, "not_found"


def create_shipment(payload):
    if not isinstance(payload, dict):
        return None, "body must be a JSON object"
    required = ["sender", "receiver", "origin", "destination", "service"]
    for field in required:
        val = payload.get(field)
        if not isinstance(val, str) or not val.strip():
            return None, "field '%s' is required" % field
    sender = payload["sender"].strip()[:80]
    receiver = payload["receiver"].strip()[:80]
    origin = payload["origin"].strip()
    destination = payload["destination"].strip()
    service = payload["service"].strip()
    if origin not in CITY_BY_NAME:
        return None, "unknown origin city"
    if destination not in CITY_BY_NAME:
        return None, "unknown destination city"
    if service not in SERVICES:
        return None, "unknown service"
    try:
        weight = round(float(payload.get("weight_kg", 1.0)), 2)
    except (TypeError, ValueError):
        return None, "weight_kg must be a number"
    if weight <= 0 or weight > 100:
        return None, "weight_kg must be between 0.1 and 100"
    try:
        cod = int(payload.get("cod_pkr", 0) or 0)
    except (TypeError, ValueError):
        return None, "cod_pkr must be a whole number"
    if cod < 0 or cod > 500000:
        return None, "cod_pkr must be between 0 and 500000"
    if service == "COD" and cod <= 0:
        return None, "COD shipments need cod_pkr above 0"
    with LOCK:
        if DB_CONFIGURED:
            try:
                with db_connect() as conn:
                    with conn.cursor() as cur:
                        cur.execute("SELECT pg_advisory_xact_lock(2026)")
                        cur.execute("SELECT COALESCE(MAX(CAST(SUBSTRING(id FROM '[0-9]+$') AS INTEGER)), 1056) FROM shipments")
                        maxid = int(cur.fetchone()[0])
                        sid = "RB-2026-%d" % (maxid + 1)
                        item = make_shipment(sid, sender, receiver, origin, destination, service, weight, cod, "Booked", 0)
                        cur.execute("INSERT INTO shipments (id, data) VALUES (%s, %s::jsonb)",
                                    (item["id"], json.dumps(item)))
                    conn.commit()
                SHIPMENTS.insert(0, copy.deepcopy(item))
                NEXT_SEQ[0] = maxid + 2
                return copy.deepcopy(item), None
            except Exception:
                logging.exception("database create failed")
                return None, "database error"
        sid = "RB-2026-%d" % NEXT_SEQ[0]
        NEXT_SEQ[0] += 1
        item = make_shipment(sid, sender, receiver, origin, destination, service, weight, cod, "Booked", 0)
        SHIPMENTS.insert(0, item)
        return copy.deepcopy(item), None


def list_shipments(status=None, query=None):
    refresh_from_db()
    with LOCK:
        items = copy.deepcopy(SHIPMENTS)
    if status and status.lower() != "all":
        items = [i for i in items if i["status"].lower() == status.lower()]
    if query:
        q = query.strip().lower()
        items = [i for i in items if q in i["id"].lower() or q in i["sender"].lower()
                 or q in i["receiver"].lower() or q in i["origin"].lower() or q in i["destination"].lower()]
    return items


def compute_stats():
    refresh_from_db()
    with LOCK:
        items = copy.deepcopy(SHIPMENTS)
    by_status = {s: 0 for s in STATUS_ORDER}
    for item in items:
        by_status[item["status"]] = by_status.get(item["status"], 0) + 1
    total = len(items)
    cod_pending = sum(i["cod_pkr"] for i in items if i["cod_pkr"] > 0 and i["status"] != "Delivered")
    cod_collected = sum(i["cod_pkr"] for i in items if i["cod_pkr"] > 0 and i["status"] == "Delivered")
    in_transit = by_status.get("Picked up", 0) + by_status.get("In transit", 0) + by_status.get("Out for delivery", 0)
    delayed = by_status.get("Delayed", 0)
    delivered = by_status.get("Delivered", 0)
    closed = delivered + delayed
    on_time = round(100.0 * delivered / closed) if closed else 100
    today = datetime.now(timezone.utc).date()
    labels = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    volume = [18, 24, 21, 29, 26, 31, max(total, 12)]
    series = []
    for offset in range(6, -1, -1):
        day = today - timedelta(days=offset)
        series.append({"day": labels[day.weekday()], "date": day.isoformat(), "count": volume[6 - offset]})
    return {
        "total": total, "delivered": delivered, "in_transit": in_transit, "delayed": delayed,
        "out_for_delivery": by_status.get("Out for delivery", 0), "booked": by_status.get("Booked", 0),
        "by_status": by_status, "cod_pending_pkr": cod_pending, "cod_collected_pkr": cod_collected,
        "weight_total_kg": round(sum(i["weight_kg"] for i in items), 1),
        "on_time_pct": on_time, "volume_7d": series,
    }


def status_payload():
    return {"service": SERVICE, "status": "ok", "version": VERSION, "api": "v2"}


class Handler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def respond(self, code, payload, content_type="application/json"):
        if isinstance(payload, (dict, list)):
            body = json.dumps(payload, separators=(",", ":")).encode()
        else:
            body = payload.encode() if isinstance(payload, str) else payload
        self.send_response(code)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.end_headers()
        self.wfile.write(body)

    def read_json(self):
        try:
            size = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            return None, "invalid Content-Length"
        if size <= 0:
            return {}, None
        if size > 64 * 1024:
            return None, "request body too large"
        raw = self.rfile.read(size)
        try:
            data = json.loads(raw.decode("utf-8"))
        except (ValueError, UnicodeDecodeError):
            return None, "request body must be valid JSON"
        return data, None

    def do_POST(self):
        parsed = urlparse(self.path)
        client_ip = self.headers.get("X-Forwarded-For", self.client_address[0]).split(",")[0].strip()
        path = parsed.path.rstrip("/") or "/"
        if path == "/photos":
            return self.handle_photo_upload(parsed, client_ip)
        if path == "/api/v2/shipments":
            payload, err = self.read_json()
            if err:
                return self.respond(400, {"error": "invalid_body", "message": err})
            item, err = create_shipment(payload)
            if err:
                if err == "database error":
                    return self.respond(503, {"error": "database_error", "message": err})
                return self.respond(400, {"error": "validation_failed", "message": err})
            logging.info("shipment_created id=%s client_ip=%s", item["id"], client_ip)
            return self.respond(201, {"shipment": item})
        match = re.fullmatch(r"/api/v[12]/shipments/([\w-]+)/advance", path)
        if match:
            item, err = advance_shipment(match.group(1))
            if err == "not_found":
                return self.respond(404, {"error": "not_found", "message": "shipment not found"})
            if err == "already_delivered":
                return self.respond(409, {"error": "already_delivered", "message": "shipment is already delivered"})
            if err == "database_error":
                return self.respond(503, {"error": "database_error", "message": "database unavailable"})
            logging.info("shipment_advanced id=%s status=%s client_ip=%s", item["id"], item["status"], client_ip)
            return self.respond(200, {"shipment": item})
        return self.respond(404, {"error": "not_found", "path": parsed.path})

    def handle_photo_upload(self, parsed, client_ip):
        bucket = os.getenv("PHOTO_BUCKET")
        key = parse_qs(parsed.query).get("key", [""])[0]
        if not bucket:
            return self.respond(503, {"error": "photo_storage_not_configured"})
        if not key or ".." in key or key.startswith("/") or not re.fullmatch(r"[A-Za-z0-9._/-]{1,180}", key):
            return self.respond(400, {"error": "invalid_object_key"})
        size = int(self.headers.get("Content-Length", "0"))
        if size < 1 or size > 10 * 1024 * 1024:
            return self.respond(413, {"error": "photo_must_be_1_byte_to_10_mib"})
        payload = self.rfile.read(size)
        content_type = self.headers.get("Content-Type", "application/octet-stream")
        result = subprocess.run(["aws", "s3", "cp", "-", "s3://%s/%s" % (bucket, key), "--content-type", content_type, "--only-show-errors"], input=payload, capture_output=True)
        if result.returncode != 0:
            logging.error("photo upload failed client_ip=%s error=%s", client_ip, result.stderr.decode(errors="replace")[:500])
            return self.respond(502, {"error": "photo_upload_failed"})
        logging.info("photo_uploaded key=%s client_ip=%s bytes=%s", key, client_ip, size)
        return self.respond(201, {"status": "stored", "bucket": bucket, "key": key, "bytes": size})

    def do_GET(self):
        parsed = urlparse(self.path)
        path = parsed.path.rstrip("/") or "/"
        query = parse_qs(parsed.query)
        client_ip = self.headers.get("X-Forwarded-For", self.client_address[0]).split(",")[0].strip()
        logging.info("method=GET path=%s client_ip=%s version=%s", parsed.path, client_ip, VERSION)

        if path in ("/health", "/healthz", "/ready"):
            return self.respond(200, {"status": "healthy", "version": VERSION})
        if path == "/api/v2/status":
            if os.getenv("APP_BAD_RELEASE", "false").lower() == "true":
                payload = dict(status_payload(), status="degraded")
                return self.respond(500, payload)
            return self.respond(200, status_payload())
        if path == "/api/v1/status":
            return self.respond(200, status_payload())
        if path == "/release":
            uptime = int((datetime.now(timezone.utc) - STARTED).total_seconds())
            return self.respond(200, {"release": VERSION, "hostname": socket.gethostname(), "uptime_seconds": uptime})
        if path == "/db/health":
            if not os.getenv("DB_HOST") or psycopg is None:
                return self.respond(503, {"database": "not_configured", "version": VERSION})
            try:
                with psycopg.connect(host=os.environ["DB_HOST"], port=int(os.getenv("DB_PORT", "5432")),
                                     dbname=os.getenv("DB_NAME", "rahbar"), user=os.environ["DB_USER"],
                                     password=os.environ["DB_PASSWORD"], sslmode="require", connect_timeout=3) as conn:
                    with conn.cursor() as cur:
                        cur.execute("SELECT 1")
                        cur.fetchone()
                return self.respond(200, {"database": "connected", "version": VERSION})
            except Exception as exc:
                logging.exception("database health check failed")
                return self.respond(503, {"database": "unavailable", "error": type(exc).__name__})
        if path == "/slow":
            seconds = min(max(float(query.get("seconds", ["20"])[0]), 0), 30)
            time.sleep(seconds)
            return self.respond(200, {"status": "completed", "waited_seconds": seconds, "version": VERSION})

        if path in ("/api", "/api/v2"):
            return self.respond(200, {
                "service": SERVICE, "version": VERSION, "web": "/",
                "endpoints": [
                    {"method": "GET", "path": "/", "description": "Rahbar operations dashboard (web page)"},
                    {"method": "GET", "path": "/health", "description": "Health check for the load balancer"},
                    {"method": "GET", "path": "/api/v2/status", "description": "API status (current contract)"},
                    {"method": "GET", "path": "/api/v1/status", "description": "Legacy status alias (same response)"},
                    {"method": "GET", "path": "/api/v2/shipments", "description": "List shipments. Filters: status, q"},
                    {"method": "GET", "path": "/api/v2/shipments/{id}", "description": "One shipment with its timeline"},
                    {"method": "POST", "path": "/api/v2/shipments", "description": "Create a new shipment"},
                    {"method": "POST", "path": "/api/v2/shipments/{id}/advance", "description": "Move a shipment to the next status"},
                    {"method": "GET", "path": "/api/v2/stats", "description": "Dashboard totals and 7-day volume"},
                    {"method": "GET", "path": "/api/v2/cities", "description": "Covered cities and rate zones"},
                    {"method": "GET", "path": "/api/v2/quote?origin=&destination=&weight_kg=&service=", "description": "Price estimate"},
                    {"method": "GET", "path": "/release", "description": "Release ID and hostname"},
                    {"method": "GET", "path": "/db/health", "description": "Database connectivity check"},
                    {"method": "POST", "path": "/photos?key=delivery/photo.jpg", "description": "Upload a delivery photo to S3"},
                    {"method": "GET", "path": "/slow?seconds=20", "description": "Bounded slow request for drain tests"},
                ],
            })
        if path == "/api/v2/shipments":
            status = query.get("status", ["all"])[0]
            q = query.get("q", [""])[0]
            try:
                limit = min(max(int(query.get("limit", ["100"])[0]), 1), 200)
            except ValueError:
                limit = 100
            items = list_shipments(status, q)[:limit]
            return self.respond(200, {"count": len(items), "shipments": items})
        match = re.fullmatch(r"/api/v[12]/shipments/([\w-]+)", path)
        if match:
            item = get_shipment(match.group(1))
            if not item:
                return self.respond(404, {"error": "not_found", "message": "shipment not found"})
            return self.respond(200, {"shipment": item})
        if path == "/api/v2/stats":
            return self.respond(200, compute_stats())
        if path == "/api/v2/cities":
            return self.respond(200, {"count": len(CITIES), "cities": CITIES, "services": list(SERVICES.keys())})
        if path == "/api/v2/quote":
            origin = query.get("origin", ["Peshawar"])[0]
            destination = query.get("destination", ["Islamabad"])[0]
            service = query.get("service", ["Standard"])[0]
            try:
                weight_kg = float(query.get("weight_kg", ["1"])[0])
            except ValueError:
                return self.respond(400, {"error": "invalid_weight", "message": "weight_kg must be a number"})
            result = quote(origin, destination, weight_kg, service)
            if not result:
                return self.respond(400, {"error": "invalid_quote", "message": "unknown city or service"})
            return self.respond(200, {"quote": result})

        if path == "/":
            if query.get("format", [""])[0] == "json" or "application/json" in self.headers.get("Accept", ""):
                return self.respond(200, {"service": SERVICE, "web": "/", "api": "/api/v2", "version": VERSION})
            return self.respond(200, INDEX_HTML, content_type="text/html; charset=utf-8")
        return self.respond(404, {"error": "not_found", "path": parsed.path})

    def log_message(self, fmt, *args):
        logging.info("http %s", fmt % args)


INDEX_HTML = """<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Rahbar Logistics — Operations Dashboard</title>
<link rel="icon" href="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 32 32'%3E%3Crect width='32' height='32' rx='8' fill='%230e7a5f'/%3E%3Ctext x='16' y='22' font-family='Arial' font-size='18' font-weight='700' text-anchor='middle' fill='white'%3ER%3C/text%3E%3C/svg%3E">
<style>
  :root {
    --bg: #f2f6f4; --surface: #ffffff; --ink: #12241d; --muted: #5b6f66; --line: #e3ebe7;
    --brand: #0e7a5f; --brand-dark: #0a5a46; --brand-soft: #e6f4ef; --amber: #d98a00; --amber-soft: #fdf1db;
    --blue: #2563eb; --blue-soft: #e6edfd; --indigo: #5b5bd6; --indigo-soft: #ececfb;
    --red: #d03535; --red-soft: #fbe8e8; --slate: #64748b; --slate-soft: #eef1f5;
    --shadow: 0 1px 2px rgba(16,40,32,.05), 0 8px 24px rgba(16,40,32,.06);
    --radius: 16px;
  }
  * { box-sizing: border-box; }
  html, body { margin: 0; padding: 0; }
  body {
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
    background: var(--bg); color: var(--ink); font-size: 14px; line-height: 1.5;
    -webkit-font-smoothing: antialiased;
  }
  a { color: var(--brand); text-decoration: none; }
  button { font-family: inherit; cursor: pointer; }
  input, select { font-family: inherit; font-size: 14px; }

  .topbar {
    position: sticky; top: 0; z-index: 30;
    background: linear-gradient(120deg, #0a2a22 0%, #0e4a3a 55%, #11604a 100%);
    color: #fff; padding: 14px 0; box-shadow: 0 6px 18px rgba(6,30,23,.25);
  }
  .topbar-inner { max-width: 1220px; margin: 0 auto; padding: 0 24px; display: flex; align-items: center; gap: 16px; flex-wrap: wrap; }
  .brand { display: flex; align-items: center; gap: 12px; }
  .brand-mark {
    width: 40px; height: 40px; border-radius: 12px; display: grid; place-items: center;
    background: linear-gradient(140deg, #1fa47f, #0b6a51); font-weight: 800; font-size: 20px; letter-spacing: -.5px;
    box-shadow: inset 0 1px 0 rgba(255,255,255,.25);
  }
  .brand-name { font-size: 18px; font-weight: 700; letter-spacing: -.2px; line-height: 1.15; }
  .brand-sub { font-size: 12px; color: #a9d3c5; }
  .topbar-right { margin-left: auto; display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
  .pill {
    display: inline-flex; align-items: center; gap: 7px; padding: 6px 12px; border-radius: 999px;
    font-size: 12px; font-weight: 600; background: rgba(255,255,255,.1); color: #d9f2e8; border: 1px solid rgba(255,255,255,.14);
  }
  .pill .dot { width: 8px; height: 8px; border-radius: 50%; background: #4ade80; box-shadow: 0 0 0 3px rgba(74,222,128,.25); }
  .pill.down .dot { background: #f87171; box-shadow: 0 0 0 3px rgba(248,113,113,.25); }
  .btn {
    border: 0; border-radius: 10px; padding: 10px 16px; font-weight: 600; font-size: 13.5px; transition: transform .06s ease, box-shadow .15s ease, background .15s ease;
  }
  .btn:active { transform: translateY(1px); }
  .btn-primary { background: #f2a900; color: #3a2a00; box-shadow: 0 4px 12px rgba(242,169,0,.28); }
  .btn-primary:hover { background: #ffb81c; }
  .btn-ghost-light { background: rgba(255,255,255,.12); color: #fff; border: 1px solid rgba(255,255,255,.18); }
  .btn-ghost-light:hover { background: rgba(255,255,255,.2); }
  .btn-soft { background: var(--brand-soft); color: var(--brand-dark); }
  .btn-soft:hover { background: #d6efe6; }
  .btn-outline { background: #fff; border: 1px solid var(--line); color: var(--ink); }
  .btn-outline:hover { border-color: #c7d6cf; }

  .wrap { max-width: 1220px; margin: 0 auto; padding: 26px 24px 48px; }
  .hero { display: flex; align-items: flex-end; justify-content: space-between; gap: 18px; flex-wrap: wrap; margin-bottom: 20px; }
  .hero h1 { margin: 0 0 4px; font-size: 26px; letter-spacing: -.5px; }
  .hero p { margin: 0; color: var(--muted); }
  .hero-note { font-size: 12.5px; color: var(--muted); display: flex; align-items: center; gap: 6px; margin-top: 6px; }

  .kpis { display: grid; grid-template-columns: repeat(auto-fit, minmax(190px, 1fr)); gap: 14px; margin-bottom: 18px; }
  .kpi { background: var(--surface); border: 1px solid var(--line); border-radius: var(--radius); padding: 16px 18px; box-shadow: var(--shadow); position: relative; overflow: hidden; }
  .kpi::after { content: ""; position: absolute; inset: 0 auto 0 0; width: 4px; background: var(--tone, var(--brand)); }
  .kpi-top { display: flex; align-items: center; justify-content: space-between; }
  .kpi-label { color: var(--muted); font-size: 13px; font-weight: 600; }
  .kpi-icon { width: 34px; height: 34px; border-radius: 10px; display: grid; place-items: center; background: var(--tone-soft, var(--brand-soft)); color: var(--tone, var(--brand)); }
  .kpi-icon svg { width: 18px; height: 18px; }
  .kpi-value { font-size: 28px; font-weight: 750; letter-spacing: -.6px; margin-top: 8px; line-height: 1.1; }
  .kpi-sub { color: var(--muted); font-size: 12px; margin-top: 4px; }

  .grid { display: grid; grid-template-columns: 1.55fr 1fr; gap: 16px; margin-bottom: 16px; }
  .card { background: var(--surface); border: 1px solid var(--line); border-radius: var(--radius); box-shadow: var(--shadow); padding: 18px 20px; }
  .card-head { display: flex; align-items: center; justify-content: space-between; gap: 10px; margin-bottom: 14px; }
  .card-title { font-size: 15px; font-weight: 700; margin: 0; }
  .card-sub { color: var(--muted); font-size: 12.5px; margin: 2px 0 0; }
  .legend { display: flex; gap: 12px; flex-wrap: wrap; font-size: 12px; color: var(--muted); }
  .legend span { display: inline-flex; align-items: center; gap: 5px; }
  .legend i { width: 9px; height: 9px; border-radius: 3px; display: inline-block; }

  .chart { display: flex; align-items: flex-end; gap: 12px; height: 168px; padding-top: 8px; }
  .chart-col { flex: 1; display: flex; flex-direction: column; align-items: center; gap: 8px; height: 100%; justify-content: flex-end; }
  .chart-bar-wrap { width: 100%; flex: 1; display: flex; align-items: flex-end; justify-content: center; }
  .chart-bar { width: 70%; max-width: 44px; border-radius: 8px 8px 4px 4px; background: linear-gradient(180deg, #23a07c, #0e7a5f); position: relative; min-height: 6px; transition: height .4s ease; }
  .chart-bar.today { background: linear-gradient(180deg, #ffbf3f, #f2a900); }
  .chart-bar .val { position: absolute; top: -20px; left: 50%; transform: translateX(-50%); font-size: 11.5px; font-weight: 700; color: var(--ink); }
  .chart-day { font-size: 12px; color: var(--muted); font-weight: 600; }
  .chart-day small { display: block; font-weight: 500; font-size: 10.5px; color: #93a69e; }

  .stack { display: flex; flex-direction: column; gap: 12px; }
  .stack-row { display: grid; grid-template-columns: 110px 1fr 34px; align-items: center; gap: 10px; font-size: 12.5px; }
  .stack-label { display: flex; align-items: center; gap: 7px; color: var(--muted); font-weight: 600; white-space: nowrap; }
  .stack-label i { width: 8px; height: 8px; border-radius: 50%; flex: 0 0 auto; }
  .track { height: 8px; background: #eef3f1; border-radius: 99px; overflow: hidden; }
  .track > div { height: 100%; border-radius: 99px; transition: width .4s ease; }
  .stack-num { text-align: right; font-weight: 700; }

  .table-card { padding-bottom: 6px; }
  .table-tools { display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
  .search { position: relative; }
  .search svg { position: absolute; left: 11px; top: 50%; transform: translateY(-50%); width: 16px; height: 16px; color: #8aa098; }
  .search input { border: 1px solid var(--line); background: #fbfdfc; border-radius: 10px; padding: 9px 12px 9px 34px; width: 230px; outline: none; }
  .search input:focus { border-color: var(--brand); box-shadow: 0 0 0 3px rgba(14,122,95,.12); }
  .chips { display: flex; gap: 6px; flex-wrap: wrap; margin: 4px 0 14px; }
  .chip { border: 1px solid var(--line); background: #fff; color: var(--muted); border-radius: 999px; padding: 6px 12px; font-size: 12.5px; font-weight: 600; display: inline-flex; align-items: center; gap: 6px; }
  .chip b { font-weight: 700; color: var(--ink); }
  .chip.active { background: var(--ink); color: #fff; border-color: var(--ink); }
  .chip.active b { color: #fff; }
  .table-scroll { overflow-x: auto; margin: 0 -20px; padding: 0 20px; }
  table { width: 100%; border-collapse: collapse; min-width: 760px; }
  th { text-align: left; font-size: 11.5px; text-transform: uppercase; letter-spacing: .06em; color: #7c918a; font-weight: 700; padding: 10px 12px; border-bottom: 1px solid var(--line); white-space: nowrap; }
  td { padding: 12px; border-bottom: 1px solid #eef3f0; font-size: 13.5px; vertical-align: middle; }
  tbody tr { cursor: pointer; transition: background .12s ease; }
  tbody tr:hover { background: #f7fbf9; }
  tbody tr:last-child td { border-bottom: 0; }
  .tid { font-weight: 700; font-family: ui-monospace, SFMono-Regular, Menlo, monospace; font-size: 12.5px; color: var(--brand-dark); }
  .party { font-weight: 600; }
  .party small { display: block; color: var(--muted); font-weight: 500; font-size: 12px; }
  .route { white-space: nowrap; }
  .route .arrow { color: #a3b5ae; margin: 0 5px; }
  .badge { display: inline-flex; align-items: center; gap: 6px; padding: 4px 10px; border-radius: 999px; font-size: 12px; font-weight: 700; white-space: nowrap; }
  .badge::before { content: ""; width: 6px; height: 6px; border-radius: 50%; background: currentColor; }
  .b-booked { background: var(--slate-soft); color: var(--slate); }
  .b-picked-up { background: var(--indigo-soft); color: var(--indigo); }
  .b-in-transit { background: var(--blue-soft); color: var(--blue); }
  .b-out-for-delivery { background: var(--amber-soft); color: #b26b00; }
  .b-delivered { background: var(--brand-soft); color: #0b7a55; }
  .b-delayed { background: var(--red-soft); color: var(--red); }
  .empty { text-align: center; padding: 40px 10px; color: var(--muted); }
  .empty strong { display: block; color: var(--ink); font-size: 15px; margin-bottom: 4px; }

  .footer { margin-top: 22px; color: var(--muted); font-size: 12.5px; display: flex; gap: 16px; flex-wrap: wrap; align-items: center; justify-content: space-between; }
  .footer code { background: #e9f0ed; padding: 2px 6px; border-radius: 6px; font-size: 12px; color: #2b473d; }

  .overlay { position: fixed; inset: 0; background: rgba(9,28,22,.45); backdrop-filter: blur(2px); z-index: 40; opacity: 0; pointer-events: none; transition: opacity .18s ease; }
  .overlay.show { opacity: 1; pointer-events: auto; }
  .drawer {
    position: fixed; top: 0; right: 0; bottom: 0; width: min(480px, 100%); background: #fff; z-index: 50;
    box-shadow: -18px 0 50px rgba(8,30,22,.18); transform: translateX(105%); transition: transform .22s ease;
    display: flex; flex-direction: column;
  }
  .drawer.show { transform: translateX(0); }
  .drawer-head { padding: 20px 22px 16px; border-bottom: 1px solid var(--line); }
  .drawer-top { display: flex; align-items: center; justify-content: space-between; gap: 10px; margin-bottom: 6px; }
  .drawer-id { font-family: ui-monospace, SFMono-Regular, Menlo, monospace; font-size: 13px; font-weight: 700; color: var(--brand-dark); }
  .icon-btn { border: 1px solid var(--line); background: #fff; width: 34px; height: 34px; border-radius: 10px; display: grid; place-items: center; color: var(--muted); }
  .icon-btn:hover { background: #f4f8f6; color: var(--ink); }
  .drawer-title { font-size: 19px; font-weight: 750; letter-spacing: -.3px; margin: 2px 0 8px; }
  .drawer-body { padding: 18px 22px 26px; overflow-y: auto; flex: 1; }
  .meta-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; margin-bottom: 18px; }
  .meta { background: #f7faf9; border: 1px solid var(--line); border-radius: 12px; padding: 10px 12px; }
  .meta-label { font-size: 11px; text-transform: uppercase; letter-spacing: .05em; color: #849890; font-weight: 700; }
  .meta-value { font-weight: 650; font-size: 13.5px; margin-top: 2px; word-break: break-word; }
  .alert { border-radius: 12px; padding: 10px 12px; font-size: 13px; margin-bottom: 16px; background: var(--red-soft); color: #a02020; border: 1px solid #f4cccc; }
  .alert.info { background: var(--brand-soft); color: #0b6a51; border-color: #cfe9df; }
  .section-label { font-size: 11.5px; text-transform: uppercase; letter-spacing: .06em; color: #849890; font-weight: 700; margin: 18px 0 10px; }
  .steps { display: flex; gap: 4px; margin: 4px 0 6px; }
  .step { flex: 1; text-align: center; font-size: 10.5px; color: #93a89f; font-weight: 600; }
  .step .bar { height: 6px; border-radius: 99px; background: #eaf0ed; margin-bottom: 6px; }
  .step.done .bar { background: var(--brand); }
  .step.done { color: var(--brand-dark); }
  .step.delayed .bar { background: var(--red); }
  .step.delayed { color: var(--red); }
  .timeline { list-style: none; margin: 0; padding: 0; }
  .timeline li { position: relative; padding: 0 0 16px 24px; border-left: 2px solid #e6eeea; margin-left: 6px; }
  .timeline li:last-child { border-left-color: transparent; padding-bottom: 0; }
  .timeline li::before { content: ""; position: absolute; left: -7px; top: 2px; width: 12px; height: 12px; border-radius: 50%; background: #fff; border: 3px solid #c9d9d2; }
  .timeline li.latest::before { border-color: var(--brand); background: var(--brand); box-shadow: 0 0 0 4px rgba(14,122,95,.14); }
  .timeline li.delay::before { border-color: var(--red); background: #fff; }
  .tl-title { font-weight: 700; font-size: 13.5px; display: flex; justify-content: space-between; gap: 10px; }
  .tl-time { color: var(--muted); font-size: 11.5px; font-weight: 500; white-space: nowrap; }
  .tl-note { color: var(--muted); font-size: 12.5px; margin-top: 2px; }
  .drawer-foot { padding: 14px 22px 20px; border-top: 1px solid var(--line); display: flex; gap: 10px; justify-content: flex-end; background: #fff; }

  .modal-wrap { position: fixed; inset: 0; z-index: 60; display: none; align-items: center; justify-content: center; padding: 18px; }
  .modal-wrap.show { display: flex; }
  .modal { background: #fff; border-radius: 18px; width: min(560px, 100%); max-height: 92vh; overflow-y: auto; box-shadow: 0 30px 80px rgba(8,30,22,.35); border: 1px solid var(--line); }
  .modal-head { padding: 20px 22px 8px; display: flex; align-items: flex-start; justify-content: space-between; gap: 12px; }
  .modal-head h2 { margin: 0; font-size: 19px; letter-spacing: -.3px; }
  .modal-head p { margin: 4px 0 0; color: var(--muted); font-size: 13px; }
  .form { padding: 12px 22px 20px; display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
  .field { display: flex; flex-direction: column; gap: 5px; }
  .field.full { grid-column: 1 / -1; }
  .field label { font-size: 12px; font-weight: 700; color: #53685f; }
  .field input, .field select { border: 1px solid var(--line); border-radius: 10px; padding: 9px 11px; background: #fbfdfc; outline: none; width: 100%; }
  .field input:focus, .field select:focus { border-color: var(--brand); box-shadow: 0 0 0 3px rgba(14,122,95,.12); background: #fff; }
  .form-error { grid-column: 1 / -1; background: var(--red-soft); color: #a02020; padding: 8px 10px; border-radius: 10px; font-size: 12.5px; display: none; }
  .form-foot { grid-column: 1 / -1; display: flex; justify-content: flex-end; gap: 10px; margin-top: 4px; }
  .quote-line { grid-column: 1 / -1; background: var(--brand-soft); border-radius: 12px; padding: 10px 12px; font-size: 13px; color: var(--brand-dark); display: flex; justify-content: space-between; gap: 12px; }
  .quote-line b { font-size: 15px; }

  .toasts { position: fixed; bottom: 20px; left: 50%; transform: translateX(-50%); z-index: 70; display: flex; flex-direction: column; gap: 8px; align-items: center; }
  .toast { background: #102a22; color: #fff; padding: 10px 16px; border-radius: 12px; font-size: 13px; box-shadow: 0 12px 30px rgba(8,30,22,.3); opacity: 0; transform: translateY(8px); transition: all .2s ease; }
  .toast.show { opacity: 1; transform: translateY(0); }
  .toast.error { background: #8f1f1f; }

  @media (max-width: 900px) {
    .grid { grid-template-columns: 1fr; }
    .hero h1 { font-size: 22px; }
    .search input { width: 170px; }
  }
  @media (max-width: 560px) {
    .wrap { padding: 18px 14px 36px; }
    .topbar-inner { padding: 0 14px; }
    .form { grid-template-columns: 1fr; }
    .kpi-value { font-size: 24px; }
  }
</style>
</head>
<body>

<header class="topbar">
  <div class="topbar-inner">
    <div class="brand">
      <div class="brand-mark">R</div>
      <div>
        <div class="brand-name">Rahbar Logistics</div>
        <div class="brand-sub">Peshawar &middot; Live operations</div>
      </div>
    </div>
    <div class="topbar-right">
      <span class="pill" id="apiPill"><span class="dot"></span><span id="apiPillText">API status…</span></span>
      <span class="pill" id="releasePill" title="Release and hostname">Release —</span>
      <button class="btn btn-ghost-light" onclick="openApiDocs()">API docs</button>
      <button class="btn btn-primary" onclick="openNewShipment()">+ New shipment</button>
    </div>
  </div>
</header>

<main class="wrap">
  <section class="hero">
    <div>
      <h1>Operations dashboard</h1>
      <p>Track consignments across Khyber Pakhtunkhwa and the rest of Pakistan.</p>
      <div class="hero-note" id="heroNote">Demo data: shipments are kept in memory on this instance.</div>
    </div>
  </section>

  <section class="kpis" id="kpis">
    <div class="kpi"><div class="kpi-label">Loading…</div></div>
  </section>

  <section class="grid">
    <div class="card">
      <div class="card-head">
        <div>
          <h2 class="card-title">Shipment volume</h2>
          <p class="card-sub">Last 7 days</p>
        </div>
        <div class="legend"><span><i style="background:#0e7a5f"></i>Booked</span><span><i style="background:#f2a900"></i>Today</span></div>
      </div>
      <div class="chart" id="chart"></div>
    </div>
    <div class="card">
      <div class="card-head">
        <div>
          <h2 class="card-title">Status breakdown</h2>
          <p class="card-sub">All open and closed shipments</p>
        </div>
      </div>
      <div class="stack" id="breakdown"></div>
    </div>
  </section>

  <section class="card table-card">
    <div class="card-head" style="margin-bottom:10px">
      <div>
        <h2 class="card-title">Shipments</h2>
        <p class="card-sub">Click a row to see the tracking timeline</p>
      </div>
      <div class="table-tools">
        <div class="search">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="7"/><path d="M20 20l-3.5-3.5"/></svg>
          <input id="search" type="search" placeholder="Search ID, name, city…" oninput="onSearch(this.value)">
        </div>
        <button class="btn btn-soft" onclick="refreshAll()">Refresh</button>
      </div>
    </div>
    <div class="chips" id="chips"></div>
    <div class="table-scroll">
      <table>
        <thead>
          <tr>
            <th>Tracking</th><th>Sender</th><th>Receiver</th><th>Route</th><th>Service</th><th>Weight</th><th>Status</th><th>ETA</th><th>COD</th>
          </tr>
        </thead>
        <tbody id="rows">
          <tr><td colspan="9"><div class="empty">Loading shipments…</div></td></tr>
        </tbody>
      </table>
    </div>
  </section>

  <footer class="footer">
    <div>Rahbar Logistics demo &middot; <span id="footHost">host —</span> &middot; <span id="footVersion">version —</span></div>
    <div>API: <code>/api/v2/shipments</code> <code>/api/v2/stats</code> <code>/api/v2/quote</code> <code>/api/v2/status</code></div>
  </footer>
</main>

<div class="overlay" id="overlay" onclick="closeDrawer()"></div>
<aside class="drawer" id="drawer" aria-hidden="true">
  <div class="drawer-head">
    <div class="drawer-top">
      <span class="drawer-id" id="dId">—</span>
      <button class="icon-btn" onclick="closeDrawer()" aria-label="Close">✕</button>
    </div>
    <div class="drawer-title" id="dTitle">—</div>
    <div id="dBadge"></div>
  </div>
  <div class="drawer-body" id="dBody"></div>
  <div class="drawer-foot">
    <button class="btn btn-outline" onclick="closeDrawer()">Close</button>
    <button class="btn btn-primary" id="advanceBtn" onclick="advanceSelected()">Advance status</button>
  </div>
</aside>

<div class="modal-wrap" id="newModal" aria-hidden="true">
  <div class="modal">
    <div class="modal-head">
      <div>
        <h2>New shipment</h2>
        <p>Book a consignment. It is saved in memory on this demo instance.</p>
      </div>
      <button class="icon-btn" onclick="closeNewShipment()" aria-label="Close">✕</button>
    </div>
    <form class="form" id="newForm" onsubmit="submitShipment(event)">
      <div class="field"><label for="fSender">Sender</label><input id="fSender" required maxlength="80" placeholder="Ayesha Traders"></div>
      <div class="field"><label for="fReceiver">Receiver</label><input id="fReceiver" required maxlength="80" placeholder="Bilal Khan"></div>
      <div class="field"><label for="fOrigin">Origin</label><select id="fOrigin" onchange="updateQuote()"></select></div>
      <div class="field"><label for="fDestination">Destination</label><select id="fDestination" onchange="updateQuote()"></select></div>
      <div class="field"><label for="fWeight">Weight (kg)</label><input id="fWeight" type="number" min="0.1" max="100" step="0.1" value="1.5" oninput="updateQuote()"></div>
      <div class="field"><label for="fService">Service</label><select id="fService" onchange="updateQuote()"></select></div>
      <div class="field full"><label for="fCod">Cash on delivery (PKR) &mdash; leave 0 if prepaid</label><input id="fCod" type="number" min="0" step="50" value="0"></div>
      <div class="quote-line" id="quoteLine"><span>Estimated price</span><b>—</b></div>
      <div class="form-error" id="formError"></div>
      <div class="form-foot">
        <button type="button" class="btn btn-outline" onclick="closeNewShipment()">Cancel</button>
        <button type="submit" class="btn btn-primary">Book shipment</button>
      </div>
    </form>
  </div>
</div>

<div class="toasts" id="toasts"></div>

<script>
var state = { shipments: [], stats: null, cities: [], services: [], filter: 'All', query: '', selected: null };
var STATUS_COLORS = {
  'Booked': '#64748b', 'Picked up': '#5b5bd6', 'In transit': '#2563eb',
  'Out for delivery': '#d98a00', 'Delivered': '#0e7a5f', 'Delayed': '#d03535'
};
var STATUSES = ['Booked', 'Picked up', 'In transit', 'Out for delivery', 'Delivered', 'Delayed'];
var PROGRESS = ['Booked', 'Picked up', 'In transit', 'Out for delivery', 'Delivered'];

function esc(v) {
  return String(v === undefined || v === null ? '' : v)
    .replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;').replace(/'/g, '&#39;');
}
function badgeClass(status) { return 'b-' + String(status).toLowerCase().replace(/\\s+/g, '-'); }
function pkr(n) { return 'PKR ' + Number(n || 0).toLocaleString('en-US'); }
function fmtTime(iso) {
  var d = new Date(iso);
  if (isNaN(d.getTime())) return '—';
  var months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  var h = d.getHours(), m = d.getMinutes(), ap = h >= 12 ? 'pm' : 'am';
  var hr = h % 12; if (hr === 0) hr = 12;
  return d.getDate() + ' ' + months[d.getMonth()] + ', ' + hr + ':' + (m < 10 ? '0' + m : m) + ' ' + ap;
}

async function api(path, options) {
  var res = await fetch(path, options || {});
  var data = null;
  try { data = await res.json(); } catch (e) { data = null; }
  if (!res.ok) {
    var msg = (data && (data.message || data.error)) || ('HTTP ' + res.status);
    throw new Error(msg);
  }
  return data;
}

async function loadAll() {
  try {
    var results = await Promise.all([
      api('/api/v2/shipments'),
      api('/api/v2/stats'),
      api('/api/v2/cities'),
      api('/release')
    ]);
    state.shipments = results[0].shipments || [];
    state.stats = results[1];
    state.cities = results[2].cities || [];
    state.services = results[2].services || [];
    var rel = results[3];
    document.getElementById('releasePill').textContent = 'Release ' + rel.release;
    document.getElementById('footHost').textContent = 'host ' + rel.hostname;
    document.getElementById('footVersion').textContent = 'version ' + rel.release;
    renderAll();
    updateApiPill(true, rel.release);
  } catch (err) {
    updateApiPill(false);
    document.getElementById('rows').innerHTML = '<tr><td colspan="9"><div class="empty"><strong>Cannot reach the API</strong>' + esc(err.message) + '</div></td></tr>';
    toast('API error: ' + err.message, true);
  }
}

function updateApiPill(ok, version) {
  var pill = document.getElementById('apiPill');
  pill.classList.toggle('down', !ok);
  document.getElementById('apiPillText').textContent = ok ? ('API healthy' + (version ? ' · ' + version : '')) : 'API unreachable';
}

async function refreshAll() {
  await loadAll();
  if (state.selected) openShipment(state.selected, true);
}

function renderAll() {
  renderKpis();
  renderChart();
  renderBreakdown();
  renderChips();
  renderTable();
}

function renderKpis() {
  var s = state.stats || {};
  var cards = [
    { label: 'Total shipments', value: s.total || 0, sub: (s.booked || 0) + ' just booked', tone: '#0e7a5f', soft: '#e6f4ef',
      icon: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 8l-9-5-9 5 9 5 9-5z"/><path d="M3 8v8l9 5 9-5V8"/><path d="M12 13v8"/></svg>' },
    { label: 'On the move', value: s.in_transit || 0, sub: (s.out_for_delivery || 0) + ' out for delivery', tone: '#2563eb', soft: '#e6edfd',
      icon: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 7h11v9H3z"/><path d="M14 10h4l3 3v3h-7"/><circle cx="7" cy="18" r="2"/><circle cx="17" cy="18" r="2"/></svg>' },
    { label: 'Delivered', value: s.delivered || 0, sub: (s.on_time_pct || 0) + '% on time', tone: '#0b7a55', soft: '#e6f4ef',
      icon: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 6L9 17l-5-5"/></svg>' },
    { label: 'Delayed', value: s.delayed || 0, sub: 'Needs attention', tone: '#d03535', soft: '#fbe8e8',
      icon: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="9"/><path d="M12 7v6"/><path d="M12 16.5v.5"/></svg>' },
    { label: 'COD collected', value: pkr(s.cod_collected_pkr || 0), sub: pkr(s.cod_pending_pkr || 0) + ' pending', tone: '#d98a00', soft: '#fdf1db', small: true,
      icon: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2.5" y="6" width="19" height="12" rx="2"/><circle cx="12" cy="12" r="2.5"/><path d="M6 12h.01M18 12h.01"/></svg>' }
  ];
  document.getElementById('kpis').innerHTML = cards.map(function (c) {
    return '<div class="kpi" style="--tone:' + c.tone + ';--tone-soft:' + c.soft + '">' +
      '<div class="kpi-top"><div class="kpi-label">' + esc(c.label) + '</div><div class="kpi-icon">' + c.icon + '</div></div>' +
      '<div class="kpi-value" style="' + (c.small ? 'font-size:21px;' : '') + '">' + esc(c.value) + '</div>' +
      '<div class="kpi-sub">' + esc(c.sub) + '</div></div>';
  }).join('');
}

function renderChart() {
  var series = (state.stats && state.stats.volume_7d) || [];
  var max = Math.max.apply(null, series.map(function (d) { return d.count; }).concat([1]));
  document.getElementById('chart').innerHTML = series.map(function (d, i) {
    var h = Math.max(8, Math.round((d.count / max) * 100));
    var isToday = i === series.length - 1;
    return '<div class="chart-col"><div class="chart-bar-wrap"><div class="chart-bar' + (isToday ? ' today' : '') + '" style="height:' + h + '%"><span class="val">' + esc(d.count) + '</span></div></div>' +
      '<div class="chart-day">' + esc(d.day) + '<small>' + esc((d.date || '').slice(5)) + '</small></div></div>';
  }).join('');
}

function renderBreakdown() {
  var by = (state.stats && state.stats.by_status) || {};
  var total = Math.max((state.stats && state.stats.total) || 1, 1);
  document.getElementById('breakdown').innerHTML = STATUSES.map(function (name) {
    var count = by[name] || 0;
    var pct = Math.round((count / total) * 100);
    var color = STATUS_COLORS[name];
    return '<div class="stack-row"><div class="stack-label"><i style="background:' + color + '"></i>' + esc(name) + '</div>' +
      '<div class="track"><div style="width:' + Math.max(pct, count ? 4 : 0) + '%;background:' + color + '"></div></div>' +
      '<div class="stack-num">' + count + '</div></div>';
  }).join('');
}

function renderChips() {
  var by = (state.stats && state.stats.by_status) || {};
  var total = (state.stats && state.stats.total) || 0;
  var chips = ['<button class="chip' + (state.filter === 'All' ? ' active' : '') + '" onclick="setFilter(\\'All\\')">All <b>' + total + '</b></button>'];
  STATUSES.forEach(function (name) {
    chips.push('<button class="chip' + (state.filter === name ? ' active' : '') + '" onclick="setFilter(\\'' + name + '\\')">' + esc(name) + ' <b>' + (by[name] || 0) + '</b></button>');
  });
  document.getElementById('chips').innerHTML = chips.join('');
}

function tableRows() {
  return state.shipments.filter(function (s) {
    if (state.filter !== 'All' && s.status !== state.filter) return false;
    if (state.query) {
      var q = state.query.toLowerCase();
      var hay = [s.id, s.sender, s.receiver, s.origin, s.destination, s.service, s.status].join(' ').toLowerCase();
      if (hay.indexOf(q) === -1) return false;
    }
    return true;
  });
}

function renderTable() {
  var rows = tableRows();
  var body = document.getElementById('rows');
  if (!rows.length) {
    body.innerHTML = '<tr><td colspan="9"><div class="empty"><strong>No shipments found</strong>Try another filter or search word.</div></td></tr>';
    return;
  }
  body.innerHTML = rows.map(function (s) {
    return '<tr onclick="openShipment(\\'' + esc(s.id) + '\\')">' +
      '<td><span class="tid">' + esc(s.id) + '</span></td>' +
      '<td><div class="party">' + esc(s.sender) + '</div></td>' +
      '<td><div class="party">' + esc(s.receiver) + '</div></td>' +
      '<td class="route">' + esc(s.origin) + '<span class="arrow">→</span>' + esc(s.destination) + '</td>' +
      '<td>' + esc(s.service) + '</td>' +
      '<td>' + esc(s.weight_kg) + ' kg</td>' +
      '<td><span class="badge ' + badgeClass(s.status) + '">' + esc(s.status) + '</span></td>' +
      '<td>' + esc(fmtTime(s.eta)) + '</td>' +
      '<td>' + (s.cod_pkr ? esc(pkr(s.cod_pkr)) : '<span style="color:#93a69e">Prepaid</span>') + '</td>' +
      '</tr>';
  }).join('');
}

function setFilter(name) { state.filter = name; renderChips(); renderTable(); }
function onSearch(value) { state.query = value || ''; renderTable(); }

async function openShipment(id, silent) {
  try {
    var data = await api('/api/v2/shipments/' + encodeURIComponent(id));
    state.selected = id;
    if (!silent) {
      document.getElementById('overlay').classList.add('show');
      document.getElementById('drawer').classList.add('show');
      document.getElementById('drawer').setAttribute('aria-hidden', 'false');
      document.getElementById('dBody').innerHTML = '<div class="empty">Loading timeline…</div>';
    }
    renderDrawer(data.shipment);
  } catch (err) {
    toast('Cannot load shipment: ' + err.message, true);
  }
}

function renderDrawer(s) {
  document.getElementById('dId').textContent = s.id;
  document.getElementById('dTitle').textContent = s.sender + ' → ' + s.receiver;
  document.getElementById('dBadge').innerHTML = '<span class="badge ' + badgeClass(s.status) + '">' + esc(s.status) + '</span>';
  var progressIndex = PROGRESS.indexOf(s.status);
  var steps = PROGRESS.map(function (name, idx) {
    var cls = 'step';
    if (s.status === 'Delayed') {
      if (idx < 2) cls += ' done';
      if (idx === 2) cls += ' delayed';
    } else if (progressIndex >= 0 && idx <= progressIndex) {
      cls += ' done';
    }
    return '<div class="' + cls + '"><div class="bar"></div>' + esc(name === 'Out for delivery' ? 'Out' : name) + '</div>';
  }).join('');
  var events = (s.events || []).slice().reverse();
  var timeline = events.map(function (ev, idx) {
    var cls = idx === 0 ? 'latest' : '';
    if (ev.status === 'Delayed') cls += ' delay';
    return '<li class="' + cls + '"><div class="tl-title"><span>' + esc(ev.status) + ' &middot; ' + esc(ev.location) + '</span><span class="tl-time">' + esc(fmtTime(ev.at)) + '</span></div>' +
      '<div class="tl-note">' + esc(ev.note) + '</div></li>';
  }).join('');
  var alertHtml = '';
  if (s.status === 'Delayed') {
    alertHtml = '<div class="alert">This shipment is delayed. The operations team updated the ETA. The next stop is the transit hub.</div>';
  } else if (s.status === 'Delivered') {
    alertHtml = '<div class="alert info">Delivered. No more steps are needed for this shipment.</div>';
  }
  var html = alertHtml +
    '<div class="steps">' + steps + '</div>' +
    '<div class="meta-grid">' +
      '<div class="meta"><div class="meta-label">Route</div><div class="meta-value">' + esc(s.origin) + ' → ' + esc(s.destination) + '</div></div>' +
      '<div class="meta"><div class="meta-label">Service</div><div class="meta-value">' + esc(s.service) + '</div></div>' +
      '<div class="meta"><div class="meta-label">Weight</div><div class="meta-value">' + esc(s.weight_kg) + ' kg</div></div>' +
      '<div class="meta"><div class="meta-label">ETA</div><div class="meta-value">' + esc(fmtTime(s.eta)) + '</div></div>' +
      '<div class="meta"><div class="meta-label">Cash on delivery</div><div class="meta-value">' + (s.cod_pkr ? esc(pkr(s.cod_pkr)) : 'Prepaid') + '</div></div>' +
      '<div class="meta"><div class="meta-label">Booked at</div><div class="meta-value">' + esc(fmtTime(s.created_at)) + '</div></div>' +
    '</div>' +
    '<div class="section-label">Tracking timeline</div>' +
    '<ul class="timeline">' + timeline + '</ul>';
  document.getElementById('dBody').innerHTML = html;
  var btn = document.getElementById('advanceBtn');
  if (s.status === 'Delivered') {
    btn.disabled = true; btn.textContent = 'Delivered'; btn.className = 'btn btn-outline';
  } else {
    btn.disabled = false;
    var nextMap = { 'Booked': 'Picked up', 'Picked up': 'In transit', 'In transit': 'Out for delivery', 'Out for delivery': 'Delivered', 'Delayed': 'In transit' };
    btn.textContent = 'Move to ' + (nextMap[s.status] || 'next');
    btn.className = 'btn btn-primary';
  }
}

function closeDrawer() {
  document.getElementById('overlay').classList.remove('show');
  document.getElementById('drawer').classList.remove('show');
  document.getElementById('drawer').setAttribute('aria-hidden', 'true');
  state.selected = null;
}

async function advanceSelected() {
  if (!state.selected) return;
  var btn = document.getElementById('advanceBtn');
  btn.disabled = true;
  try {
    var data = await api('/api/v2/shipments/' + encodeURIComponent(state.selected) + '/advance', { method: 'POST' });
    toast(data.shipment.id + ' moved to ' + data.shipment.status);
    await loadAll();
    renderDrawer(data.shipment);
  } catch (err) {
    toast('Cannot advance: ' + err.message, true);
    btn.disabled = false;
  }
}

function fillSelects() {
  var origin = document.getElementById('fOrigin');
  var dest = document.getElementById('fDestination');
  var svc = document.getElementById('fService');
  origin.innerHTML = state.cities.map(function (c) { return '<option value="' + esc(c.name) + '">' + esc(c.name) + '</option>'; }).join('');
  dest.innerHTML = origin.innerHTML;
  origin.value = 'Peshawar';
  dest.value = 'Islamabad';
  svc.innerHTML = state.services.map(function (s) { return '<option value="' + esc(s) + '">' + esc(s) + '</option>'; }).join('');
}

function openNewShipment() {
  document.getElementById('formError').style.display = 'none';
  document.getElementById('newForm').reset();
  fillSelects();
  updateQuote();
  document.getElementById('newModal').classList.add('show');
  document.getElementById('newModal').setAttribute('aria-hidden', 'false');
  setTimeout(function () { document.getElementById('fSender').focus(); }, 50);
}

function closeNewShipment() {
  document.getElementById('newModal').classList.remove('show');
  document.getElementById('newModal').setAttribute('aria-hidden', 'true');
}

var quoteTimer = null;
function updateQuote() {
  if (quoteTimer) clearTimeout(quoteTimer);
  quoteTimer = setTimeout(async function () {
    var origin = document.getElementById('fOrigin').value;
    var destination = document.getElementById('fDestination').value;
    var weight = document.getElementById('fWeight').value || 1;
    var service = document.getElementById('fService').value;
    var line = document.getElementById('quoteLine');
    try {
      var url = '/api/v2/quote?origin=' + encodeURIComponent(origin) + '&destination=' + encodeURIComponent(destination) + '&weight_kg=' + encodeURIComponent(weight) + '&service=' + encodeURIComponent(service);
      var data = await api(url);
      line.innerHTML = '<span>Estimated price &middot; ' + esc(service) + '</span><b>' + esc(pkr(data.quote.total_pkr)) + '</b>';
    } catch (e) {
      line.innerHTML = '<span>Estimated price</span><b>—</b>';
    }
  }, 150);
}

async function submitShipment(evt) {
  evt.preventDefault();
  var errBox = document.getElementById('formError');
  errBox.style.display = 'none';
  var payload = {
    sender: document.getElementById('fSender').value,
    receiver: document.getElementById('fReceiver').value,
    origin: document.getElementById('fOrigin').value,
    destination: document.getElementById('fDestination').value,
    weight_kg: parseFloat(document.getElementById('fWeight').value || '1'),
    service: document.getElementById('fService').value,
    cod_pkr: parseInt(document.getElementById('fCod').value || '0', 10)
  };
  try {
    var data = await api('/api/v2/shipments', {
      method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(payload)
    });
    closeNewShipment();
    toast('Booked ' + data.shipment.id);
    await loadAll();
    openShipment(data.shipment.id);
  } catch (err) {
    errBox.textContent = err.message;
    errBox.style.display = 'block';
  }
}

function openApiDocs() {
  window.open('/api/v2', '_blank');
}

function toast(message, isError) {
  var box = document.getElementById('toasts');
  var el = document.createElement('div');
  el.className = 'toast' + (isError ? ' error' : '');
  el.textContent = message;
  box.appendChild(el);
  setTimeout(function () { el.classList.add('show'); }, 10);
  setTimeout(function () { el.classList.remove('show'); setTimeout(function () { el.remove(); }, 220); }, 3200);
}

document.addEventListener('keydown', function (e) {
  if (e.key === 'Escape') { closeNewShipment(); closeDrawer(); }
});

loadAll();
</script>
</body>
</html>
"""


if __name__ == "__main__":
    init_storage()
    ThreadingHTTPServer(("0.0.0.0", PORT), Handler).serve_forever()
