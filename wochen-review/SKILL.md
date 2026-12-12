---
name: wochen-review
description: >
  Rückblick auf eine Trainingswoche: Plan gegen tatsächliche Aktivitäten aus Strava (und Garmin über
  athletedata, wenn aktiv), was erledigt, verschoben, ausgefallen oder zusätzlich war, ob die
  lockeren Einheiten wirklich locker waren, Umfang pro Disziplin gegen die Vorwochen, Erholung, und
  daraus zwei bis drei konkrete Konsequenzen für die nächste Woche. Nutze diesen Skill, wenn
  VestingDart fragt "wie war meine Woche", "Wochenrückblick", "Wochen-Review", "hab ich genug
  trainiert", "was hab ich diese Woche gemacht", "Soll-Ist", "warum bin ich so müde", oder am
  Wochenende bzw. Montag über das Training redet. Ebenfalls als erster Schritt, bevor ein neuer Plan
  für die nächste Woche oder den nächsten Block geschrieben wird. Nicht für das Schreiben des Plans
  selbst (triathlon-coach und trainingsplan-format) und nicht für die Auswertung eines Rennens
  (wettkampf-vorbereitung).
---

# Wochen-Review

Kurzer, ehrlicher Blick zurück auf eine Trainingswoche, damit der nächste Plan auf dem aufbaut,
was wirklich passiert ist. Der Wert liegt in den **zwei, drei Konsequenzen** am Ende, nicht in einer
langen Tabelle.

Ton: sachlich, ohne Lob-Floskeln und ohne schlechtes Gewissen. Eine ausgefallene Einheit ist eine
Information, kein Versagen. Eine zu harte lockere Einheit ist ein Hinweis, kein Tadel.

Das Skill-Repo ist öffentlich: keine persönlichen Werte in diese Datei schreiben.

---

## Ablauf

### 1. Zeitraum festlegen

Standard: die letzte abgeschlossene Woche Montag bis Sonntag (Schweizer Zeit). Ist heute Sonntag
oder Montag, ist das die gerade endende Woche. Wenn er etwas anderes meint («die letzten zwei
Wochen», «seit dem Rennen»), das nehmen. Den Zeitraum in der Antwort nennen.

### 2. Soll holen (was geplant war)

Erste verfügbare Quelle:

1. **Export der Fitness-App**, wenn eingefügt: Abschnitte «Plan-Erfüllung» und «bestehender Plan».
   Die App hat dort schon zugeordnet, das übernehmen statt neu rechnen.
2. **`plan.md`** im Repo `fitness-tracker` oder im Gespräch.
3. **athletedata** `get_planned_workouts` mit `start_date`/`end_date` (nur bei aktivem Abo).
4. Nichts davon: Review **ohne Soll** machen (nur Ist und Vergleich mit den Vorwochen) und das
   sagen. Nicht nach einem Plan fragen, der vielleicht gar nicht existiert.

### 3. Ist holen (was gemacht wurde)

- Strava `list_activities` mit `range_start`/`range_end` der Woche, `use_preferred_units: true`,
  `include_tags: true`.
- Für die Vergleichswerte dasselbe für die **drei Wochen davor** (eine Abfrage über vier Wochen
  reicht meist, `first: 100`).
- `get_activity_performance` nur für die Einheiten, bei denen die Intensität eine Rolle spielt:
  alle als locker geplanten Läufe und Radeinheiten, die Schlüsseleinheiten. Nicht für jede
  Aktivität, das kostet Zeit und bringt nichts.
- athletedata (wenn aktiv): `get_sleep` bzw. `get_sleep_trend`, `get_readiness_today`,
  `get_pmc_status`. Inaktiv: einmal erwähnen, dann ohne.

### 4. Zuordnen

Aktivitäten den Disziplinen zuordnen:

| Strava `sport_type` | Disziplin | zählt als Training |
|---|---|---|
| Run, TrailRun, VirtualRun | Laufen | ja |
| Ride, VirtualRide, GravelRide, MountainBikeRide | Rad | ja |
| Swim | Schwimmen | ja |
| WeightTraining, Workout, Crossfit | Kraft | ja |
| EBikeRide oder `is_commute` | Pendeln | nein, nur am Rand erwähnen |
| AlpineSki, NordicSki, IceSkate, Hike, Walk, Snowshoe u.ä. | Zusatz | nein, aber als Belastung, wenn lang oder anstrengend (`relative_effort` deutlich über einem lockeren Lauf) |

Den Turnverein gibt es meist nicht in Strava: als erledigt annehmen, wenn nichts dagegen spricht,
und das so sagen.

Geplante Einheiten mit Aktivitäten abgleichen: gleiche Disziplin, gleicher Tag oder ±1 Tag. Status:

- **erledigt**: Dauer innerhalb von etwa ±20 % der geplanten
- **gekürzt / verlängert**: ausserhalb davon
- **verschoben**: an einem anderen Tag als geplant
- **ausgefallen**: keine passende Aktivität
- **zusätzlich**: Training ohne geplante Einheit

### 5. Intensität prüfen

Das ist der Teil, den man in der App nicht sieht, und der wichtigste.

- **Lockere Einheiten:** Puls pro Runde (Kilometer) aus `get_activity_performance` gegen die
  Zone-2-Obergrenze aus `get_athlete_zones`. Melden, wenn der Durchschnitt nahe an der Grenze liegt
  oder einzelne Runden darüber gehen, mit konkreten Zahlen («km 3–5 lagen über der Grenze»). Gegen
  welchen Teil der Grenze: der **Hauptteil**, nicht ein kurzer Anstieg am Ende.
- **Schlüsseleinheiten:** Wurden die Intervalle in der vorgesehenen Zone gelaufen? Zu schnell ist
  genauso ein Befund wie zu langsam.
- **Schwimmen:** Puls am Handgelenk im Wasser nicht bewerten (meist zu tief). Stattdessen die Pace
  der Schwimm-Runden ohne Pausen und den Anteil Pausenzeit (`elapsed_time` gegen `moving_time`).
- **Verteilung:** grob, wie viel Zeit locker und wie viel hart war. Wenn fast alles «mittel» war,
  ist das der wichtigste Befund der Woche.

### 6. Umfang und Trend

Pro Disziplin: Stunden und Einheiten dieser Woche gegen den Schnitt der drei Wochen davor.
Auffällig ist:

- Gesamtumfang mehr als ~15 % über dem Schnitt (Belastungssprung) oder deutlich darunter
- eine Disziplin fällt über Wochen weg (häufig: Rad im Winter, Schwimmen)
- längste Einheit einer Disziplin plötzlich viel länger als bisher

### 7. Erholung (nur wenn Daten da sind)

Schlafdauer im Schnitt, HRV und Ruhepuls gegen den eigenen Schnitt. Nur erwähnen, wenn etwas
auffällt, und nie aus einem einzelnen Tag einen Trend machen.

---

## Ausgabe

Kurz. Ungefähr so:

```
Woche 1.–7. Dezember: 6 von 7 Einheiten, 5:40 h (Schnitt der Vorwochen 5:10 h)

| Disziplin | Soll | Ist | Vorwochen-Schnitt |
|---|---|---|---|
| Laufen | 3 · 2:30 h | 3 · 2:25 h | 2:10 h |
| Schwimmen | 2 · 1:30 h | 1 · 0:30 h | 0:50 h |
| Rad | 1 · 1:00 h | – | 0:20 h |
| Kraft | 2 · 1:00 h | 2 · 1:05 h | 0:50 h |
Zusätzlich: Skitag (Sa, 2 h Bewegung) · Pendeln nicht gezählt

Was auffällt
- Der lockere Lauf am Mo lag ab km 2 am oberen Rand von Zone 2, km 4 darüber.
- Rad ist seit drei Wochen fast nicht vorgekommen.
- Schwimmen: 1 von 2, Pace der Bahnen stabil, viel Pausenzeit.

Für nächste Woche
1. Lockere Läufe mit Puls-Obergrenze statt Pace, notfalls mit Gehpausen.
2. Eine feste Rolleneinheit am Wochenende, 45 min.
3. Schwimmen auf zwei kürzere Einheiten verteilen.
```

Regeln für die Ausgabe:

- Höchstens **drei** Punkte unter «Was auffällt» und **drei** Konsequenzen. Was nicht zu einer
  Konsequenz führt, weglassen.
- Konsequenzen sind konkret und umsetzbar («Rolle am Samstag 45 min»), nicht allgemein («mehr
  Radfahren»).
- Zahlen aus Strava als Zahlen nennen, eigene Berechnungen als solche kennzeichnen («geschätzt»,
  «nach meiner Rechnung»).
- Lief alles nach Plan: eine Zeile sagen und nicht künstlich Befunde suchen.

---

## Danach

- Will er gleich den nächsten Plan: mit `triathlon-coach` weitermachen. Die Konsequenzen aus dem
  Review sind dort die Ausgangslage, nicht nochmal neu herleiten.
- Ist athletedata aktiv und er stimmt einer Änderung zu (z.B. «ab jetzt lockere Läufe nach Puls»):
  mit `coaching_note_create` festhalten, damit es beim nächsten Mal bekannt ist.
- Auf Wunsch als Notiz im Obsidian-Vault unter `Fitness Tracker/` ablegen, nach den Regeln von
  `obsidian-vault-organizer`. Nicht ungefragt.

---

## Typische KI-Fehler beim Review

| KI-Standard | Stattdessen |
|---|---|
| E-Bike-Pendeln als Radtraining gezählt | Pendeln getrennt, nicht als Training |
| nur Durchschnittspuls angesehen | Puls pro Runde, Drift im Verlauf |
| Schwimm-Puls vom Handgelenk bewertet | Pace und Pausenanteil |
| Skitag oder lange Wanderung ignoriert | als Zusatzbelastung erwähnt |
| «Super Woche, weiter so!» | Zahlen, Befund, Konsequenz |
| zehn Befunde | höchstens drei, die zu einer Änderung führen |
| Soll erfunden, weil kein Plan da war | Review ohne Soll und das sagen |
| aus einer schlechten Nacht einen Erholungsmangel gemacht | Trend über mehrere Tage, sonst nichts sagen |
| verpasste Einheiten «nachholen» empfohlen | nächste Woche normal planen |
