# Rahbar Tracking API (capstone demo)

A dependency-free Python web app for the Rahbar capstone. It serves a small operations dashboard at `/` and a JSON API for the AWS tasks: ALB health checks, release identification, legacy route compatibility, canary releases, client-IP logging and graceful connection draining.

Shipment data is dummy demo data. When `DB_HOST` is set (the X1 stack sets it from the RDS secret), the app creates a `shipments` table in PostgreSQL and stores every create and advance there, so changes survive restarts. Without `DB_HOST` (local Docker), data stays in memory and resets on restart.

## Run locally

```bash
docker compose up --build -d
curl -fsS http://localhost:8080/health
curl -fsS http://localhost:8080/api/v2/status
curl -fsS http://localhost:8080/api/v1/status
curl -fsS http://localhost:8080/slow?seconds=2
docker compose down
```

Open `http://localhost:8080/` in a browser to see the dashboard.

Or without Docker (from this folder):

```bash
PORT=8080 python3 server.py
```

## Dashboard

The web page at `/` shows:

- Totals: shipments, on the move, delivered, delayed, COD collected and pending.
- A 7-day shipment volume chart and a status breakdown.
- A searchable shipment table with status filters.
- A shipment detail drawer with a progress bar and tracking timeline.
- A "New shipment" form with live price estimate, and an "Advance status" button.

The page reads everything from the API, so it also works behind the ALB and shows the canary release version.

## Endpoints

- `GET /`: HTML operations dashboard (add `?format=json` for JSON).
- `GET /health` and `/healthz`: 200 when ready.
- `GET /api/v2/status`: current API contract. Returns 500 when `APP_BAD_RELEASE=true`.
- `GET /api/v1/status`: compatibility alias with the same business response (always 200).
- `GET /api/v2`: list of endpoints.
- `GET /api/v2/shipments`: list shipments. Optional filters: `status`, `q`, `limit`.
- `GET /api/v2/shipments/{id}`: one shipment with its timeline.
- `POST /api/v2/shipments`: create a shipment (JSON: `sender`, `receiver`, `origin`, `destination`, `service`, `weight_kg`, `cod_pkr`).
- `POST /api/v2/shipments/{id}/advance`: move a shipment one step forward (returns 409 if already delivered).
- `GET /api/v2/stats`: totals, COD values, status counts and 7-day volume.
- `GET /api/v2/cities`: covered cities, rate zones and services.
- `GET /api/v2/quote?origin=&destination=&weight_kg=&service=`: price estimate in PKR.
- `GET /release`: release ID and hostname for fleet inventory.
- `GET /db/health`: PostgreSQL check. Returns 503 when no database is configured, 200 connected on X1.
- `POST /photos?key=delivery/photo.jpg`: upload a delivery photo to S3 when `PHOTO_BUCKET` is set. Returns 503 otherwise.
- `GET /slow?seconds=20`: bounded long request for connection-draining exercises.

The server logs the client address from `X-Forwarded-For` (set by ALB) and the release version.

## On EC2 (module `rahbar-platform`)

EC2 user data is limited to 16 KB, so the module uploads `server.py` to the instance log bucket as `app/server.py` and the instance downloads it at boot with `aws s3 cp`. The instance role can read only `app/*` in that bucket.
