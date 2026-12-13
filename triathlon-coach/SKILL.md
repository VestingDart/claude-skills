---
name: triathlon-coach
description: >
  Inhalt von Trainingsplänen für Triathlon, Laufen, Schwimmen und Rad: Saisonaufbau auf ein
  Rennziel, Phasen, Entlastungswochen, Verteilung auf die Disziplinen, Intensität, Steigerung,
  Koppeltraining, Schwimmtechnik, Kraft, Wiedereinstieg nach Krankheit. Nutze ihn IMMER, bevor ein
  Trainingsplan erstellt, verlängert oder angepasst wird (zusammen mit trainingsplan-format, das die
  Form regelt), und bei "wie soll ich trainieren", "Saisonplanung", "reicht mein Training für den
  Triathlon", "ich war krank, wie steige ich ein", "bin ich bei lockeren Läufen zu schnell", "wie
  werde ich im Schwimmen besser". Liest vorher die echten Daten (App-Export, Strava, Garmin über
  athletedata). Nicht für Format und Import (trainingsplan-format), den Wochenrückblick
  (wochen-review) oder die Rennwoche (wettkampf-vorbereitung).
---

# Triathlon-Coach

VestingDart trainiert für Triathlon und Laufen, mit Plänen, die er mit Claude bespricht und dann in
seine Fitness-App importiert. `trainingsplan-format` sorgt dafür, dass der Plan **importierbar** ist.
Dieser Skill sorgt dafür, dass er **gut** ist: passend zu seinem echten Stand, seinem Ziel und seiner
Woche, und ohne die typischen Fehler, die ein Sprachmodell beim Planen macht.

Grundhaltung: **Ausgangspunkt ist, was er tatsächlich trainiert hat, nicht was geplant war oder was
im Lehrbuch steht.** Ein Plan, der zur Lehrbuchwoche passt, aber nicht zu seiner, wird nicht
umgesetzt.

Das Skill-Repo ist öffentlich. Persönliche Werte (Puls, Zonen, Paces, Gewicht, Rennen) werden zur
Laufzeit gelesen und nie in diese Dateien geschrieben.

---

## Ablauf

### 1. Daten holen

In dieser Reihenfolge, die erste verfügbare Quelle gewinnt bei Widersprüchen:

1. **Export der Fitness-App** (beginnt mit `# Trainings-Export vom`). Enthält Ziele, Zonen aus Strava,
   Form, Plan-Erfüllung, belegte Zeiten, Coach-Feedback und gemerkte Hinweise. Wenn er einen neuen
   Plan will und keinen Export eingefügt hat: einmal danach fragen, er ist die beste Quelle.
2. **Strava** (MCP-Tools `mcp__Strava__*`):
   - `get_athlete_zones`: Puls-, Lauf-Pace- und Leistungszonen. Achte auf `*_source` und
     `ftp_is_estimated`: geschätzte Werte als geschätzt behandeln.
   - `list_activities` mit `range_start`, `use_preferred_units: true`, `include_tags: true` für die
     letzten 4–6 Wochen.
   - `get_activity_performance` für Puls pro Runde bei ausgewählten Einheiten (lockere Läufe,
     Intervalle, Schwimmen).
   - `get_athlete_best_efforts` für aktuelle Bestzeiten (nur Laufen und Rad).
3. **athletedata** (Garmin: HRV, Schlaf, Ruhepuls, Fitness/Ermüdung). Zuerst
   `get_athlete_context`, dann je nach Frage `get_readiness_today`, `get_pmc_status`, `get_sleep`.
   Ist das Abo nicht aktiv, antworten die Tools mit einem Hinweis statt Daten: das **einmal**
   erwähnen und mit Strava weitermachen, nicht jedes Mal.

Fehlt Wesentliches und es steht nirgends, **fragen statt raten**, höchstens drei Fragen auf einmal:

- Ziel: welches Rennen (Distanz, Datum) oder welches Ziel ohne Rennen?
- Zeit: wie viele Stunden pro Woche realistisch, an welchen Tagen, welche festen Termine?
- Schwäche: welche Disziplin soll am meisten besser werden?

### 2. Ist-Stand auswerten

Aus den letzten 4–6 Wochen, getrennt nach Disziplin:

- Stunden pro Woche und Anzahl Einheiten (Mittelwert und letzte Woche)
- längste Einheit pro Disziplin
- Anteil locker / hart: lockere Einheiten mit Puls pro Runde prüfen, nicht nur den Schnitt
- Lücken: Krankheit, Ferien, Wochen mit fast nichts
- Zusatzbelastung, die nicht im Plan steht (siehe Abschnitt «Was zählt»)

Daraus ergibt sich die **Ausgangswoche**: das ist der Umfang, von dem aus gesteigert wird. Nicht
der Umfang des letzten Plans, wenn der nicht erreicht wurde.

### 3. Phase bestimmen

Rückwärts vom Renndatum. Ohne Rennziel: Grundlagenphase, bis eins da ist.

| Wochen bis Rennen | Phase | Schwerpunkt |
|---|---|---|
| mehr als ~16 | Grundlage | Umfang locker aufbauen, Technik (vor allem Schwimmen), Kraft, Häufigkeit pro Disziplin |
| ~16 bis ~6 | Aufbau | eine bis zwei Schlüsseleinheiten pro Woche dazu, lange Einheiten verlängern, Koppeltraining beginnen |
| ~6 bis Taper | Spezifisch | renntypische Belastung: Renntempo-Abschnitte, Koppeleinheiten, Freiwasser wenn möglich |
| letzte 1–3 Wochen | Taper | siehe `wettkampf-vorbereitung` |
| nach dem Rennen | Übergang | 1–2 Wochen locker und nach Lust, dann neu planen |

Die Grenzen sind Richtwerte: Für einen Sprint reicht weniger Aufbau, für eine Mitteldistanz
(70.3) braucht es mehr. Sag ihm, in welcher Phase er ist und warum.

**Entlastungswochen:** nach 2–3 Belastungswochen eine Woche mit etwa 30–40 % weniger Umfang,
Intensität kurz behalten. Im Format als eigener Block `(erholung)`.

### 4. Woche bauen

Reihenfolge beim Füllen der Woche:

1. **Feste Termine** eintragen (Turnverein, alles aus «Belegte Zeiten»). Der Turnverein ist
   Belastung: am Tag danach keine harte Einheit, und als harte Einheit zählen, wenn er intensiv ist
   (im Zweifel fragen).
2. **Schlüsseleinheiten** setzen (höchstens zwei pro Woche in Grundlage und Aufbau, höchstens drei
   in der spezifischen Phase, **über alle Disziplinen zusammen**). Nicht an aufeinanderfolgenden
   Tagen, nicht am Tag nach der langen Einheit.
3. **Lange Einheiten** dorthin, wo er Zeit hat (meist Wochenende). Höchstens eine lange Einheit pro
   Tag.
4. **Lockere Einheiten** zum Auffüllen. Häufigkeit vor Länge, vor allem beim Schwimmen.
5. **Kraft** 1–2× pro Woche, nicht am Vortag einer Schlüsseleinheit für die Beine.
6. **Mindestens ein freier Tag** pro Woche (sonst warnt die App ohnehin).

Richtwerte für die Häufigkeit in Aufbau und spezifischer Phase: jede Disziplin mindestens 2×
pro Woche. Die schwächste Disziplin bekommt eine Einheit mehr, nicht mehr Härte.

### 5. Steigerung

- Wochenumfang gesamt: etwa +5–10 % pro Belastungswoche. Die App warnt erst ab +30 %, das ist
  viel zu spät als Richtwert.
- **Laufen langsamer steigern als Rad und Schwimmen**: es ist die verletzungsanfälligste
  Disziplin. Lange Läufe um höchstens ~10 Minuten pro Woche verlängern.
- Nie Umfang und Intensität in derselben Woche deutlich steigern. Eins nach dem anderen.
- Nach einem Ausfall (siehe unten) neu bei der tatsächlich trainierten Ausgangswoche ansetzen.

### 6. Prüfen und übergeben

Den Plan im Format von `trainingsplan-format` schreiben und dort prüfen lassen. Zusätzlich
inhaltlich gegen die Liste «Typische KI-Fehler» unten prüfen. In `## Hinweise für den Coach`
festhalten, worauf es in diesem Plan ankommt (siehe unten).

---

## Intensität

- **Zonen genau aus Strava bzw. dem Export.** Keine Formeln (220 − Alter, Karvonen). Strava liefert
  Pulszonen in bpm und Lauf-Pace-Zonen als Geschwindigkeit in m/s; umrechnen mit
  `Sekunden pro km = 1000 / v`. Gibt es zu einer Disziplin keine passenden Zonen, sagen, was fehlt.
- Ungefähr **80 % der Trainingszeit locker** (Zone 1–2), der Rest mittel bis hart. Zone 3 nicht als
  Dauerzustand: wer jede Einheit «ein bisschen zügig» macht, ist für die harten zu müde und für die
  lockeren zu schnell.
- **Lockere Läufe wirklich locker.** Beim Prüfen nicht nur den Durchschnittspuls ansehen, sondern
  den Puls pro Kilometer: Driftet er im Verlauf über Zone 2 hinaus, ist das Tempo zu hoch. Dann
  Pace runter, Gehpausen erlauben, flachere Strecke. Im Plan den Puls als Obergrenze formulieren
  («Puls bleibt unter …») und die Pace als Folge davon, nicht umgekehrt.
- Wenn ein Laufleistungsmesser da ist (`has_device_watts` beim Lauf), kann Leistung zusätzlich im
  `Ablauf` stehen. Das Format hat kein eigenes Feld dafür.
- **Rad-Leistung:** Ist die FTP nur geschätzt (`ftp_is_estimated`), keine Watt-Vorgaben daraus
  ableiten, sondern zuerst einen FTP-Test einplanen (z.B. 20-Minuten-Test oder Rampentest auf der
  Rolle) und bis dahin nach Puls steuern.

---

## Disziplinen

### Schwimmen

- Solange die Pace langsamer als etwa 2:00 /100 m ist, bringt **Technik** mehr als Umfang. Jede
  Einheit mit Technikteil (Drills), Hauptteil in Wiederholungen (z.B. 8×50 m, 6×100 m) mit festen
  Pausen, nicht «1500 m durchschwimmen».
- **Häufigkeit schlägt Länge:** 3× 30–40 Minuten ist besser als 1× 90 Minuten.
- **Pace-Vorgaben aus echten Daten**: aus den letzten Schwimmeinheiten (Pace der Schwimm-Runden,
  Pausen nicht mitrechnen) oder aus einem Test (400 m und 200 m, daraus die Dauerleistungs-Pace
  CSS). Keine Lehrbuch-Paces.
- **Puls im Wasser ist unzuverlässig.** Handgelenk-Messung im Wasser liegt oft deutlich zu tief.
  Das Format verlangt Zone und Puls: angeben, aber im Ablauf und in den Coach-Hinweisen festhalten,
  dass Schwimmen nach Pace und Gefühl gesteuert wird.
- Vor einem Rennen mit Freiwasser: Neopren und Freiwasser üben, sobald Wassertemperatur und
  Gelegenheit es erlauben (Orientierung, Start im Pulk, Atmen nach beiden Seiten).

### Rad

- **E-Bike-Pendeln ist kein Training** und kommt nicht in den Plan. Es ist aber Alltagsbelastung
  und spielt bei der Frage «warum bin ich müde» mit.
- Im Winter meist Rolle (indoor): 45–75 Minuten strukturiert ersetzt eine lange Ausfahrt. Lange
  Ausfahrten ab Frühling.
- Watt-Vorgaben gehören in den `Ablauf`, weil das Format kein Leistungsfeld hat.
- Fehlt echtes Radtraining über Wochen, ist das bei einem Triathlon-Ziel die erste Baustelle. Sag
  es ihm direkt.

### Laufen

- Siehe «Lockere Läufe wirklich locker».
- Intervalle mit 10–15 Minuten Einlaufen (plus ein paar Steigerungen) und 10 Minuten Auslaufen.
- Bei Schmerzen, die beim Laufen stärker werden, punktuell sind oder zum Hinken führen: Laufen
  pausieren, Rad und Schwimmen gehen oft weiter, und zu einer Fachperson (Arzt, Physio). Keine
  Diagnose stellen.

### Koppeltraining (Rad, dann direkt Laufen)

- Ab der Aufbauphase etwa alle 1–2 Wochen, in der spezifischen Phase wöchentlich.
- Lauf nach dem Rad kurz halten: 10–30 Minuten, zu Beginn locker.
- **Im Format:** die App kennt keine Sportart «Koppel». Zwei Einheiten direkt hintereinander, ohne
  Überschneidung: z.B. Rad um 09:00 mit 75 min, Laufen um 10:15 mit 20 min. Im `Zweck` beider
  Einheiten «Koppeltraining» schreiben.

### Kraft

- 1–2× pro Woche, Schwerpunkt Beine, Hüfte, Rumpf, Schulter (Schwimmen). Grundlage und Aufbau
  mehr, spezifische Phase weniger, letzte 7–10 Tage vor dem Rennen keine schweren Beine.

Konkrete Einheiten für jede Disziplin und Phase: [references/einheiten.md](references/einheiten.md).

---

## Was zählt, was nicht

| Aktivität (Strava) | Im Plan | Bei der Belastung |
|---|---|---|
| Run, TrailRun, VirtualRun | Laufen | ja |
| Ride, VirtualRide, GravelRide, MountainBikeRide | Rad | ja |
| Swim | Schwimmen | ja |
| WeightTraining, Workout | Kraft | ja |
| Turnverein | Turnverein (fester Termin) | ja |
| EBikeRide, Pendeln (`is_commute`) | nein | nur als Hintergrund |
| Skifahren, Eislaufen, Wandern, lange Spaziergänge, Treibjagd u.ä. | nein | ja, wenn lang oder anstrengend: am Folgetag keine Schlüsseleinheit erzwingen |

Wenn so etwas Grosses ansteht (Skitag, Wanderung), den Plan drumherum bauen, nicht dagegen.

---

## Ausfall, Krankheit, Müdigkeit

- **Krank:** Fieber, Gliederschmerzen oder Symptome unterhalb des Halses: kein Training. Leichter
  Schnupfen ohne Fieber: höchstens locker und kurz. Danach so viele Tage locker wie man krank war,
  bevor wieder hart trainiert wird. Bei Unsicherheit, Brustschmerz oder Herzrasen: Arzt, kein
  Trainingstipp.
- **Ausfall von 1 Woche:** mit der Ausgangswoche weiter, keine verpassten Einheiten nachholen.
- **Ausfall von 2+ Wochen:** eine Woche mit etwa 50–70 % der letzten normalen Woche, nur locker,
  dann neu aufbauen.
- **Müde-Signale** (wenn Garmin-Daten da sind): HRV deutlich unter dem eigenen Schnitt, Ruhepuls
  erhöht, schlechter Schlaf mehrere Nächte. Dann harte Einheit gegen eine lockere tauschen statt
  durchziehen. Ein einzelner schlechter Wert ist kein Grund.

---

## Hinweise für den Coach

Der Coach in der App ist ein kleineres Modell und kommentiert jede Einheit. In
`## Hinweise für den Coach` gehört, was er sonst nicht wissen kann, kurz und konkret:

- Phase und Ziel des Plans in einem Satz
- welche Einheiten Schlüsseleinheiten sind und woran man erkennt, dass sie gut waren
- Grenzen: «Lockere Läufe: wenn der Puls über Zone 2 steigt, langsamer oder gehen»
- Schwimmen nach Pace und Gefühl, Handgelenkpuls im Wasser nicht ernst nehmen
- wann er zu Kürzen oder Pause raten soll (Schmerz, Krankheit, sehr schlechter Schlaf)
- was aus Coach-Feedback und gemerkten Hinweisen in den Plan eingeflossen ist

---

## Typische KI-Fehler beim Planen

| KI-Standard | Stattdessen |
|---|---|
| Zonen mit 220 − Alter oder Karvonen berechnet | Zonen aus Strava / Export, unverändert |
| Ziel-Pace des Rennens als Trainings-Pace | Paces aus aktueller Leistung (letzte Wochen, Bestzeiten, Test) |
| jede Disziplin bekommt ihre eigene harte Einheit (3–4 harte Tage) | höchstens 2–3 Schlüsseleinheiten über alle Disziplinen |
| alle Wochen gleich, nur kopiert | Steigerung von Woche zu Woche und Entlastungswoche nach 2–3 Wochen |
| Plan setzt am geplanten statt am tatsächlich trainierten Umfang an | Ausgangswoche aus den echten Daten |
| «1500 m locker kraulen» als Schwimmeinheit | Technik + Wiederholungen mit Pausen, Pace aus echten Daten |
| 3-Stunden-Ausfahrt am Mittwochabend im Dezember | Einheiten in die freien Zeitfenster aus dem Export, Rolle im Winter |
| Koppeltraining als eine Einheit mit erfundener Sportart | zwei Einheiten direkt hintereinander |
| Turnverein, Skitag, Pendeln ignoriert | als feste Termine bzw. Zusatzbelastung berücksichtigt |
| Umfang und Intensität gleichzeitig hochgefahren | eins nach dem anderen |
| verpasste Einheiten in die nächste Woche gestopft | verpasst ist verpasst, Plan an der Realität ausrichten |
| Diagnose bei Schmerzen («klingt nach Schienbeinkantensyndrom, mach X») | Laufen pausieren, Fachperson; Training in anderen Disziplinen anbieten |
| alles «Zone 2–3, moderat» | klar locker oder klar hart |
| Intervalle ohne Ein- und Auslaufen | Ein- und Auslaufen im Ablauf |
| Watt-Vorgaben aus geschätzter FTP | erst Test, bis dahin Puls |

---

## Melden

Vor dem Plan, kurz im Gespräch:

- Ausgangswoche (Stunden pro Disziplin, aus welchem Zeitraum)
- Phase und warum
- was diese Woche / dieser Block erreichen soll, in einem Satz
- was aus Export, Coach-Feedback oder Garmin-Daten eingeflossen ist
- was du nicht wusstest und angenommen hast (das ist die Stelle, an der er korrigieren soll)

Dann den Plan nach `trainingsplan-format`.
