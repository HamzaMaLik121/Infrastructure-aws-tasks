import http from 'k6/http';
import { Counter, Rate } from 'k6/metrics';
const versions = new Counter('release_responses');
const bad = new Rate('bad_responses');
export const options = { vus: 200, duration: '2m', thresholds: { bad_responses: ['rate<0.01'] } };
export default function () {
  const r = http.get(`${__ENV.BASE_URL}/api/v2/status`);
  if (r.status !== 200) bad.add(true); else bad.add(false);
  try { versions.add(1, { release: r.json('version') }); } catch (_) { bad.add(true); }
}
