import http from 'k6/http';
import { check } from 'k6';
export const options = { vus: 20, duration: '90s', thresholds: { http_req_failed: ['rate==0'] } };
export default function () {
  const r = http.get(`${__ENV.BASE_URL}/slow?seconds=20`, { timeout: '35s' });
  check(r, { 'drained request completed': x => x.status === 200 && x.json('status') === 'completed' });
}
