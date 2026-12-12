#!/usr/bin/env bash
# Sucht in einem Projekt nach typischen KI-Fehlern bei Sicherheit, Datenschutz und Datenbanken.
# Gibt Hinweise aus, keine Urteile: jeden Treffer ansehen und entscheiden.
#
# Aufruf:  ki-sicherheit-check.sh [ordner]      (Standard: .)
# Exit 0:  keine Treffer, Exit 1: Treffer gefunden, Exit 2: Ordner fehlt.

set -uo pipefail

dir=${1:-.}
[ -d "$dir" ] || { echo "Ordner nicht gefunden: $dir" >&2; exit 2; }

# Code- und Config-Dateien, ohne Abhängigkeiten, Build-Ausgaben und Lockfiles
files=()
while IFS= read -r -d '' f; do files+=("$f"); done < <(
  find "$dir" \( -name node_modules -o -name dist -o -name build -o -name .next -o -name .git \
                 -o -name target -o -name .gradle -o -name vendor -o -name coverage \) -prune -o \
    -type f \( -name '*.js' -o -name '*.mjs' -o -name '*.cjs' -o -name '*.ts' -o -name '*.tsx' \
               -o -name '*.jsx' -o -name '*.vue' -o -name '*.svelte' -o -name '*.astro' \
               -o -name '*.html' -o -name '*.css' -o -name '*.scss' -o -name '*.java' -o -name '*.kt' \
               -o -name '*.py' -o -name '*.php' -o -name '*.sql' -o -name '*.rules' \
               -o -name '*.yml' -o -name '*.yaml' -o -name '*.properties' -o -name '*.env*' \
               -o -name '*.sh' -o -name 'Dockerfile' \) \
    -not -name '*.min.js' -not -name '*.d.ts' -not -name '*.lock' -not -name 'package-lock.json' \
    -not -name 'ki-sicherheit-check.sh' -print0)

[ ${#files[@]} -gt 0 ] || { echo "Keine passenden Dateien in $dir"; exit 0; }

total=0
check() {
  local label=$1 pattern=$2 mode=${3:-E} flags=${4:-}
  local out="" f hits
  for f in "${files[@]}"; do
    hits=$(grep -n"$mode""$flags" -- "$pattern" "$f" 2>/dev/null | cut -c1-160) || continue
    out+=$(printf '%s\n' "$hits" | sed "s|^|  $f:|")$'\n'
  done
  if [ -n "$out" ]; then
    local n; n=$(printf '%s' "$out" | grep -c .)
    total=$((total + n))
    printf '\n%s (%d)\n%s' "$label" "$n" "$out"
  fi
}

echo "== Cookies, Tracking, externe Einbindungen =="
check "Google Fonts vom Google-CDN (selbst hosten)" \
  'fonts\.(googleapis|gstatic)\.com'
check "Tracking-Dienst eingebunden (nur nach Einwilligung laden)" \
  'googletagmanager\.com|google-analytics\.com|gtag\(|connect\.facebook\.net|fbq\(|hotjar\.com|clarity\.ms'
check "YouTube/Maps/Vimeo-Embed (Zwei-Klick-Lösung)" \
  '<iframe[^>]*(youtube|vimeo|google\.com/maps|maps\.google)'
check "Script von Fremd-CDN (bündeln oder SRI-Hash)" \
  '<script[^>]+src=["'"'"']https?://(unpkg\.com|cdn\.jsdelivr\.net|cdnjs\.cloudflare\.com)'
check "reCAPTCHA (nur nach Einwilligung)" \
  'google\.com/recaptcha|grecaptcha'

echo
echo "== Personenbezogene Daten in Logs =="
check "Request-Body, Passwort oder Token geloggt" \
  '(console\.(log|info|debug)|logger\.(info|debug|warn)|log\.(info|debug)|print(ln)?)\(.*(req\.body|request\.body|password|passwort|token|secret|authorization)' E i

echo
echo "== Passwörter, Tokens, Sessions =="
check "Schwacher Hash (für Passwörter argon2id/bcrypt)" \
  "createHash\\(['\"](md5|sha1|sha256)['\"]|MessageDigest\\.getInstance\\(\"(MD5|SHA-1|SHA-256)\"|hashlib\\.(md5|sha1|sha256)\\(|\\bmd5\\(|DigestUtils\\.(md5|sha1|sha256)"
check "Unsicherer Zufall (für Tokens crypto/SecureRandom)" \
  'Math\.random\(\)|new Random\(\)|random\.(random|randint|choice)\('
check "Token/Session im localStorage (besser httpOnly-Cookie)" \
  'localStorage\.setItem\(.*(token|jwt|session|auth)' E i
check "JWT nur dekodiert statt verifiziert" \
  'jwt\.decode\(|jwt_decode\(|jwtDecode\('
check "Cookie ohne Schutz-Flags" \
  'httpOnly:\s*false|secure:\s*false|setHttpOnly\(false\)|setSecure\(false\)'

echo
echo "== Datenbank =="
check "SQL per String-Zusammenbau" \
  '\b(SELECT|INSERT INTO|UPDATE|DELETE FROM)\b[^;]*(["'"'"'`] *\+ *[a-zA-Z_]|\$\{)' E
check "Unsichere Raw-Query im ORM" \
  '\$queryRawUnsafe|\$executeRawUnsafe|createStatement\(\)'
check "Request-Body direkt ins Modell (Mass Assignment)" \
  '\.(create|update|updateOne|findByIdAndUpdate|insert)\([^)]*req\.body\)|new [A-Z][a-zA-Z]*\(req\.body\)'
check "Firebase-Regeln offen" \
  'allow (read|write|read, write):\s*if true'
check "Supabase service_role im Frontend-Kontext" \
  '(VITE_|NEXT_PUBLIC_|REACT_APP_|PUBLIC_)[A-Z_]*SERVICE_ROLE'
check "RLS abgeschaltet" \
  'disable row level security' E i
check "Geldbetrag als float/double" \
  '(float|double|Double|Float)\s+[a-zA-Z_]*(price|preis|balance|amount|betrag|money|geld|coins)' E i
check "DB-Port nach außen veröffentlicht (docker-compose)" \
  '^\s*-\s*["'"'"']?(0\.0\.0\.0:)?(3306|5432|27017|6379):'

echo
echo "== Secrets =="
check "Secret im Frontend-Präfix (für jeden lesbar)" \
  '(VITE_|NEXT_PUBLIC_|REACT_APP_|PUBLIC_)[A-Z_]*(SECRET|PRIVATE|PASSWORD|SERVICE|API_KEY)'
check "Hartkodiertes Secret oder schwacher Fallback" \
  '(secret|password|passwort|api_?key|token)\s*[:=]\s*["'"'"'](changeme|secret|password|123456|admin|test)["'"'"']|\|\|\s*["'"'"'](secret|changeme|dev-secret)["'"'"']|sk_live_[0-9a-zA-Z]{10,}|AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY' E i

echo
echo "== Sicherung abgeschaltet =="
check "CORS für alle offen" \
  "origin:\\s*['\"]\\*['\"]|origin:\\s*true|Access-Control-Allow-Origin['\"]?,?\\s*['\"]\\*|allowedOrigins\\(\"\\*\"\\)"
check "TLS-Prüfung abgeschaltet" \
  'rejectUnauthorized:\s*false|NODE_TLS_REJECT_UNAUTHORIZED|verify\s*=\s*False|curl\s+(-k|--insecure)|TrustAllCerts|X509TrustManager'
check "chmod 777 / Rechte zu weit" \
  'chmod\s+(-R\s+)?(777|666)'
check "Unsichere HTML-Ausgabe (XSS bei Nutzerdaten)" \
  'dangerouslySetInnerHTML|v-html=|\{@html |\.innerHTML\s*='
check "CSP aufgeweicht" \
  "'unsafe-inline'|'unsafe-eval'"
check "Shell-Befehl aus String gebaut" \
  'exec\(\s*[`"'"'"'][^)]*(\+|\$\{)|Runtime\.getRuntime\(\)\.exec\(|shell=True'

if [ -f "$dir/.gitignore" ] || git -C "$dir" rev-parse --git-dir >/dev/null 2>&1; then
  echo
  echo "== Git =="
  if find "$dir" -maxdepth 3 -name '.env' -not -path '*/node_modules/*' | grep -q .; then
    if ! git -C "$dir" check-ignore -q .env 2>/dev/null; then
      echo "  .env vorhanden, aber nicht von .gitignore erfasst"
      total=$((total + 1))
    fi
  fi
  committed=$(git -C "$dir" log --all --oneline -- '.env' '*/.env' 2>/dev/null | head -3)
  if [ -n "$committed" ]; then
    echo "  .env war schon einmal committet (Secrets als kompromittiert ansehen und tauschen):"
    printf '%s\n' "$committed" | sed 's/^/    /'
    total=$((total + 1))
  fi
fi

echo
if [ $total -eq 0 ]; then
  echo "Keine Treffer."
  exit 0
fi
echo "$total Treffer. Jeden ansehen: beheben oder in einem Satz begründen."
exit 1
