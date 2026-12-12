#!/usr/bin/env bash
# Startet einen Wegwerf-Server (Paper oder Velocity) lokal mit den angegebenen Plugins,
# wartet auf "Done", stoppt ihn und meldet, ob die Plugins sauber geladen wurden.
# Der Live-Server wird nie angefasst. Alles passiert in einem neuen Temp-Ordner.
#
# Aufruf:
#   probestart.sh --server paper.jar --plugin build/libs/MeinPlugin.jar [--plugin weitere.jar]
#                 [--config plugins/MeinPlugin=pfad/zur/config] [--eula] [--port 25599]
#                 [--timeout 240] [--java /pfad/zu/java] [--keep]
#
#   --eula     nötig bei Paper: bestätigt, dass die Minecraft-EULA akzeptiert ist
#              (https://aka.ms/MinecraftEULA). Wird nur in den Temp-Ordner geschrieben.
#   --config   kopiert einen Ordner in den Testserver (Ziel relativ zum Server-Ordner),
#              z.B. eine Kopie der Live-Config ohne Passwörter
#   --keep     Temp-Ordner danach nicht löschen (zum Nachsehen)
#
# Exit 0: gestartet, keine Fehler im Log. 1: Fehler im Log oder Plugin nicht geladen.
# 2: Aufruf falsch. 3: Server nicht innerhalb des Timeouts fertig.

set -uo pipefail

server="" eula=false port=25599 timeout=240 java=java keep=false
plugins=() configs=()

while [ $# -gt 0 ]; do
  case $1 in
    --server)  server=$2; shift 2 ;;
    --plugin)  plugins+=("$2"); shift 2 ;;
    --config)  configs+=("$2"); shift 2 ;;
    --eula)    eula=true; shift ;;
    --port)    port=$2; shift 2 ;;
    --timeout) timeout=$2; shift 2 ;;
    --java)    java=$2; shift 2 ;;
    --keep)    keep=true; shift ;;
    -h|--help) sed -n '2,21p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Unbekannte Option: $1" >&2; exit 2 ;;
  esac
done

[ -f "$server" ] || { echo "Server-JAR fehlt: --server <paper.jar|velocity.jar>" >&2; exit 2; }
[ ${#plugins[@]} -gt 0 ] || { echo "Mindestens ein --plugin angeben" >&2; exit 2; }
for p in "${plugins[@]}"; do [ -f "$p" ] || { echo "Plugin fehlt: $p" >&2; exit 2; }; done
command -v "$java" >/dev/null || { echo "Java nicht gefunden: $java" >&2; exit 2; }

# Paper oder Velocity? (Paperclip enthält META-INF/versions.list, Velocity die Klasse VelocityServer)
if unzip -l "$server" 2>/dev/null | grep -q 'com/velocitypowered/proxy/'; then
  kind=velocity
else
  kind=paper
fi
if [ $kind = paper ] && ! $eula; then
  echo "Paper braucht die akzeptierte Minecraft-EULA. Wenn du sie akzeptierst: --eula anhängen." >&2
  exit 2
fi

if ss -ltn 2>/dev/null | awk '{print $4}' | grep -q ":$port\$"; then
  echo "Port $port ist belegt. Mit --port einen freien wählen." >&2
  exit 2
fi

dir=$(mktemp -d "${TMPDIR:-/tmp}/probestart.XXXXXX")
cleanup() {
  [ -n "${pid:-}" ] && kill "$pid" 2>/dev/null
  exec 3>&- 2>/dev/null
  if $keep; then echo "Testserver-Ordner behalten: $dir"; else rm -rf "$dir"; fi
}
trap cleanup EXIT

mkdir -p "$dir/plugins"
cp "$server" "$dir/server.jar"
for p in "${plugins[@]}"; do cp "$p" "$dir/plugins/"; done
for c in "${configs[@]}"; do
  target=${c%%=*} source=${c#*=}
  [ -e "$source" ] || { echo "Config fehlt: $source" >&2; exit 2; }
  mkdir -p "$dir/$target"
  cp -r "$source"/. "$dir/$target/"
done
$eula && echo "eula=true" > "$dir/eula.txt"

args=(-Xms512M -Xmx1536M -jar server.jar)
if [ $kind = paper ]; then
  args+=(--nogui --port "$port")
else
  args+=(--port "$port")
fi

echo "Starte $kind-Testserver in $dir (Port $port, Timeout ${timeout}s) ..."
mkfifo "$dir/stdin"
(cd "$dir" && exec "$java" "${args[@]}" < stdin > console.log 2>&1) &
pid=$!
exec 3>"$dir/stdin"

status=3
for ((i = 0; i < timeout; i++)); do
  if grep -qE 'Done \([0-9.,]+s\)' "$dir/console.log" 2>/dev/null; then status=0; break; fi
  if ! kill -0 "$pid" 2>/dev/null; then status=1; break; fi
  sleep 1
done

if kill -0 "$pid" 2>/dev/null; then
  echo stop >&3
  for ((i = 0; i < 60; i++)); do kill -0 "$pid" 2>/dev/null || break; sleep 1; done
  kill "$pid" 2>/dev/null
fi
wait "$pid" 2>/dev/null
pid=""

log="$dir/console.log"
echo
case $status in
  0) echo "Server ist hochgefahren." ;;
  1) echo "Server hat sich vor dem Start beendet." ;;
  3) echo "Server war nach ${timeout}s nicht fertig." ;;
esac

# Wurden die Plugins geladen?
echo
echo "Plugins"
missing=0
for p in "${plugins[@]}"; do
  name=$(python3 - "$p" <<'PY'
import sys, zipfile, json, re
z = zipfile.ZipFile(sys.argv[1]); n = set(z.namelist())
for f in ("paper-plugin.yml", "plugin.yml", "bungee.yml"):
    if f in n:
        m = re.search(r"^name:\s*['\"]?([^'\"\n]+)", z.read(f).decode("utf-8", "replace"), re.M)
        print(m.group(1).strip() if m else ""); sys.exit()
if "velocity-plugin.json" in n:
    print(json.loads(z.read("velocity-plugin.json")).get("id", "")); sys.exit()
print("")
PY
)
  if [ -z "$name" ]; then
    echo "  ? $(basename "$p"): Name nicht lesbar"
    missing=$((missing + 1))
  elif grep -qiE "Enabling $name v|Loaded plugin $name |\\[$name\\] Enabling" "$log"; then
    echo "  ok $name"
  else
    echo "  FEHLT $name: keine Lade-Meldung im Log"
    missing=$((missing + 1))
  fi
done

# Fehler im Log
errs=$(grep -nE 'ERROR\]|SEVERE|Exception|Error occurred while enabling|Could not load|Ambiguous plugin name|UnsupportedClassVersionError|NoClassDefFoundError|ClassNotFoundException' "$log" \
       | grep -vE 'Failed to fetch|Error while fetching version' | head -40)
if [ -n "$errs" ]; then
  echo
  echo "Fehler im Log (erste 40 Zeilen)"
  printf '%s\n' "$errs" | cut -c1-220 | sed 's/^/  /'
fi

warns=$(grep -cE 'WARN\]' "$log")
[ "$warns" -gt 0 ] && echo && echo "$warns Warnung(en) im Log, mit --keep behalten und ansehen, falls etwas fehlt."

if [ $status -ne 0 ]; then
  echo
  echo "Letzte Zeilen der Konsole"
  tail -20 "$log" | cut -c1-220 | sed 's/^/  /'
  exit $status
fi
[ -z "$errs" ] && [ $missing -eq 0 ] && { echo; echo "Probestart sauber."; exit 0; }
exit 1
