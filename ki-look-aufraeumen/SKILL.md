---
name: ki-look-aufraeumen
description: Geht eine bestehende Website oder Web-App komplett durch und ersetzt alle Komponenten, die nach KI-generiertem Standard aussehen, durch normale, zur Seite passende Komponenten. Nutze diesen Skill, wenn VestingDart über eine ganze Seite oder ein ganzes Projekt sagt "die Webseite hat zu viele KI-Components", "die Seite sieht nach KI aus", "mach die ganze Website weniger KI", "räum den KI-Look auf", "geh alle Seiten durch und ersetz das KI-Zeug", "make the whole site look less AI-generated". Arbeitet in drei Schritten: Bestandsaufnahme aller Seiten und Bausteine, Umbau von den gemeinsamen Bausteinen nach aussen, Kontrolle mit Prüfskript und Vorher/Nachher-Screenshots. Nicht für eine einzelne neue Komponente oder Seite (dafür ui-ohne-ki-look) und nicht für Artifacts auf claude.ai.
---

# KI-Look aufräumen (ganze Website)

Dieser Skill ist die Aufräumaktion für eine Website, die **schon existiert** und insgesamt zu sehr nach
KI aussieht. Die Regeln, was als KI-Look gilt und wodurch es ersetzt wird, stehen im Skill
`ui-ohne-ki-look` (Ersatztabelle, Textregeln, Prüfskript). Hier steht, **wie man ein ganzes Projekt
damit durchgeht**, ohne etwas zu vergessen und ohne die Seite kaputt zu machen.

Zuerst `~/.claude/skills/ui-ohne-ki-look/SKILL.md` lesen, falls es in dieser Sitzung noch nicht geladen
ist. Die Ersatztabelle von dort gilt hier unverändert.

## Grundsätze

- **Aussehen ändern, nicht Verhalten.** Routen, Logik, Formular-Felder, Datenabrufe, Barrierefreiheit
  (Labels, `aria-*`, Fokus) und Inhalte bleiben gleich. Ändert sich beim Umbau eine Funktion, ist das ein
  Fehler.
- **Von innen nach aussen.** Erst Tokens und gemeinsame Bausteine (`Button`, `Card`, `Badge`, `Icon`,
  Layout), dann die Seiten. Ein umgebauter `Card`-Baustein räumt zwanzig Stellen auf einmal auf; wer
  Seite für Seite flickt, hat danach drei Sorten Karten.
- **Alles, nicht nur die Startseite.** Auch Unterseiten, Leerzustände, Fehlerseiten (404), Modals,
  Toasts, Footer, Ladezustände und die Handyansicht.
- **Auf einem eigenen Branch.** Vorher mit `git-branch-pr-workflow` einen Branch anlegen
  (z. B. `chore/ki-look-aufraeumen`), damit sich alles mit einem Klick zurücknehmen lässt.

## Ablauf

### 1. Bestandsaufnahme

**a) Alle Seiten finden.** Router-Konfiguration, `pages/`- oder `app/`-Ordner (Next, Astro, SvelteKit),
einzelne `.html`-Dateien. Ergebnis ist eine Liste aller Ansichten, inklusive Zustände wie «leer»,
«Fehler», «eingeloggt».

**b) Gemeinsame Bausteine und Tokens finden.** `src/components/`, `components/ui/` (shadcn), Layouts,
`tailwind.config.*`, CSS-Variablen in `:root`, `globals.css`. Notieren, welche Bausteine wie oft
verwendet werden (`grep -rl "<Card" src | wc -l`).

**c) Prüfskript über das ganze Projekt laufen lassen:**

```bash
bash ~/.claude/skills/ui-ohne-ki-look/scripts/ki-look-check.sh <projektordner>/src
```

Bei Projekten ohne `src` den Ordner mit dem UI-Code angeben. Die Ausgabe nach Datei gruppiert ansehen:
Treffer in einem Baustein zählen mehr als Treffer in einer einzelnen Seite.

**d) Vorher-Screenshots.** Jede Ansicht aus a) in Desktop- (1440 px) und Handybreite (390 px)
fotografieren, mit dem Skill `ui-vorschau-ohne-login`, wenn ein Login oder Backend nötig ist. Die
Bilder in den Scratchpad legen, nicht ins Projekt. Beim Ansehen das notieren, was kein grep findet:
zu viele Kästen, alles gleich laut, mittig zentrierter Text, Feature-Karten-Raster, Hero mit Verlauf.

**e) Plan zeigen.** Eine kurze Liste, sortiert nach Wirkung:

```
KI-Look-Bestand: 9 Seiten, 14 Bausteine, 212 Hinweise vom Prüfskript.

1. Tokens: keine eigenen Farben, überall indigo/slate → Farbtokens anlegen (Fläche, Text, 1 Akzent)
2. Card (in 23 Dateien): rounded-2xl + shadow-xl → rounded-md + Rand; Listen-Karten → Zeilen mit divide-y
3. Button (31×): Pille mit Verlauf → rechteckig, Akzent nur für Hauptaktion
4. Startseite: Hero mit Glow, 3 Feature-Karten mit Icon-Kreis → Text links, Liste
5. Texte: 17 Ausrufezeichen, «Unlock your potential», 6 Emojis
...
Bleibt so: Statuspunkte mit rounded-full, Avatare.
```

Bei kleinen Projekten (ein paar Seiten, klare Treffer) direkt weitermachen und den Plan nur
mitschicken. Bei grösseren oder wenn eine Entscheidung den Charakter der Seite ändert (neue Farbpalette,
Hero komplett anders, Karten-Layout weg), zuerst kurz bestätigen lassen. Die Frage dann konkret
stellen, z. B. «Neue Akzentfarbe: Dunkelgrün statt Violett, oder eine Farbe aus deinem Logo?».

### 2. Umbau

In dieser Reihenfolge, jeweils mit eigenem Commit, damit sich einzelne Schritte zurücknehmen lassen:

1. **Tokens.** Fehlen sie, anlegen (Flächen in 2–3 Stufen, Text in 3–4 Stufen, **eine** Akzentfarbe,
   Zustandsfarben). Gibt es welche, die Standard-Grau/Blau-Klassen durch die Tokens ersetzen.
2. **Gemeinsame Bausteine** nach der Ersatztabelle umbauen. Die Schnittstelle (Props, Varianten) bleibt
   gleich, damit die Seiten nicht brechen. Eine Variante, die es nur für den KI-Look gab
   (`variant="glow"`), auf die normale Variante umleiten statt überall zu löschen.
3. **Layout und Seiten.** Hero, Feature-Raster, Kennzahl-Kacheln, Chat-Blasen, Donut-Charts usw. nach
   der Tabelle ersetzen. Struktur vereinfachen: verschachtelte Karten in einer Karte auflösen, Listen
   als Zeilen oder Tabelle.
4. **Icons.** Emojis durch SVG-Icons aus einem Satz ersetzen. Ist schon eine Bibliothek installiert
   (lucide, heroicons), diese nehmen; sonst lucide. Keine zweite Icon-Bibliothek dazuholen.
5. **Texte.** Ausrufezeichen, Begrüssungen, Marketing-Floskeln und Grossbuchstaben-Überschriften nach
   den Textregeln ändern. Die Aussage bleibt gleich, nur der Ton wird sachlich. Rechtstexte (Impressum,
   Datenschutz) und Namen nicht anfassen.

Dinge, die nicht auf der Liste stehen, aber offensichtlich Vorlage sind (z. B. ein «Trusted by»-Streifen
mit Platzhalter-Logos, erfundene Testimonials, Lorem ipsum), nicht still löschen, sondern im Bericht
nennen. Das ist eine Inhaltsentscheidung.

Nach jedem Schritt bauen (`npm run build` oder was das Projekt nutzt) und, falls vorhanden, Lint und
Tests laufen lassen. Bricht etwas, sofort beheben, bevor der nächste Schritt kommt.

### 3. Kontrolle

1. Prüfskript erneut laufen lassen. Jeder verbleibende Treffer ist entweder gewollt (mit Grund im
   Bericht) oder wird noch behoben.
2. **Nachher-Screenshots** derselben Ansichten in denselben Breiten. Vorher und nachher nebeneinander
   ansehen, Seite für Seite, mit den Fragen aus `ui-ohne-ki-look` (Wie viele Kästen? Wo ist der Akzent?
   Emoji, Ausrufezeichen, Grossbuchstaben?). Was auffällt, sofort ändern und neu fotografieren.
3. Kurz durchklicken, ob Links, Buttons, Formulare und Navigation noch dasselbe tun. Ohne Browser
   mindestens prüfen, dass `onClick`, `href`, `type="submit"` und Formular-Namen unverändert sind
   (`git diff` danach durchsuchen).

## Melden

```
KI-Look aufgeräumt auf Branch chore/ki-look-aufraeumen (6 Commits).
Prüfskript: 212 → 9 Hinweise, alle gewollt (Statuspunkte, Avatare).
Angesehen: 9 Seiten × Desktop/Handy, vorher/nachher.
Geändert: Farbtokens neu (Akzent Dunkelgrün), Card und Button umgebaut, Startseiten-Hero und
Feature-Raster ersetzt, 6 Emojis → lucide, 17 Texte sachlicher.
Offen: «Trusted by»-Streifen mit Platzhalter-Logos auf der Startseite – behalten oder raus?
Screenshots: /tmp/claude-…/scratchpad/ki-look/vorher, …/nachher
```

Konnte eine Ansicht nicht angesehen werden (Login fehlte, Backend lief nicht), das so sagen und nicht
«sieht gut aus» behaupten. Commit, Push und PR nur, wenn der Nutzer es sagt (dann
`git-branch-pr-workflow`).

## Wenn der Nutzer etwas behalten will

Will er ein bestimmtes Element trotz KI-Look behalten (z. B. den Verlauf im Logo), bleibt es, und es
wird im Bericht als gewollt geführt. Gilt das für das ganze Projekt, in `CLAUDE.md` des Projekts als
Design-Regel festhalten, damit der nächste Durchgang es nicht wieder umbaut, aber nur nach Rückfrage.
