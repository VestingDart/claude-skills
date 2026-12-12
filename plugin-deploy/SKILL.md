---
name: plugin-deploy
description: >
  Ein Paper- oder Velocity-Plugin (z.B. VoidCore) sicher auf den Live-Minecraft-Server bringen:
  aus sauberem Git-Stand bauen, JAR prüfen (Artefakt, Version, main-Klasse, api-version,
  Java-Version, keine eingepackte Server-API), lokal probestarten, Backup von JAR, Config und
  Datenbank, Spieler vorwarnen, alte JAR entfernen, Neustart statt /reload, Log prüfen, Rollback.
  Nutze ihn, sobald ein Plugin auf einen Server soll ("deploy das Plugin", "neue Version von
  VoidCore hochladen", "Plugin updaten", "auf den Root-Server bringen") oder nach einem Update etwas
  kaputt ist ("Plugin lädt nicht", "Ambiguous plugin name", "UnsupportedClassVersionError"). Nicht
  für Web-Deployments (live-test-nach-merge), Plugin-Code (java-tutor) oder Server-Sicherheit
  (security-watchdog).
---

# Plugin-Deploy

Auf dem Server spielen echte Spieler. Ein kaputtes Plugin heisst: Server startet nicht, Spieler
fliegen raus, im schlimmsten Fall gehen Daten verloren (Inventare, Kontostände, Claims). Dieser
Skill sorgt dafür, dass ein Update **vorher** geprüft ist und **jederzeit** zurückgerollt werden
kann.

Grundregel: **Jede Aktion auf dem Live-Server braucht sein ausdrückliches OK im Gespräch**:
Hochladen, Stoppen, Starten, Löschen, Datenbank-Änderungen. Lesen (Logs, Ordner, Status) geht ohne
Nachfrage, sobald er den SSH-Zugang für die Sitzung freigegeben hat. Kein OK aus einer früheren
Sitzung übernehmen.

**Das Skill-Repo ist öffentlich.** Hostnamen, IPs, Pfade, Benutzernamen, Dienstnamen und alles
andere über seinen Server gehören in die lokale Notiz (Schritt 0), nie in dieses Repo.

---

## 0. Das Setup kennen

Die Notiz mit seinem Server-Setup liegt lokal, ausserhalb jedes Repos:

```
~/.config/plugin-deploy/server.md
```

- **Gibt es sie:** lesen und benutzen. Wenn etwas nicht mehr stimmt (Pfad weg, Dienst umbenannt),
  die Notiz nach seinem OK korrigieren.
- **Gibt es sie nicht:** einmal erkunden (nur lesende Befehle, nach OK für SSH) und die Notiz nach
  der Vorlage [references/server-vorlage.md](references/server-vorlage.md) anlegen. Vor dem
  Speichern zeigen. Keine Passwörter, keine Secrets hinein, nur wie etwas heisst und wo es liegt.

Erkunden auf dem Server, in dieser Reihenfolge, beim ersten Treffer aufhören zu raten:

```bash
systemctl list-units --type=service --all | grep -iE 'paper|velocity|minecraft|mc|proxy|lobby'
docker ps --format '{{.Names}}\t{{.Image}}' 2>/dev/null
screen -ls 2>/dev/null; tmux ls 2>/dev/null
ls /var/lib/pterodactyl/volumes 2>/dev/null | head
find / -xdev \( -name 'paper*.jar' -o -name 'velocity*.jar' \) -not -path '*/plugins/*' 2>/dev/null
java -version 2>&1 | head -1
```

Daraus ergibt sich, wie die Server laufen (systemd, Docker, screen/tmux, Panel), wo die
`plugins`-Ordner liegen, welche Paper- und Velocity-Version und welche Java-Version laufen. Bei
einem Panel (Pterodactyl o.ä.) läuft Start/Stop über das Panel, nicht über `systemctl`.

**Nie** den Server-Prozess mit `kill -9` beenden: das umgeht das Speichern der Welten.

---

## 1. Bauen

- Arbeitsstand sauber: `git status` ohne Änderungen, auf `main` bzw. dem gemergten Stand (siehe
  `git-branch-pr-workflow`). Nicht von einem halbfertigen Branch auf den Live-Server.
- **Version hochzählen** (`build.gradle(.kts)` / `pom.xml`), keine `-SNAPSHOT` für Live. So steht
  im Log, was läuft, und das Backup ist eindeutig.
- Bauen mit dem Wrapper des Projekts: `./gradlew clean build` (bzw. `shadowJar`) oder
  `mvn clean package`. Tests müssen grün sein.
- Das **richtige Artefakt** nehmen: bei Shadow die JAR ohne Zusatz oder mit `-all`, nie `-plain`,
  `-sources`, `-javadoc`.

## 2. JAR prüfen

```bash
python3 ~/.claude/skills/plugin-deploy/scripts/jar-check.py build/libs/<Plugin>.jar \
  --java <Java auf dem Server> --mc <Paper-Version> --name <Plugin-Name>
```

Prüft Plugin-Beschreibung, nicht ersetzte Platzhalter (`${version}`), main-Klasse, api-version
gegen den Server, Bytecode gegen die Java-Version des Servers und ob Server-API oder Adventure mit
eingepackt wurden. Fehler beheben, bevor es weitergeht. Werte für `--java` und `--mc` aus der
Setup-Notiz.

## 3. Lokal probestarten

Bei jeder Änderung, die mehr ist als ein Text: lokal mit derselben Paper- bzw. Velocity-Version
starten. Kostet zwei Minuten und fängt Ladefehler, Abhängigkeiten und kaputte Configs ab.

```bash
bash ~/.claude/skills/plugin-deploy/scripts/probestart.sh \
  --server ~/minecraft-test/paper-<version>.jar \
  --plugin build/libs/<Plugin>.jar [--plugin <Abhängigkeit>.jar] \
  --eula [--config plugins/<Plugin>=<kopie-der-live-config>]
```

- Die Server-JAR in **genau der Version des Live-Servers** einmal herunterladen (Paper/Velocity von
  papermc.io) und lokal ablegen, z.B. in `~/minecraft-test/`.
- `--eula` nur anhängen, wenn er die Minecraft-EULA akzeptiert hat (einmal fragen).
- Hängt das Plugin von anderen Plugins ab (`depend` / `dependencies`), diese mit `--plugin` dazu.
- Live-Config testen: Kopie ohne Passwörter mit `--config`. Datenbank-Verbindungen schlagen lokal
  meist fehl; dann im Log prüfen, dass **nur** das fehlschlägt.
- Ergebnis: Exit 0 heisst sauber gestartet und Plugin geladen.

## 4. Vorbereiten auf dem Server

1. **Zeitpunkt:** wenig Spieler online. Ein Neustart des **Velocity-Proxys** wirft alle Spieler
   raus; ein Neustart eines **Paper-Backends** nur die auf diesem Server (je nach Setup werden sie
   in die Lobby geschickt). Das ihm so sagen.
2. **Vorwarnen:** im Spiel und/oder auf Discord, mit Zeit («Neustart in 5 Minuten, ca. 1 Minute
   Pause»). Wie er das macht, steht in der Setup-Notiz oder er sagt es.
3. **Backup**, mit Zeitstempel, **ausserhalb** des `plugins`-Ordners:
   ```bash
   ts=$(date +%Y%m%d-%H%M)
   mkdir -p <backup-ordner>/$ts
   cp plugins/<Plugin>*.jar <backup-ordner>/$ts/
   cp -r plugins/<Plugin>/ <backup-ordner>/$ts/<Plugin>-daten/
   ```
   Ändert die neue Version das Datenbankschema oder Daten: zusätzlich DB-Dump
   (`mysqldump --single-transaction <db> > <backup-ordner>/$ts/<db>.sql` bzw. `pg_dump`), und
   prüfen, dass die Datei nicht leer ist.
4. **Neue JAR hochladen** in einen Ordner neben `plugins` (z.B. `<server>/deploy/`), noch nicht in
   `plugins`:
   ```bash
   scp build/libs/<Plugin>-<version>.jar <ssh-alias>:<server>/deploy/
   ```
   Dann auf dem Server die Prüfsumme vergleichen (`sha256sum` lokal und dort).

## 5. Tauschen und neu starten

Erst nach seinem OK für genau diesen Schritt.

1. Server **sauber stoppen** (Setup-Notiz: `systemctl stop …`, `stop` in der Konsole, Panel).
   Warten, bis der Prozess wirklich weg ist.
2. **Alte JAR aus `plugins/` entfernen** (sie liegt im Backup), neue hineinschieben:
   ```bash
   ls <backup-ordner>/$ts/<Plugin>*.jar   # Backup da? Sonst hier aufhören.
   rm plugins/<Plugin>-<alte-version>.jar
   mv deploy/<Plugin>-<version>.jar plugins/
   ls plugins/ | grep -i <Plugin>    # genau eine JAR
   ```
   Zwei Versionen im `plugins`-Ordner führen zu «Ambiguous plugin name» und es lädt die falsche
   oder keine.
3. **Config nicht überschreiben.** Die bestehende `config.yml` bleibt. Neue Schlüssel ergänzt das
   Plugin selbst (wenn es so programmiert ist) oder er von Hand, nach Diff gegen die Default-Config.
4. Server **starten** und das Log mitlesen, bis «Done» kommt.

**Nie `/reload`, `/reload confirm`, PlugMan oder Ähnliches.** Paper warnt selbst davor: Listener
und Tasks bleiben doppelt registriert, Speicher läuft voll, Daten werden doppelt oder gar nicht
gespeichert. Immer ein echter Neustart.

## 6. Prüfen

- Log seit dem Start (Setup-Notiz: `journalctl -u … --since "5 min ago"`, `logs/latest.log`,
  `docker logs`):
  ```bash
  grep -nE 'ERROR|SEVERE|Exception|Could not load|Ambiguous plugin name|Enabling <Plugin>' logs/latest.log
  ```
- `Enabling <Plugin> v<neue Version>` (Paper) bzw. `Loaded plugin <id> <version>` (Velocity) muss
  da sein, mit der **neuen** Versionsnummer.
- Im Spiel: der wichtigste Befehl des Plugins funktioniert, `/plugins` (Paper) bzw.
  `/velocity plugins` zeigt es grün.
- 10 Minuten beobachten: Log auf neue Fehler, TPS (`/tps`, `/mspt`) normal.

## 7. Rollback, wenn etwas nicht stimmt

Nicht lange auf dem Live-Server debuggen. Wenn das Plugin nicht lädt oder Fehler wirft, die
Spieler betreffen:

1. Stoppen.
2. Neue JAR raus, alte JAR aus dem Backup zurück in `plugins/`.
3. Hat die neue Version die Daten oder Config verändert: Datenordner und ggf. DB-Dump aus dem Backup
   zurück (DB-Restore nur nach ausdrücklichem OK, das überschreibt alles seit dem Backup).
4. Starten, prüfen wie in Schritt 6.
5. Danach in Ruhe lokal mit `probestart.sh` und der Live-Config den Fehler nachstellen.

## 8. Festhalten

Eine Zeile pro Deploy in `~/.config/plugin-deploy/deploy-log.md`:

```
2026-12-13 20:15  VoidCore 1.4.0 → proxy  ok  (Backup 20261213-2010)  Änderung: /tpa-Cooldown
```

Damit ist später klar, welche Version wann live ging und welches Backup dazu gehört.

---

## Typische KI-Fehler beim Deploy

| KI-Standard | Stattdessen |
|---|---|
| `/reload` oder PlugMan «um den Neustart zu sparen» | Neustart |
| neue JAR neben die alte in `plugins/` kopiert | alte raus (ins Backup), genau eine JAR |
| Backup als `Plugin-old.jar` **in** `plugins/` | Backup-Ordner ausserhalb, sonst lädt Paper beide |
| JAR in `plugins/` überschrieben, während der Server läuft | erst stoppen, dann tauschen |
| `-plain.jar` oder SNAPSHOT hochgeladen | `jar-check.py`, feste Version |
| Default-`config.yml` aus der JAR über die Live-Config kopiert | Live-Config behalten, Änderungen gezielt |
| Paper-API oder Adventure in die JAR geshadet | `compileOnly`, von `jar-check.py` erkannt |
| Server-Pfade und Dienstnamen geraten | aus der Setup-Notiz oder erkunden |
| Hostname, IP oder Pfade ins Skill-Repo geschrieben | nur in `~/.config/plugin-deploy/` |
| `kill -9` auf den Server-Prozess | sauber stoppen, warten |
| Hochladen und Neustart in einem Rutsch ohne Nachfrage | OK vor jedem Schritt, der den Live-Server ändert |
| Fehler live debuggen, während Spieler warten | Rollback, dann lokal nachstellen |
| DB-Migration ohne Dump | Dump vorher, Grösse prüfen |

---

## Melden

Am Ende in wenigen Zeilen:

- welche Version auf welchen Server, wann
- Ergebnis von `jar-check.py` und `probestart.sh`
- wo das Backup liegt
- Log-Prüfung: geladen mit neuer Version, Fehler ja/nein
- was er noch selbst im Spiel testen sollte
