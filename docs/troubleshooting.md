# Troubleshooting Write-up

## Scenario 1: Application service stopped
- **Break:** `sudo systemctl stop webapp`
- **Symptom:** `curl http://localhost/health` returned `502 Bad Gateway`
- **Diagnosis:**
  - `systemctl status webapp` showed `inactive (dead)`
  - `journalctl -u webapp` showed the service was stopped
  - `ss -tulpn | grep 5000` showed nothing listening on port 5000
  - Conclusion: nginx was fine, but the backend app was down
- **Fix:** `sudo systemctl start webapp`, then curl returned `200 OK`

## Scenario 2: Typo in nginx config
- **Break:** changed `proxy_pass` to `proxy_pas` in the site config
- **Symptom:** `systemctl reload nginx` failed ("Reload failed")
- **Diagnosis:** `sudo nginx -t` and `systemctl status nginx` showed
  `unknown directive "proxy_pas"` with the file name and line number
- **Fix:** corrected the spelling, ran `nginx -t` (syntax ok), reloaded nginx,
  curl returned `200 OK`
- **Lesson:** always run `nginx -t` before reloading. nginx kept serving the
  old config, so the site never went down.
