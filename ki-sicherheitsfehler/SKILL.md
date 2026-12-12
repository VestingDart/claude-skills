---
name: ki-sicherheitsfehler
description: >
  Verhindert die typischen Fehler, die ein Sprachmodell bei Sicherheit, Datenschutz und Datenbanken
  macht: Tracking und Cookies ohne Einwilligung, Google Fonts/YouTube/Maps ohne Zustimmung geladen,
  Cookie-Banner ohne gleichwertiges "Ablehnen", personenbezogene Daten in Logs, Passwörter mit
  SHA256/MD5 statt bcrypt/argon2, Tokens im localStorage, Math.random für Tokens, SQL per
  String-Zusammenbau, Supabase/Firebase ohne Zugriffsregeln, Secrets im Code oder im Frontend
  (VITE_/NEXT_PUBLIC_), und Fehler "beheben", indem man Prüfungen abschaltet (CORS *, TLS-Prüfung
  aus, chmod 777, RLS aus). Nutze diesen Skill IMMER, bevor Code gebaut oder geändert wird, der
  Login, Registrierung, Passwörter, Sessions, Cookies, Tracking/Analytics, Formulare mit
  persönlichen Daten, Datenbanken, Uploads, Zahlungen, E-Mails oder externe Einbindungen betrifft,
  auch wenn Sicherheit nicht erwähnt wird. Ebenfalls bei "ist das DSGVO-konform", "brauche ich
  einen Cookie-Banner", "Datenschutz prüfen", "typische KI-Fehler", "speichere das sicher".
  Nicht für die nachträgliche Prüfung auf ausnutzbare Lücken (dafür security-watchdog) und nicht
  für reine UI ohne Daten.
---

# KI-Sicherheitsfehler vermeiden

Ein Sprachmodell baut, was in den meisten Tutorials steht und am schnellsten läuft. Bei Sicherheit
und Datenschutz ist genau das oft falsch: Tutorials lassen Einwilligung, Hashing und Zugriffsregeln
weg, weil sie vom Thema ablenken. Das Ergebnis funktioniert in der Demo und ist live ein Problem,
bei VestingDart konkret, weil echte Spieler (darunter Minderjährige) und echte Käufer im Shop
Daten an seinen Code schicken und die Seite unter die DSGVO fällt.

Die Regel: **die Standardabkürzung erkennen und durch die richtige Lösung ersetzen, bevor der Code
steht**, nicht hinterher. Was hier steht, ist keine Checkliste zum Abhaken, sondern eine Liste von
Momenten, in denen du gleich den typischen Fehler machen würdest.

**Abgrenzung:**
- `security-watchdog` prüft nachträglich, was in fertigem Code **ausnutzbar** ist. Dieser Skill
  greift **beim Bauen** und deckt zusätzlich Cookies und Datenschutz ab.
- `/security-review` reviewt einen ganzen Branch auf Anfrage.

---

## Ablauf

### 1. Vor dem Bauen: Bereiche bestimmen

Kurz feststellen, welche der Bereiche unten die Aufgabe berührt (meist zwei oder drei), und nur
diese Abschnitte anwenden. Dazu im Projekt nachsehen, was schon da ist, statt Neues zu erfinden:

- gibt es schon einen Consent-Mechanismus, eine Auth-Bibliothek, eine DB-Schicht mit
  Prepared Statements, ein Logging mit Filter? Dann **diesen** verwenden.
- `package.json` / `pom.xml` / `build.gradle`: welche Bibliotheken sind vorhanden
  (`bcrypt`, `argon2`, `helmet`, `express-rate-limit`, `zod`, HikariCP)?
- `.gitignore`: steht `.env` drin?

### 2. Beim Bauen: die Ersatzregeln anwenden

Siehe die Abschnitte unten.

### 3. Danach: Prüfskript laufen lassen

```bash
bash ~/.claude/skills/ki-sicherheitsfehler/scripts/ki-sicherheit-check.sh <projektordner>
```

Das Skript sucht nach den Mustern dieser Datei. Es liefert Hinweise, keine Urteile: jeden Treffer
ansehen. Ein Treffer in einem Test oder einer Doku ist meist harmlos; ein Treffer im Server-Code
wird behoben oder in einem Satz begründet.

### 4. Melden

Am Ende in zwei bis vier Zeilen: welche Bereiche betroffen waren und was bewusst so gebaut wurde
("Passwörter mit argon2id, Session als httpOnly-Cookie, Google Fonts lokal eingebunden"). Wenn
etwas offen bleibt, das er entscheiden muss (Rechtstext, Anbieterwahl, Aufbewahrungsdauer), das
klar als offen benennen.

---

## Cookies, Tracking und externe Einbindungen

Rechtsgrundlage in Deutschland: § 25 TDDDG (früher TTDSG) für alles, was auf dem Gerät gespeichert
oder ausgelesen wird, plus DSGVO für personenbezogene Daten (eine IP-Adresse ist eine).

| KI-Standard | Stattdessen |
|---|---|
| Google Analytics, Meta Pixel, Hotjar etc. direkt im `<head>` oder in `index.html` | Script erst laden, **nachdem** die Einwilligung für genau diese Kategorie erteilt ist. Vorher existiert das `<script>`-Tag nicht im DOM. Alternative ohne Banner-Pflicht: cookielose, selbst gehostete Statistik (z.B. Plausible/Umami selbst gehostet, ohne IP-Speicherung) |
| Banner mit nur "OK" / "Verstanden" / "Akzeptieren" | "Alle ablehnen" auf **derselben Ebene** und **gleich auffällig** wie "Alle akzeptieren". Kein Ablehnen erst in einem Untermenü |
| Checkboxen für Kategorien vorausgewählt | nur "notwendig" ist fest aktiv, alles andere startet **aus** |
| Banner speichert die Wahl, aber Tracking lädt trotzdem | das Laden jedes Dienstes hängt technisch an der gespeicherten Einwilligung; testen: Seite im privaten Fenster öffnen, Netzwerk-Tab, nichts ablehnen oder akzeptieren: es darf keine Anfrage an Dritte rausgehen |
| Einwilligung nur einmal, danach kein Weg zurück | Link "Cookie-Einstellungen" im Footer, Widerruf so einfach wie die Erteilung |
| Banner auch für reine Session-Cookies gebaut | technisch notwendige Cookies (Login-Session, Warenkorb, die Consent-Wahl selbst, CSRF) brauchen keine Einwilligung. Gibt es **nur** solche, braucht es keinen Banner; dann einfach keinen bauen |
| Google Fonts per `fonts.googleapis.com` | Schriftdateien herunterladen und selbst ausliefern (`@font-face` mit lokalem Pfad, oder `@fontsource/*`). Ein Gericht hat den CDN-Weg als Datenschutzverstoß gewertet (LG München, 2022) |
| YouTube-/Vimeo-Embed, Google Maps, Twitter-Widget direkt eingebunden | Zwei-Klick-Lösung: Vorschaubild + Hinweis, erst nach Klick das `<iframe>` laden. YouTube mindestens über `youtube-nocookie.com`, aber auch das erst nach Klick |
| Bibliotheken über Fremd-CDN (`unpkg`, `jsdelivr`, `cdnjs`) | über den Build bündeln oder selbst ausliefern. Wenn doch CDN: mit `integrity`-Hash (SRI) |
| reCAPTCHA im Kontaktformular | erst nach Einwilligung oder datensparsame Alternative (Honeypot-Feld + Rate Limit, oder ein selbst gehostetes Captcha) |
| Consent-Status nur im Frontend geprüft | wenn der Server Tracking-Daten verarbeitet, prüft auch er die Einwilligung |

Bei einem vorhandenen Consent-Tool (Cookiebot, Usercentrics, Klaro, eigene Lösung) dieses
verwenden und neue Dienste dort eintragen, nicht daran vorbei einbinden.

---

## Personenbezogene Daten

| KI-Standard | Stattdessen |
|---|---|
| `console.log(req.body)`, `logger.info(user)`, ganze Requests im Log | nur IDs und das Nötige loggen. **Nie** Passwörter, Tokens, Session-IDs, Zahlungsdaten, vollständige E-Mails/IPs in Logs. Bei Bedarf maskieren (`m***@web.de`) |
| alle Felder abfragen, "weil es vielleicht nützlich ist" (Geburtsdatum, Telefon, Adresse) | nur erheben, was die Funktion braucht (Datenminimierung, Art. 5 DSGVO). Pflichtfelder begründen können |
| IP-Adressen dauerhaft in der Datenbank | nicht speichern, oder kurz (z.B. 7 Tage für Missbrauchsabwehr) und dann löschen/kürzen. Bei Minecraft: Spieler-IPs nur so lange wie für Bans/Alt-Erkennung nötig |
| kein Löschweg | jede Tabelle mit Personenbezug hat einen Weg, die Daten eines Nutzers zu löschen oder zu exportieren (Art. 15, 17). Fremdschlüssel mit `ON DELETE CASCADE` oder bewusstem Anonymisieren |
| Nutzerdaten an eine externe API (OpenAI, Discord-Webhook, Mailanbieter) geschickt, ohne es zu sagen | vorher benennen: welche Daten gehen an wen. Er muss das in die Datenschutzerklärung aufnehmen und ggf. einen AV-Vertrag abschließen |
| Testdaten mit echten E-Mails oder Spielernamen | erfundene Daten (`test@example.com`), keine Kopie der Live-Datenbank in Dev |
| Datenschutzerklärung / Impressum von dir ausformuliert und als fertig präsentiert | Platzhalter mit klarer Markierung, oder Hinweis auf einen Generator (z.B. eRecht24, Datenschutz-Generator.de). Du bist kein Anwalt; ein selbst erfundener Rechtstext wirkt nur sicher |
| Alter egal | Spieler können unter 16 sein: in Deutschland gilt für Einwilligungen in Online-Dienste die Grenze von 16 (Art. 8 DSGVO). Bei Registrierung, Newsletter, Tracking daran denken und es ihm sagen |
| Formular sendet per HTTP oder an einen fremden Formular-Dienst | nur über HTTPS, an den eigenen Server |

---

## Passwörter, Login und Sessions

| KI-Standard | Stattdessen |
|---|---|
| `sha256(password)`, `md5`, `sha1`, oder Passwort reversibel verschlüsselt | **argon2id** (Node: `argon2`, Java: Bouncy Castle / Spring `Argon2PasswordEncoder`) oder **bcrypt** mit Kostenfaktor ≥ 12. Nie selbst salzen und hashen |
| Token mit `Math.random()`, `uuid v1`, `Date.now()`, `new Random()` | `crypto.randomBytes(32)` / `crypto.randomUUID()` (Node), `SecureRandom` (Java), `secrets.token_urlsafe` (Python) |
| Auth-Token im `localStorage` | Session-Cookie mit `HttpOnly`, `Secure`, `SameSite=Lax` (oder `Strict`). Dann aber CSRF-Schutz für ändernde Anfragen |
| JWT als Session für alles, mit `jwt.decode` geprüft | Signatur mit `jwt.verify` prüfen, Algorithmus fest vorgeben (`algorithms: ['HS256']`), kurze Laufzeit. Für eine normale Website ist eine serverseitige Session meist einfacher und sicherer |
| `if (token === expected)` für Secrets | zeitkonstanter Vergleich: `crypto.timingSafeEqual` / `MessageDigest.isEqual` |
| "E-Mail nicht gefunden" vs. "Passwort falsch" | gleiche Meldung für beides ("E-Mail oder Passwort falsch"), auch beim Passwort-Reset ("Falls ein Konto existiert, ...") |
| Passwort-Reset-Token im Klartext in der DB, ohne Ablauf | Token gehasht speichern, Ablauf 15–60 Minuten, nach Benutzung ungültig |
| Session-ID bleibt nach Login gleich | nach Login neue Session-ID erzeugen (`req.session.regenerate`) |
| kein Rate Limit auf Login / Registrierung / Reset | Rate Limit pro IP und pro Konto (`express-rate-limit` o.ä.) |
| Mindestlänge 6, Pflicht-Sonderzeichen | Mindestlänge 10–12, keine Kompositionsregeln, lange Passwörter erlauben (bis 64+) |
| eigene Krypto ("ich verschlüssele das kurz mit AES") | bewährte Bibliothek mit authentifizierter Verschlüsselung (AES-GCM, libsodium), Schlüssel aus der Umgebung, nicht im Code |

---

## Datenbank

| KI-Standard | Stattdessen |
|---|---|
| SQL per String: `"... WHERE name='" + name + "'"`, Template-Strings in Queries | Prepared Statements / Parameter (`?`, `$1`). Auch bei Spaltennamen/Sortierung: nur aus einer festen Erlaubt-Liste |
| ORM-Notausgang: `$queryRawUnsafe`, `sequelize.query` mit Template-String, `knex.raw` mit Verkettung | die sichere Variante (`$queryRaw` mit Tagged Template, Platzhalter-Bindings) |
| `User.update(req.body)` / `new User(req.body)` | erlaubte Felder ausdrücklich auswählen (Schema mit zod/joi oder Feld-Liste). Sonst schickt jemand `"role": "admin"` mit (Mass Assignment) |
| App verbindet sich als `root` / `postgres` | eigener DB-Nutzer pro App mit nur den nötigen Rechten auf die nötige Datenbank |
| DB lauscht auf `0.0.0.0`, Port 3306/5432 offen | `bind-address = 127.0.0.1` bzw. nur im internen Docker-Netz; in `docker-compose` **keinen** `ports:`-Eintrag für die DB |
| Supabase: RLS aus, `service_role`-Key im Frontend | RLS auf **jeder** Tabelle an, Policies pro Tabelle; im Browser nur der `anon`-Key |
| Firebase: `allow read, write: if true;` | Regeln, die `request.auth.uid` gegen den Datensatz prüfen |
| Geldbeträge als `float`/`double` | Ganzzahl in kleinster Einheit (Cent) oder `DECIMAL` |
| Kontostand lesen, rechnen, schreiben, in getrennten Schritten | in einer Transaktion mit Sperre (`SELECT ... FOR UPDATE`) oder atomar (`UPDATE ... SET balance = balance - ? WHERE balance >= ?`). Sonst lässt sich Geld durch Doppelklick duplizieren |
| API-Keys/Tokens von Nutzern im Klartext gespeichert | verschlüsselt speichern (Schlüssel aus der Umgebung) oder, wenn nur geprüft werden muss, gehasht |
| Migration mit `DROP` / `TRUNCATE` / `--force-reset` gegen eine bestehende DB | nie ohne Nachfrage. Vorher Backup, und es ihm sagen |

---

## Secrets und Konfiguration

| KI-Standard | Stattdessen |
|---|---|
| Key "erst mal" direkt in den Code geschrieben | sofort aus `process.env` / Config-Datei außerhalb von Git lesen. Fehlt der Wert, mit klarer Meldung abbrechen statt einen Default-Key zu nehmen |
| Secret mit `VITE_`, `NEXT_PUBLIC_`, `REACT_APP_`, `PUBLIC_` Präfix | diese Präfixe landen im ausgelieferten JavaScript, also **für jeden lesbar**. Secrets nur serverseitig, das Frontend ruft den eigenen Server auf |
| `.env` angelegt, `.gitignore` nicht geprüft | `.env` in `.gitignore`, dazu eine `.env.example` **ohne** echte Werte. Prüfen, ob sie schon mal committet war: `git log --all -- .env` |
| `JWT_SECRET=secret`, `SESSION_SECRET=changeme` als Fallback | kein Fallback; zufällig erzeugen (`openssl rand -base64 48`) |
| Secret in Fehlermeldung oder Log ausgegeben | nur "Konfiguration X fehlt", nie den Wert |

---

## Web und API allgemein

| KI-Standard | Stattdessen |
|---|---|
| `cors({ origin: '*' })` oder `origin: true` mit `credentials: true` | feste Liste der eigenen Domains |
| Route ohne Auth, weil "das Frontend zeigt den Button ja nur Admins" | jede Route prüft serverseitig Login **und** Berechtigung, inkl. Besitz: darf **dieser** Nutzer **diesen** Datensatz sehen (IDOR) |
| Preis, Menge, Rabatt aus dem Request übernommen | Preise aus der Datenbank, Client schickt nur Produkt-ID und Menge (validiert) |
| Zahlungs-Webhook ohne Signaturprüfung | Signatur des Anbieters (Stripe, PayPal, Tebex) verifizieren, sonst kann jeder "bezahlt" melden |
| `innerHTML`, `dangerouslySetInnerHTML`, `v-html`, `{@html}` mit Nutzerdaten | Text normal rendern; wenn HTML nötig ist, mit DOMPurify bereinigen |
| Stacktrace / DB-Fehler im API-Response | generische Meldung nach außen, Details ins Server-Log |
| Upload: Dateiname und Typ vom Client übernommen | Größenlimit, Typ anhand des Inhalts prüfen, eigenen zufälligen Dateinamen vergeben, außerhalb des Web-Roots speichern |
| `exec("cmd " + input)` | `execFile` / `ProcessBuilder` mit Argument-Liste, Eingaben gegen Erlaubt-Liste |
| keine Security-Header | `helmet()` (Express) oder entsprechende Header im Reverse Proxy (CSP, HSTS, X-Content-Type-Options) |
| Debug-Modus / Dev-Server in Produktion | `NODE_ENV=production`, kein `debug=True`, keine offenen Admin-Panels |

---

## Fehler beheben, indem man die Sicherung abschaltet

Das ist der gefährlichste KI-Fehler, weil er sich wie eine Lösung anfühlt: eine Fehlermeldung
verschwindet, und das Problem ist nur versteckt. Wenn du kurz davor bist, eins davon zu tun:
**anhalten, die eigentliche Ursache suchen, und wenn es wirklich nicht anders geht, ihn fragen.**

| Fehlermeldung | Falsche "Lösung" | Richtige Richtung |
|---|---|---|
| CORS-Fehler | `origin: '*'` | die eigene Frontend-Domain eintragen |
| Zertifikatsfehler | `rejectUnauthorized: false`, `NODE_TLS_REJECT_UNAUTHORIZED=0`, `verify=False`, `curl -k`, TrustAll-Manager in Java | CA-Bundle richtig setzen, Zertifikat erneuern |
| Permission denied | `chmod 777`, Dienst als root laufen lassen | Besitzer/Gruppe richtig setzen, `chmod 600/640/750` |
| Supabase/Firebase verweigert Zugriff | RLS abschalten, `if true` | Policy schreiben, die genau diesen Zugriff erlaubt |
| CSRF-Token-Fehler | CSRF-Schutz abschalten | Token im Formular / Header mitschicken |
| CSP blockiert Script | `unsafe-inline`, `unsafe-eval`, `*` | Script als Datei, Nonce oder Hash |
| Git-Hook / Linter schlägt fehl | `--no-verify` | Ursache beheben |
| Rate Limit nervt beim Testen | Limit entfernen | Limit nur in der Testumgebung lockern |

---

## Grenzen

- Was hier zu Recht steht (TDDDG, DSGVO, Urteile), ist eine Orientierung für typische Fälle, keine
  Rechtsberatung. Bei Rechtstexten, Shop-AGB, Verträgen mit Dienstleistern und Fragen wie "muss
  ich das melden" sagen, dass das ein Fachmann bzw. ein Generator abdecken sollte.
- Der Skill dient dem Schutz seiner eigenen Systeme und Nutzer. Für das Finden ausnutzbarer Lücken
  in fertigem Code `security-watchdog` verwenden.
