"""Schaltplan-Übersicht Betty-Wandler (Tank + TOG/Öltemperatur) als SVG → schaltplan.png (Stand 21.12.2026 (Öffner K1–K3), aus platine.py/Firmware abgeglichen)."""
W, H = 1500, 1060
TXT, MUT, LINE, ACC = "#1a1a19", "#6b6a64", "#1a1a19", "#2a78d6"
o = [f'<rect width="{W}" height="{H}" fill="#fcfcfb"/>',
     f'<text x="30" y="42" font-size="28" font-weight="700" fill="{TXT}">Betty-Wandler – Schaltplan (Tankgeber + Öltemperatur/TOG + ABS)</text>',
     f'<text x="30" y="70" font-size="16" fill="{MUT}">Arduino Nano gesteckt · JLCPCB bestückt · Stand = Platine/Firmware 21.12.2026, Werte aus platine.py · D2…D11 = Arduino-Nano-Pins</text>']


def box(x, y, w, h, title, lines, col=LINE):
    o.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="8" fill="#ffffff" stroke="{col}" stroke-width="2"/>')
    o.append(f'<text x="{x+12}" y="{y+26}" font-size="18" font-weight="600" fill="{TXT}">{title}</text>')
    for i, l in enumerate(lines):
        o.append(f'<text x="{x+12}" y="{y+52+i*22}" font-size="15" fill="{TXT}">{l}</text>')


def wire(pts, label=None, col=LINE, at=0.5):
    d = "M" + " L".join(f"{x},{y}" for x, y in pts)
    o.append(f'<path d="{d}" fill="none" stroke="{col}" stroke-width="2"/>')
    if label:
        (x1, y1), (x2, y2) = pts[0], pts[1]
        o.append(f'<text x="{x1+(x2-x1)*at+4}" y="{y1+(y2-y1)*at-6}" font-size="14" fill="{MUT}">{label}</text>')


# Klemmen (Reihenfolge wie Platine, von links nach rechts)
box(30, 110, 250, 200, "X1 Klemme Eingang", ["1  ÖL  (Öltemperatur-Fühler)", "2  GEBER  (Tankgeber T3)", "3  GND  (Masse, Kl. 31)", "4  +12 V  (Zündung, Kl. 15)"])
box(30, 700, 250, 200, "X2 Klemme Ausgang", ["1  TANK-A  (Kombi)", "2  TANK-B  (Kombi)", "3  TOG  (Signal → Kombi)", "4  ABS  (Open-Drain)"])

# Versorgung
box(330, 110, 360, 250, "Versorgung (von X1 aus)", ["F1  PTC 1812L050/30 (0,5 A, 30 V)", "D2  SMBJ18CA TVS, bidirektional (vor D1)", "D1  SS34 Verpolschutz (SMA)", "C1  10 µF/50 V am Moduleingang", "U1  Schaltregler Traco TSR 1-2450 (SIP-3)", "     Pin 1 +Vin · 2 GND · 3 +Vout", "     6,5…36 V → 5 V / 1 A, ca. 90 %", "C2/C3  10 µF + 100 nF am +5 V"])
wire([(280, 165), (330, 165)], "+12V")

# Nano
box(760, 300, 300, 400, "Arduino Nano (Sockel)", ["+5V  ← U1 (Pin 27)", "GND  (Pin 4, 29)", "A2   ← Tankgeber", "A1   ← Öltemperatur", "Pin D2–D4, D7–D11 → 8 Relais (680 Ω)", "Pin D6 → TOG-Ausgang", "Pin D5 → ABS (HIGH = nach Masse)", "VIN  frei", "USB  zum Programmieren", "      und Kalibrieren"], ACC)
wire([(690, 215), (910, 215), (910, 300)], "+5V")

# Eingänge
box(330, 390, 360, 130, "Eingang Tankgeber", ["R1 150 Ω/2010 (5 %) nach +5 V (Geber an Masse)", "R2 10 kΩ + C4 100 nF → A2", "D3 SMAJ12A (Schutz, Leckstrom µA)"])
wire([(280, 205), (305, 205), (305, 450), (330, 450)], "Geber")
wire([(690, 450), (760, 450)], "A2")
box(330, 550, 360, 120, "Eingang Öltemperatur", ["R3 1 kΩ nach +5 V (wie ArduinoTog)", "R4 10 kΩ + C5 100 nF → A1", "D4 SMAJ12A (Schutz, Leckstrom µA)"])
wire([(280, 185), (290, 185), (290, 620), (330, 620)], "Öl")
wire([(690, 620), (760, 620)], "A1")

# Relais-Kette
box(1130, 110, 340, 560, "Widerstands-Kette Tank", ["8 Widerstände in Reihe (RC1…RC8):", "120 · 130 · 62 · 33 Ω", "16 · 8,2 · 3,9 · 2,0 Ω", "= ≈ 4,2 … 375 Ω (Lücken ≤ 4 Ω)", "jeder überbrückt von einem PhotoMOS:", "K1–K3 (120 · 130 · 62 Ω): ÖFFNER", " GAQY412S, stromlos ZU", "K4–K8: Schließer AQY212GS", "(SOP-4, Raster 2,54 mm)", "stromlos ≈ 65,5 Ω = „leer“", "Relais-LED: Arduino-Pin", "→ RL 680 Ω → LED → Masse", "", "Kombi sieht zwischen A und B", "genau den gewählten Widerstand,", "galvanisch getrennt vom Arduino"], ACC)
wire([(1060, 400), (1130, 400)], "8× Steuer")
wire([(1300, 670), (1300, 685), (150, 685), (150, 700)], "Tank A/B")

# TOG
box(330, 700, 360, 110, "TOG-Ausgang (ArduinoTog)", ["Nano-Pin D6 → R5 1 kΩ → X2/3", "DD1 BAT54: D6-Knoten (hinter R5) → +5 V", "DT1 SMAJ15A gegen Spitzen (TOG → Masse)"])
wire([(760, 650), (720, 650), (720, 740), (690, 740)], "D6")
wire([(330, 780), (280, 780)], "TOG")

# ABS
box(330, 830, 360, 130, "ABS-Ausgang", ["Nano-Pin D5 → R6 100 Ω → Gate Q1 AO3400A", "R7 100 kΩ Gate → Masse (Pulldown)", "Drain → X2/4 (zieht nach Masse)", "DA1 SMAJ15A gegen Spitzen"])
wire([(760, 680), (730, 680), (730, 880), (690, 880)], "D5")
wire([(330, 880), (305, 880), (305, 860), (280, 860)], "ABS")

o.append(f'<text x="30" y="1035" font-size="15" fill="{MUT}">Offen: TOG-Leerlaufspannung am Kombi vor dem Anschluss messen; Tankgeber-/Kombi-Bereiche (Kalibrier-Modus), Ölfühler, ABS-Leitung prüfen.</text>')
open(__import__("os").path.join(__import__("os").path.dirname(__file__), "schaltplan.svg"), "w").write(
    f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" font-family="DejaVu Sans, sans-serif">' + "\n".join(o) + "</svg>")
