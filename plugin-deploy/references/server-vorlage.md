# Server-Setup (Vorlage)

Vorlage für `~/.config/plugin-deploy/server.md`. Die ausgefüllte Datei liegt **nur lokal** auf
seinem Rechner, nie in einem Repo. Keine Passwörter, Tokens oder Secrets: nur Namen und Pfade.

```markdown
# Server-Setup für plugin-deploy
Stand: JJJJ-MM-TT

## Zugang
- SSH: Alias `<alias>` aus ~/.ssh/config (Key-Login)
- Benutzer für die Server-Dateien: <user>

## Dienste
| Server | Typ | Version | Start/Stop | Ordner | Log |
|---|---|---|---|---|---|
| Proxy | Velocity | 3.x | systemctl start/stop <unit> | /pfad/proxy | journalctl -u <unit> |
| Lobby | Paper | 1.21.x | ... | /pfad/lobby | logs/latest.log |
| Survival | Paper | 1.21.x | ... | /pfad/survival | logs/latest.log |

- Java auf dem Server: <Hauptversion>
- Läuft über: systemd / Docker / screen / tmux / Panel

## Plugins, die ich deploye
| Plugin | Auf welchen Servern | Abhängigkeiten | Datenbank |
|---|---|---|---|
| <Plugin> | Proxy | – | ja / nein |

## Backups
- Ordner für Deploy-Backups: /pfad/deploy-backups
- Datenbank-Dump: mysqldump / pg_dump, Datenbankname <db>
- Bestehende automatische Backups (Welt, DB): wie und wann

## Spieler informieren
- im Spiel: <Befehl, z.B. Broadcast-Plugin>
- Discord: <Kanal>

## Lokaler Probestart
- Paper-JAR: ~/minecraft-test/paper-<version>.jar
- Velocity-JAR: ~/minecraft-test/velocity-<version>.jar
- EULA akzeptiert: ja / nein
```
