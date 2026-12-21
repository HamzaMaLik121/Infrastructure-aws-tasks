import http from 'k6/http';
import { check, sleep } from 'k6';
import { Counter, Trend } from 'k6/metrics';
const errors = new Counter('http_errors');
const latency = new Trend('tracking_latency', true);
export const options = {
  stages: [
    { duration: '1m', target: 30 },
    { duration: '2m', target: 150 },
    { duration: '3m', target: 150 },
    { duration: '1m', target: 0 },
  ],
  thresholds: { http_req_failed: ['rate<0.01'], http_req_duration: ['p(95)<500'] },
};
export default function () {
  const base = __ENV.BASE_URL || 'http://localhost:8080';
  const r = http.get(`${base}/api/v2/status`, { tags: { endpoint: 'tracking' } });
  latency.add(r.timings.duration);
  if (!check(r, { 'status 200': x => x.status === 200 })) errors.add(1);
  sleep(1);
}
