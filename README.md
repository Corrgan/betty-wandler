# Betty-Wandler (vormals ArduinoTog)

Arduino-Nano-Platine, um ein **VAG/Audi-Kombiinstrument ab ca. 2000 in ein älteres Auto** einzubauen (hier: Audi-A6-C5-Kombi in einem VW T3 Syncro mit 1.9 TDI).

Ein Nano erledigt drei Aufgaben:

| Funktion | Was sie macht |
|---|---|
| **TOG / Öltemperatur** | Emuliert den pulscodierten Öltemperaturgeber (TOG), den das Kombi erwartet – auf Basis eines normalen VW-Öltemperaturfühlers (A1). Keine Warnungen, Anzeige funktioniert. |
| **Tankanzeige** | Liest den originalen (alten) Tankgeber (A2) und steuert den Tankeingang des Kombis über ein schaltbares Widerstandsnetz (PhotoMOS-Relais: drei Öffner, fünf Schließer – ohne Strom steht der Ausgang auf „leer“, ≈ 65,5 Ω; nicht abgedeckt: hängender Nano, lose Ausgangsklemme, fehlende Masse). Die Kennlinie wird per USB eingemessen und im EEPROM gespeichert. |
| **Warnleuchten-Ausgang** | Open-Drain-Ausgang (Nano-Pin D5, MOSFET), der eine Warnleuchten-Leitung des Kombis (z. B. ABS) nach Masse ziehen kann. |

> ⚠️ **Stand: Entwurf, noch nicht gebaut oder im Fahrzeug getestet** (v2, 20.12.2026; Review und Swarm-Abnahme eingearbeitet: Schaltreglermodul statt Linearregler, Entprellung/CRC in der Firmware, neues Gehäuse mit Buchstaben-Legende). Nutzung auf eigene Gefahr – das Ding hängt an der Fahrzeugelektrik.

## Aufbau des Repos

```
firmware/betty_wandler/    Arduino-Sketch (Nano, ATmega328P)
hardware/pcb/              KiCad-9-Platine (Versorgung: Schaltreglermodul Traco TSR 1-2450 aus 12 V Zündungsplus), Generator-Skripte (platine.py, fuellen.py, exportieren.py), JLCPCB-Fertigungsdaten (Gerber-ZIP, BOM, CPL)
hardware/enclosure/        OpenSCAD-Gehäuse + STLs (Unterteil mit M5-Laschen, Deckel mit 2 Schrauben, Buchstaben an den Öffnungen + Legende; PETG)
docs/                      Schaltplan, Anschlussplan (PDF), Bau- und Einmess-Anleitung (LIESMICH.txt)
legacy/                    die ursprünglichen ArduinoTog-Sketches
```

## Schnellstart

1. Platine bestellen (2 Lagen, 1,6 mm, bestückt) mit den Dateien aus `hardware/pcb/fertigung/` – Details in `docs/LIESMICH.txt`.
2. `firmware/betty_wandler/betty_wandler.ino` auf einen Arduino Nano flashen.
3. Anschließen wie in `docs/anschlussplan.pdf`.
4. Per USB einmessen (Serieller Monitor, 115200 Baud): `ohm <wert>`, `neu`, `hier <ohm>` (je Füllstand), `tabelle`, `speichern`, `auto`.
5. Gehäuse (`hardware/enclosure/`) in **PETG** (nicht PLA) drucken, Deckel umgedreht aufsetzen – Hinweise zu Montage, Schrauben, Legende (Buchstabe = Funktion) und Kühlung in `docs/LIESMICH.txt`. Vor dem Anschluss die TOG-Leerlaufspannung am Kombi messen.

## Danke

- [BlackBrix/TinyTOG](https://github.com/BlackBrix/TinyTOG) für die ursprüngliche TOG-Recherche und -Logik.
- gnif (hostfission) fürs Korrigieren und Erklären des ersten Codes.

Lizenz: GPL-3.0 (siehe `LICENSE`).
