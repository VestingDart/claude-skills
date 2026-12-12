---
name: wettkampf-vorbereitung
description: >
  Vorbereitung auf einen Wettkampf (Triathlon, Duathlon, Lauf, Schwimmen): Taper, Rennwoche,
  Pacing pro Disziplin aus echten Leistungsdaten, Verpflegungsplan (Kohlenhydrate pro Stunde,
  Trinken, Frühstück, Carboloading nur wo sinnvoll), Material- und Wechselzonen-Checkliste,
  Zeitplan für den Renntag, Plan B für Hitze, Kälte, Panne, Krämpfe, und die Erholung danach.
  Nutze diesen Skill, wenn ein Rennen in den nächsten etwa drei Wochen ansteht oder VestingDart
  fragt "Rennwoche", "Taper", "was esse ich vor dem Rennen", "wie schnell soll ich angehen",
  "Pacing für den Triathlon / Halbmarathon", "Checkliste für den Wettkampf", "was brauche ich in
  der Wechselzone", oder nach einem Rennen "wie erhole ich mich", "Rennen auswerten". Nicht für
  die Trainingsplanung Monate vor dem Rennen (triathlon-coach) und nicht für medizinische Fragen.
---

# Wettkampf-Vorbereitung

Ein Rennen geht selten wegen fehlender Fitness schief, sondern wegen Dingen, die man vorher hätte
festlegen können: zu schnell angegangen, zu wenig gegessen, etwas vergessen, Taper verbockt. Dieser
Skill legt das fest, bevor es zählt, und zwar aus **seinen** Daten und **der Ausschreibung**, nicht
aus allgemeinen Ratschlägen.

Das Skill-Repo ist öffentlich: keine persönlichen Werte in diese Datei schreiben.

---

## 1. Renndaten klären

Vor allem anderen. Was nicht aus der Ausschreibung oder von ihm kommt, wird **nicht erfunden**:

- Distanz pro Disziplin, Datum, Startzeit, Startwelle
- Ort, Höhenmeter Rad und Lauf, Wendepunkte / Runden
- Wasser: See oder Fluss, erwartete Temperatur, **Neopren-Regel** (erlaubt / Pflicht / verboten ab
  welcher Temperatur steht in der Ausschreibung bzw. im Reglement des Verbands; nicht aus dem
  Gedächtnis angeben)
- Windschattenfahren erlaubt oder verboten (in den meisten Altersklassen-Rennen verboten, aber
  nachlesen)
- Wechselzone: Öffnungszeiten für den Check-in, ein oder zwei Wechselzonen, Beutelsystem oder Platz
- Verpflegungsstellen: wo, was (Marke der Gels/Getränke)
- Pflichtmaterial, Startnummernband, Zeitmess-Chip

Fehlt eine Info: als offene Frage auflisten und ihm sagen, wo sie steht (Website des Rennens,
Athletenbriefing). Wenn er eine Ausschreibung als Link oder Text gibt, daraus lesen.

---

## 2. Taper

Ziel: frisch ankommen, ohne die Form zu verlieren. **Umfang runter, Intensität kurz halten,
Häufigkeit ungefähr gleich.**

| Rennen | Taper-Dauer | Umfang in der letzten Woche |
|---|---|---|
| Sprint, 10 km | 5–7 Tage | etwa 50–60 % |
| Olympisch, Halbmarathon | 7–10 Tage | etwa 50 % |
| Mitteldistanz (70.3) | 10–14 Tage | etwa 40–50 % |
| Langdistanz, Marathon | 2–3 Wochen | etwa 40 % |

- Letzte richtig harte Einheit: etwa 4–6 Tage vor einem kurzen, 7–10 Tage vor einem langen Rennen.
- In der Rennwoche **kurze** Abschnitte in Renntempo (z.B. 3×3 min) in sonst lockeren Einheiten.
- Vortag: 15–30 min locker mit ein paar kurzen Steigerungen, oder frei, wenn er das gewohnt ist.
- **Nichts Neues** in der letzten Woche: kein neues Material, keine neuen Übungen, kein neues Essen.
- Kraft: letzte 7–10 Tage keine schweren Beine.
- Die Rennwoche wird ein normaler Plan nach `trainingsplan-format`. Das Rennen selbst als Einheiten
  am Renntag eintragen (bei Triathlon Schwimmen, Rad, Laufen direkt hintereinander, `Zweck:
  Wettkampf`), damit der Coach in der App Bescheid weiss.

**Typischer Fehler:** in der Taper-Woche «noch schnell» etwas nachholen, weil man sich frisch fühlt.
Das Frischegefühl ist der Taper, der funktioniert.

---

## 3. Pacing

Grundlage sind **aktuelle Werte**: Zonen aus Strava (`get_athlete_zones`), Bestzeiten
(`get_athlete_best_efforts`), Renntempo-Einheiten der letzten Wochen, ggf. CSS- und FTP-Test.
Wunschzeiten sind kein Pacing.

### Schwimmen
- Die ersten 200–300 m sind die gefährlichsten: im Startgetümmel wird man zu schnell. Bewusst
  kontrolliert starten, dann in den eigenen Rhythmus.
- Seitlich oder hinten starten, wenn der Schwimmteil die Schwäche ist. Kostet Sekunden, spart Kraft
  und Panik.
- Orientierung alle 6–8 Züge, Bojen und Landmarken vorher ansehen.

### Rad
Richtwerte nach Distanz (Puls aus seinen Strava-Zonen, Watt nur bei verlässlicher FTP):

| Rennen | Intensität |
|---|---|
| Sprint | obere Zone 3 bis Zone 4, etwa 90–100 % FTP |
| Olympisch | Zone 3, etwa 85–95 % FTP |
| Mitteldistanz | obere Zone 2 bis untere Zone 3, etwa 75–82 % FTP |
| Langdistanz | Zone 2, etwa 65–75 % FTP |

- Bergauf nicht über die Schwelle drücken, bergab weitertreten.
- Die letzten 5 Minuten etwas lockerer und Trittfrequenz hoch: bereitet die Beine aufs Laufen vor.

### Laufen
- Nach dem Rad fühlt sich jedes Tempo langsamer an als es ist. **Den ersten Kilometer bewusst
  bremsen**, nach Uhr, nicht nach Gefühl.
- Lauf-Wettkampf allein (10 km, Halbmarathon): gleichmässig oder leicht schneller in der zweiten
  Hälfte. Renntempo aus Bestzeiten und Renntempo-Einheiten ableiten, nicht aus dem Wunschziel.
- Puls als Grenze für die erste Hälfte: nicht in Zone 5 vor der zweiten Hälfte.

Ergebnis für ihn: eine kurze Tabelle pro Disziplin mit **Ziel-Pace / Puls / Watt** und einem
Satz, wann er bremsen soll.

---

## 4. Verpflegung

Allgemeine sportwissenschaftliche Richtwerte. Er entscheidet, was er davon nutzt, und testet alles
**vorher im Training**.

**Vor dem Rennen**
- Rennen länger als etwa 90 Minuten: die letzten 1–2 Tage kohlenhydratreich und ballaststoffarm
  essen (Pasta, Reis, Brot, wenig Rohkost und Hülsenfrüchte). Bei kürzeren Rennen reicht normales
  Essen mit etwas mehr Kohlenhydraten am Vortag.
- Frühstück 2,5–3 Stunden vor dem Start, kohlenhydratreich, wenig Fett und Ballaststoffe, etwas,
  das er schon vor harten Einheiten gegessen hat.
- Koffein nur, wenn er es im Training getestet hat.

**Während des Rennens**

| Renndauer | Kohlenhydrate |
|---|---|
| unter ~75 min | nicht nötig, Frühstück reicht |
| 1–2,5 h | etwa 30–60 g pro Stunde |
| über 2,5 h | 60–90 g pro Stunde, Mischung aus Glukose und Fruktose, Darm muss das trainiert sein |

- Trinken nach Durst, als Richtwert 400–800 ml pro Stunde, bei Hitze mehr und mit Salz.
- Im Triathlon auf dem Rad essen (leichter als beim Laufen), auf dem Lauf eher Gels und Wasser.
- Was an den Verpflegungsstellen gereicht wird, steht in der Ausschreibung. Wenn er es nicht kennt:
  selbst mitnehmen.

Ergebnis für ihn: ein Plan «was, wann, wie viel», z.B. «Rad: alle 20 min ein halbes Gel, 1 Flasche
pro Stunde».

---

## 5. Checkliste

Als Liste zum Abhaken ausgeben, angepasst an das Rennen (nur was zutrifft):

**Allgemein:** Startnummer, Zeitmess-Chip, Startnummernband, Ausweis/Lizenz falls nötig, Uhr
geladen, Sonnencreme, Wechselkleidung, Essen und Trinken für vorher und nachher, Sicherheitsnadeln.

**Schwimmen:** Neopren (falls erlaubt), Gleitcreme gegen Scheuern, zwei Schwimmbrillen (klar und
getönt), Badekappe (meist vom Veranstalter), Ohrstöpsel falls gewohnt.

**Rad:** Rad am Vortag geprüft (Bremsen, Reifendruck, Schaltung, Akku bei elektronischer Schaltung),
Helm, Radschuhe, Brille, Flaschen gefüllt, Verpflegung am Rad befestigt, Ersatzschlauch oder
Pannenspray, Reifenheber, CO2/Pumpe, Gang für den Start eingelegt.

**Laufen:** Laufschuhe mit Schnellschnürung, Kappe/Visor, Socken (oder ohne, wenn geübt), Gels.

**Wechselzone (Regeln, die oft vergessen werden):**
- Helm **zu**, bevor das Rad vom Ständer genommen wird, und erst offen, wenn es wieder hängt.
- Aufsteigen erst nach der Aufsteigelinie, absteigen vor der Absteigelinie.
- Keine Kopfhörer.
- Eigenen Platz vorher von der Schwimm-Ausgangsseite aus ablaufen und sich eine Landmarke merken.

---

## 6. Zeitplan Renntag

Rückwärts ab Startzeit, mit seinen echten Zeiten (Anreise, Check-in-Öffnung):

```
Start            09:00
Einschwimmen     08:30–08:45 (falls erlaubt)
Neopren an       08:20
Wechselzone zu   08:15  ← aus Ausschreibung
Check-in Rad     07:30
Ankunft          07:15
Abfahrt          06:30
Frühstück        06:00
Aufstehen        05:40
```

Puffer für Parkplatz, WC-Schlange und Neopren anziehen einplanen.

---

## 7. Plan B

| Wenn | Dann |
|---|---|
| Hitze | Pacing um eine halbe Zone runter, früher und mehr trinken, Salz, Wasser über Kopf |
| Kälte / Regen | Rad: Jacke oder Ärmlinge in der Wechselzone bereit, bergab vorsichtig |
| Neopren-Verbot unerwartet | ruhiger starten, Atemrhythmus finden; nichts erzwingen |
| Panik beim Schwimmen | auf den Rücken drehen, Arm heben, ans Kajak oder an die Boje; aufgeben ist erlaubt |
| Platten | Ruhe, Schlauch/Spray, das kostet Minuten, nicht das Rennen |
| Seitenstechen | langsamer, tief ausatmen, kurz gehen |
| Krämpfe | Tempo raus, dehnen, Salz und Kohlenhydrate |
| Startverschiebung | Frühstück-Abstand beachten, kleines Gel 15 min vor dem neuen Start |
| krank in der Rennwoche | Fieber oder Symptome unterhalb des Halses: nicht starten |

---

## 8. Nach dem Rennen

- **Erholung:** Sprint einige Tage locker, Olympisch und Halbmarathon etwa eine Woche locker,
  Mitteldistanz etwa zwei Wochen, Langdistanz und Marathon drei bis vier. In der Zeit keine
  harten Einheiten, auch wenn er sich gut fühlt.
- **Auswertung**, kurz: Strava-Aktivität(en) des Rennens, Splits pro Disziplin, Puls- und
  Pace-Verlauf gegen den Plan. Drei Fragen: Was lief nach Plan? Wo ging Zeit verloren (Wechsel,
  Start, Einbruch)? Was ändern wir am Training? Das Ergebnis geht an `triathlon-coach` für die
  nächste Saisonplanung.
- Neue Bestzeiten bedeuten oft neue Zonen: prüfen, ob die Strava-Zonen nachgezogen werden sollten,
  und es ihm vorschlagen, nicht selbst ändern.
- Auf Wunsch als Notiz im Obsidian-Vault unter `Fitness Tracker/` (nach `obsidian-vault-organizer`).

---

## Ausgabe

Ein Renn-Dokument, in dieser Reihenfolge, damit er es am Vorabend durchgehen kann:

1. Renndaten (mit offenen Fragen markiert)
2. Taper / Rennwoche (Verweis auf den Plan)
3. Pacing-Tabelle
4. Verpflegungsplan
5. Checkliste
6. Zeitplan Renntag
7. Plan B

Im Chat als Markdown. Auf Wunsch als Datei oder Obsidian-Notiz.

---

## Typische KI-Fehler

| KI-Standard | Stattdessen |
|---|---|
| Neopren-Temperaturgrenzen, Startzeiten, Streckendetails aus dem Gedächtnis | aus Ausschreibung/Reglement oder als offene Frage |
| Pacing aus der Wunschzeit abgeleitet | aus aktuellen Daten, Wunschzeit nur als Vergleich |
| Carboloading für einen Sprint | nur bei Rennen über ~90 min |
| 90 g Kohlenhydrate pro Stunde ohne Darmtraining | Menge, die im Training getestet ist |
| neue Schuhe / neues Gel «fürs Rennen» | nur Erprobtes |
| harte Einheit in der Taper-Woche, «weil die Form gut ist» | kurz und knackig, sonst locker |
| allgemeine Checkliste mit Dingen, die nicht zutreffen | an Rennen und Format angepasst |
| ärztliche Ratschläge bei Krankheit oder Verletzung kurz vor dem Rennen | klare Regel (Fieber: nicht starten), sonst Fachperson |
| Koffein-Empfehlung ohne Nachfrage | nur wenn erprobt |
