# claude-skills

Eigene Skills für Claude Code. Ein Skill ist ein Ordner mit einer `SKILL.md`: Claude liest die
Beschreibung oben in der Datei und lädt den Rest, sobald eine Aufgabe dazu passt. So arbeitet
Claude bei wiederkehrenden Dingen jedes Mal gleich, ohne dass man es neu erklären muss.

Alle Skills sind auf Deutsch und auf mein Setup zugeschnitten: Minecraft-Server mit
Paper/Velocity, Websites und Node-Backends, Fitness-App mit Strava, Obsidian-Vault, CachyOS.

## Übersicht

### Code und Git

| Skill | Wofür |
|---|---|
| [`git-branch-pr-workflow`](git-branch-pr-workflow/SKILL.md) | Vor neuer Arbeit einen passenden Branch anlegen, beim Pushen einen PR nach `main` öffnen |
| [`java-tutor`](java-tutor/SKILL.md) | Java- und Paper/Velocity-Code erklären statt nur reparieren |
| [`linux-tutor`](linux-tutor/SKILL.md) | Terminal, pacman, systemd und Fehlermeldungen auf CachyOS erklären |
| [`idea-challenger`](idea-challenger/SKILL.md) | Ideen und Konzepte kritisch hinterfragen, bevor gebaut wird |

### Sicherheit und Datenschutz

| Skill | Wofür |
|---|---|
| [`ki-sicherheitsfehler`](ki-sicherheitsfehler/SKILL.md) | Beim Bauen die typischen KI-Fehler vermeiden: Cookies ohne Einwilligung, Passwörter mit SHA256, SQL per String, Secrets im Frontend, Sicherungen abschalten. Mit Prüfskript |
| [`security-watchdog`](security-watchdog/SKILL.md) | Fertigen Code und Server-Config auf ausnutzbare Lücken prüfen, mit Schweregrad und Fix. Mit Hook, der einmal pro Session erinnert |

`ki-sicherheitsfehler` greift **vor** dem Code, `security-watchdog` **danach**.

### Web und Oberflächen

| Skill | Wofür |
|---|---|
| [`web-design`](web-design/SKILL.md) | Vor jeder Website eine eigene Designrichtung festlegen statt Standard-KI-Look |
| [`ui-ohne-ki-look`](ui-ohne-ki-look/SKILL.md) | Einzelne Komponenten ohne KI-Standard bauen (keine Emoji-Icons, keine Karten für alles). Mit Prüfskript |
| [`ki-look-aufraeumen`](ki-look-aufraeumen/SKILL.md) | Eine bestehende Website komplett durchgehen und den KI-Look ersetzen |
| [`ui-vorschau-ohne-login`](ui-vorschau-ohne-login/SKILL.md) | Oberflächen selbst ansehen und screenshotten, auch wenn die App einen Login braucht |
| [`live-test-nach-merge`](live-test-nach-merge/SKILL.md) | Nach dem Merge prüfen, ob die Änderung wirklich live ist (Vercel, Supabase) |

### Minecraft-Server

| Skill | Wofür |
|---|---|
| [`plugin-deploy`](plugin-deploy/SKILL.md) | Plugin sicher auf den Live-Server: JAR prüfen, lokal probestarten, Backup, Neustart statt `/reload`, Rollback. Mit `jar-check.py` und `probestart.sh` |

Dazu `java-tutor` für den Plugin-Code und `security-watchdog` für die Server-Sicherheit.

### Sport und Training

| Skill | Wofür |
|---|---|
| [`triathlon-coach`](triathlon-coach/SKILL.md) | Inhalt von Trainingsplänen: Phasen, Verteilung, Intensität, Steigerung, Koppeltraining, Schwimmtechnik. Mit Einheiten-Baukasten |
| [`trainingsplan-format`](trainingsplan-format/SKILL.md) | Pläne im Format plan-v1 für die Fitness-App schreiben und mit dem Parser der App prüfen |
| [`wochen-review`](wochen-review/SKILL.md) | Plan gegen Strava vergleichen, Intensität prüfen, drei Konsequenzen für nächste Woche |
| [`wettkampf-vorbereitung`](wettkampf-vorbereitung/SKILL.md) | Taper, Pacing, Verpflegung, Checkliste, Zeitplan und Plan B fürs Rennen |

So greifen sie ineinander:

```
wochen-review  →  triathlon-coach  →  trainingsplan-format  →  Import in die App
(was war)         (was kommt rein)    (wie es aussieht)
                         ↓
               wettkampf-vorbereitung  (die letzten Wochen vor einem Rennen)
```

Die Sport-Skills lesen Zonen, Paces und Ziele zur Laufzeit aus Strava, dem App-Export und
(wenn aktiv) Garmin über athletedata. Im Repo stehen keine persönlichen Werte.

### Obsidian

| Skill | Wofür |
|---|---|
| [`obsidian-documentation`](obsidian-documentation/SKILL.md) | Nach komplizierter Arbeit eine Doku im Vault anbieten |
| [`obsidian-vault-organizer`](obsidian-vault-organizer/SKILL.md) | Ordnerstruktur im Vault sauber halten, Notizen an den richtigen Ort |

### Hackathon

Zehn Skills vom Kickoff bis zur Retro, alle nur im Hackathon-Kontext aktiv. Übersicht und
Reihenfolge: [hackathon/README.md](hackathon/README.md).

### Skills selbst

| Skill | Wofür |
|---|---|
| [`skills-update-check`](skills-update-check/SKILL.md) | Prüfen, ob auf diesem Gerät alle Skills aktuell sind, und sie holen |

## Einrichtung

Einmal pro Gerät:

```bash
git clone https://github.com/VestingDart/claude-skills.git ~/claude-skills
mkdir -p ~/.claude/skills
~/claude-skills/link-skills.sh            # Vorschau, ändert nichts
~/claude-skills/link-skills.sh --apply    # fehlende Links anlegen
```

Danach Claude Code neu starten.

`link-skills.sh` legt für jeden Skill einen eigenen Symlink in `~/.claude/skills/` an, weil Claude
Code Skills nur eine Ebene tief findet (die Hackathon-Skills liegen eine Ebene tiefer). Es löscht
und überschreibt nie etwas und meldet falsche, verwaiste oder doppelte Links. Ist
`~/.claude/skills` noch ein einzelner Symlink auf das Repo (alter Aufbau), bricht es ab; die
Umstellung steht in [hackathon/README.md](hackathon/README.md#gerät-mit-altem-aufbau).

Den Hook von `security-watchdog` trägt man separat in `~/.claude/settings.json` ein, siehe dort.

## Aktualisieren

```bash
cd ~/claude-skills && git pull
./link-skills.sh --apply    # nur nötig, wenn neue Skills dazukamen
```

Oder Claude fragen: «sind meine Skills aktuell?» (`skills-update-check`).

## Einen Skill anlegen oder ändern

- **Ordnername = `name` im Frontmatter**, sonst warnt `link-skills.sh`.
- **Beschreibung höchstens 1024 Zeichen.** Was darüber liegt, schneidet Claude Code ab. In die
  Beschreibung gehört, wann der Skill greift (mit typischen Sätzen) und wann nicht (mit Verweis auf
  den Nachbar-Skill).
- **Das Repo ist öffentlich.** Keine Passwörter, Tokens, IPs, Server-Pfade, Gesundheits- oder
  Trainingswerte. Solche Daten liest der Skill zur Laufzeit oder aus einer lokalen Datei
  ausserhalb des Repos (Beispiel: `plugin-deploy` mit `~/.config/plugin-deploy/server.md`).
- Längere Nachschlage-Teile nach `references/`, Prüfskripte nach `scripts/`. Skripte geben
  Hinweise mit klarem Exit-Code (0 ok, 1 Befund, 2 Aufruf falsch) und ändern nichts ungefragt.
- Neue Skills und Änderungen über einen eigenen Branch und PR (`git-branch-pr-workflow`).
- Nach dem Merge auf jedem Gerät `git pull` und `link-skills.sh --apply`.

## Aufbau

```
<skill>/
  SKILL.md          Beschreibung (Frontmatter) und Anleitung
  references/       optional: Nachschlagen, Vorlagen
  scripts/          optional: Prüf- und Hilfsskripte
  hooks/            optional: Hook-Skripte für settings.json
  evals/            optional: Testfälle für den Skill
hackathon/<skill>/  gruppierte Skills, eigene README
link-skills.sh      verlinkt alle Skills nach ~/.claude/skills
synced/             Cache des claude.ai-Syncs, nicht im Repo
```
