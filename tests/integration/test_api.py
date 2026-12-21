import json, os, unittest, urllib.request, urllib.error, time
BASE = os.getenv("BASE_URL", "http://127.0.0.1:8080")
def get(path):
    with urllib.request.urlopen(BASE + path, timeout=35) as r:
        return r.status, json.loads(r.read())
class ApiTests(unittest.TestCase):
    def test_health(self):
        status, body = get('/health'); self.assertEqual(status, 200); self.assertEqual(body['status'], 'healthy')
    def test_legacy_compatibility(self):
        _, old = get('/api/v1/status'); _, new = get('/api/v2/status')
        self.assertEqual(old, new)
    def test_release(self):
        _, body = get('/release'); self.assertTrue(body['release']); self.assertTrue(body['hostname'])
    def test_database_disabled_is_explicit(self):
        try:
            status, body = get('/db/health')
        except urllib.error.HTTPError as exc:
            status, body = exc.code, json.loads(exc.read())
        self.assertEqual(status, 503)
        self.assertEqual(body['database'], 'not_configured')
    def test_photo_storage_requires_cloud_configuration(self):
        req = urllib.request.Request(BASE + '/photos?key=demo/photo.jpg', data=b'abc', headers={'Content-Type':'image/jpeg'}, method='POST')
        try:
            urllib.request.urlopen(req, timeout=5)
            self.fail('expected photo storage to be unconfigured locally')
        except urllib.error.HTTPError as exc:
            self.assertEqual(exc.code, 503)
    def test_slow_request(self):
        started=time.time(); _, body=get('/slow?seconds=1')
        self.assertGreaterEqual(time.time()-started, 1); self.assertEqual(body['status'], 'completed')
if __name__ == '__main__': unittest.main(verbosity=2)
