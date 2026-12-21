// Gehäuse Betty-Wandler v2 (Platine 76 × 92 mm × 1,6 mm) – Unterteil + Deckel (Swarm-Abnahme 20.12.2026).
// DRUCK IN PETG (oder ASA), NICHT in PLA: hinter dem Armaturenbrett wird es im Sommer > 60 °C. Alles ohne Stützen druckbar:
//   Unterteil Öffnung nach oben; Deckel mit der AUSSENSEITE auf dem Druckbett (Lippe zeigt nach oben).
// Wärme: Seit dem Schaltreglermodul (Traco TSR 1-2450, ~90 % Wirkungsgrad, Datenblatt: Volllast bis 60 °C ohne Kühlkörper) fällt kaum Wärme an
//   → keine Boden-/Deckelschlitze mehr; nur 3 kleine, schräg nach unten laufende Schlitze in der rechten Wand neben dem Modul (tropf-/staubgeschützt).
// DECKEL: wird nach dem Drucken UM DIE LANGE (Y-)ACHSE UMGEDREHT aufgesetzt → alle Merkmale sind im Modell in X gespiegelt.
//   Deckel-Befestigung: 4 Schrauben (je 2 Ohren an der rechten Wand und an der linken = USB-Seite, gleiche Bauart) + 2 Rastnasen vorn/hinten.
// Beschriftung: je Öffnung EIN großer Buchstabe + Legende, alles in die Deckel-AUSSENSEITE vertieft (Bettseite beim Druck, 0,7 mm tief, Strich ≥ 1 mm, nur die Ö-Punkte 0,7 mm).
// teil = "unterteil" | "deckel" | "alles"
teil = "alles";
attrappe = false;                  // true: zusätzlich Platinen-Attrappe (nur für Prüfungen)
font = "DejaVu Sans:style=Bold";
$fn = 40;

pcb_w = 76; pcb_h = 92; pcb_t = 1.6;
spalt = 1.0; wand = 2.2; boden = 2.0;
in_w = pcb_w + 2*spalt; in_h = pcb_h + 2*spalt;
aus_w = in_w + 2*wand; aus_h = in_h + 2*wand;
abst_h = 5;                       // Abstandshalter unter der Platine
pcb_z = boden + abst_h;           // Unterkante Platine
innen_hoehe = 27;                 // Nano auf Sockel + Klemmen + Modul (Oberkante 10,1 mm über Platine = 18,7 mm) + Luft; Deckelplatte kommt oben drauf (+2)
gesamt_h = boden + innen_hoehe;
// Höhen (über Gehäuseboden z=0). Sockel 8,5 mm (LCSC C124408: Isolatorhöhe 8,5), Stiftleisten-Kunststoff 2,5 mm = Annahme (am Nano nachmessen),
// Modul 10,1 mm (Traco-Datenblatt, Gesamthöhe inkl. 0,5 Abstand).
// stift_h 2,4: am AZ-Delivery-Nano gemessen (User 21.12.2026: Plastik + Platine 4 mm − nano_t 1,6); Arduino-Zeichnung A000005 S. 11: 2,5.
// usb_h 4,05 = Würth 651005136521 (Mini-B-Buchse, Zeichnung): Höhe 3,90 ±0,15 → ungünstigster Wert 4,05 (Arduino-Zeichnung gemessen ≈ 3,8).
sockel_h = 8.5; stift_h = 2.4; nano_t = 1.6; usb_h = 4.05; modul_h = 10.1;
nano_unten = pcb_z + pcb_t + sockel_h + stift_h;   // 19,6
nano_oben  = nano_unten + nano_t;                  // 21,2
usb_oben   = nano_oben + usb_h;                    // 25,25
modul_oben = pcb_z + pcb_t + modul_h;              // 18,7
steg_spalt = 2.0;                                  // Niederhalter-Stege enden so hoch über der Nano-Platine (2–3 mm Schaumstoff)

// Platinen-Koordinaten (KiCad: x 5..81, y 0..92, y nach unten) → Gehäuse
function P(x, y) = [wand + spalt + (x - 5), wand + spalt + (pcb_h - y)];
// 6 Befestigungspunkte (Platinen-Koordinaten, = HOLES in platine.py): 4 rechts/mittig + 2 am linken Rand (Review W4)
loecher = [[40, 71], [77.5, 88.5], [77.5, 3.5], [77, 50], [8, 88.5], [8, 36]];
x1_von = 13.5; x1_bis = 35.0;       // Klemme X1 (Platinen-x der Öffnung, ±1 mm Rand um die Drahteinführungen; X1 sitzt 2,5 mm weiter rechts)
x2_von = 7;    x2_bis = 28.5;       // Klemme X2
trage_y = [32, 66];                 // Deckelschrauben: Ohren an der rechten Wand (Gehäuse-y)
trage_y_usb = [30, 68];             // Deckelschrauben auf der USB-Seite (linke Wand); Säulenkanten y 33,5 / 64,5, Wandöffnung y 38,8…52,4 (≥ 5 mm Steg), Lippen-Ausklinkung im Deckel y 38,1…53,1
deckel_t = 2;                       // Deckelplatte; sitzt AUF der Wandoberkante (z = gesamt_h … gesamt_h + 2), Lippe taucht 4 mm in die Wände
rast_z = gesamt_h - 2.6;            // Rastnase: z 26,4 … 27,4 (Nut im Deckel passt dazu)

// USB-Stecker-Hüllkörper (Mini-B, Kabel des Users), Belege: siehe PRUEFUNG-USB in der Doku/Commit-Nachricht
st_ofb = 11.6;   // Overmold-Breite: USB-IF-Zeichnung Fig. 6-8 „11,0 MAX“; Foto-Messung 11,0 ±0,6 → größter belegter Wert 11,6
st_ofh = 8.5;    // Overmold-Höhe: USB-IF Fig. 6-8 „8,5 MAX“ (aus der Draufsicht nicht messbar)
// Gemessen am Kabel des Users (21.12.2026): 11 mm quer × 8 mm hoch – liegt innerhalb st_ofb/st_ofh; Prüfung mit 11×8 und 1 mm Luft: kollisionsfrei.
st_ofl = 30.3;   // Overmold-Länge inkl. Knickschutz: Foto 29,4…30,3 (USB-IF „27,0 REF“)
st_mb = 6.84; st_mh = 3.04; st_ml = 7.5;   // Metallteil: USB-IF Fig. 6-15 (6,8 +0,04 × 3,0 +0,04); Länge frei ≥ 6,8 MIN, Tensility 7 +0,5
st_luft = 1.2;   // Abstand Overmold-Vorderkante – Buchsenvorderkante: USB-IF „1,2 MIN“ (Metall 6,8 MIN − Einstecktiefe 5,6)
usb_vor = 2.1;   // Buchse ragt über die Platinenkante: Arduino-Zeichnung ≈ 1,8; Foto ≈ 2,1 → ungünstigster Wert (Stecker sitzt am tiefsten in der Wand)
usb_z0 = 16.5;   // Unterkante der USB-Wandöffnung
// Öffnung mit 45°-Fasen an den oberen Ecken (keine freie Brücke > Dachbreite, ohne Stütze druckbar); steg = mittlerer Steg (0 = keiner)
module profil(w, h, ch, steg = 0) {
    difference() {
        polygon([[0, 0], [w, 0], [w, h - ch], [w - ch, h], [ch, h], [0, h - ch]]);
        if (steg > 0) translate([w/2 - steg/2, -1]) square([steg, h + 2]);
    }
}
// Wanddurchbruch in der Vorder-/Rückwand (Durchbruch entlang Y), u = x0 … x0+w, v = z0 … z0+h
module loch_y(x0, w, z0, h, ch, steg, y0, d) translate([x0, y0 + d, z0]) rotate([90, 0, 0]) linear_extrude(d) profil(w, h, ch, steg);
// Wanddurchbruch in der linken Wand (entlang X), u = y0 … y0+w
module loch_x(y0, w, z0, h, ch, x0, d) translate([x0, y0, z0]) rotate([90, 0, 90]) linear_extrude(d) profil(w, h, ch, 0);

// Rastnase innen an der Vorderwand (Profil: 45° unten = druckbar, flache Fase oben = Einführschräge), 1,0 mm hoch, 0,6 mm tief, 16 mm breit
module nase_vorn(z0) translate([aus_w/2 - 8, wand, z0]) rotate([90, 0, 90]) linear_extrude(16) polygon([[-0.2, 0], [0, 0], [0.6, 0.6], [0.6, 0.75], [0, 1.0], [-0.2, 1.0]]);

module unterteil() {
    difference() {
        cube([aus_w, aus_h, gesamt_h]);
        translate([wand, wand, boden]) cube([in_w, in_h, gesamt_h]);
        // USB (linke Wand), Nano-Mitte y=49.6: Schlitz 13,6 mm breit (Stecker-Hülle 11,6 + 1 mm Spiel je Seite), nach oben offen bis zur Wandoberkante
        // (Stecker-Oberkante z 27,5 + 1 mm Spiel läge über einer geschlossenen Brücke; der Deckel schließt den Schlitz von oben), Unterkante z 16,5
        usb = P(5, 49.6);
        translate([-1, usb[1] - st_ofb/2 - 1, usb_z0]) cube([wand + 2, st_ofb + 2, gesamt_h - usb_z0 + 1]);
        // Klemme X2 oben (Kombi), Drahteinführung zur oberen Wand (Platinen-y=0), mittlerer Steg 1,2 mm zwischen Klemme 2 und 3
        x2a = P(x2_von, 0); x2b = P(x2_bis, 0);
        loch_y(x2a[0], x2b[0] - x2a[0], pcb_z + pcb_t + 0.5, 9, 4, 1.2, aus_h - wand - 1, wand + 2);
        // Klemme X1 unten (Versorgung/Geber/Öl), Drahteinführung zur unteren Wand (Platinen-y=92)
        x1a = P(x1_von, 92); x1b = P(x1_bis, 92);
        loch_y(x1a[0], x1b[0] - x1a[0], pcb_z + pcb_t + 0.5, 9, 4, 1.2, -1, wand + 2);
        // Lüftung: nur 3 kleine Schlitze rechte Wand neben dem Schaltregler (Platinen-y 72…80 → Gehäuse-y 15…23), schräg nach unten
        // (Außenseite 2,2 mm tiefer als Innenseite → Tropfwasser/Staub läuft nicht hinein; 45°, ohne Stütze druckbar)
        for (y = [14.5, 19.5, 24.5]) hull() {
            translate([aus_w - wand - 0.5, y, 13.5]) cube([0.01, 2.5, 6]);
            translate([aus_w + 0.5, y, 13.5 - wand - 1.0]) cube([0.01, 2.5, 6]);
        }
        // Kabelbinder-Löcher im Boden (liegen offen unter der Platine, bei Staub/Feuchte mit Klebeband/Kabelbinderkopf verschließen)
        for (p = [[aus_w/2 - 20, aus_h/2], [aus_w/2 + 20, aus_h/2]]) translate([p[0], p[1], -1]) cylinder(d = 4.2, h = boden + 2);
    }
    // Befestigungslaschen links und rechts (je 2 Langlöcher für M5)
    for (seite = [0, 1]) {
        x = seite == 0 ? -14 : aus_w;
        translate([x, 0, 0]) difference() {
            cube([14, aus_h, 4]);
            for (y = [14, aus_h - 14]) hull() for (dy = [-2, 2]) translate([7, y + dy, -1]) cylinder(d = 5.5, h = 6);
        }
        // Versteifung zwischen Lasche und Wand
        for (y = [aus_h/2 - 1.5]) translate([seite == 0 ? -10 : aus_w, y, 0])
            hull() { cube([10, 3, 0.1]); translate([seite == 0 ? 10 : 0, 0, 0]) cube([0.1, 3, 14]); }
    }
    // Abstandshalter mit Sackloch 2,6 mm / 5,0 mm tief für Blechschraube 2,9×6,5 (Kopf ≤ 5,8 mm) oder M3×6 (selbstschneidend)
    for (l = loecher) {
        p = P(l[0], l[1]);
        translate([p[0], p[1], boden - 0.01]) difference() {
            cylinder(d = 6.5, h = abst_h);
            translate([0, 0, abst_h - 5.0]) cylinder(d = 2.6, h = 5.1);
        }
    }
    // Schraubohren für den Deckel (rechte Wand und – gespiegelt – linke USB-Seite; senkrechte Säule bis unter die Deckelplatte, Loch 8 mm tief für Blechschraube 2,9×9,5)
    module saeule(y) difference() {
        hull() {
            translate([aus_w + 3.5, y, 3.9]) cylinder(d = 7, h = gesamt_h - 3.9);
            translate([aus_w - 0.5, y - 3.5, 3.9]) cube([1, 7, gesamt_h - 3.9]);
        }
        translate([aus_w + 3.5, y, gesamt_h - 8]) cylinder(d = 2.6, h = 9);
    }
    for (y = trage_y) saeule(y);
    translate([aus_w, 0, 0]) mirror([1, 0, 0]) for (y = trage_y_usb) saeule(y);
    // Rastnasen innen oben für den Deckel (vorn und hinten, mittig)
    nase_vorn(rast_z);
    translate([0, aus_h, 0]) mirror([0, 1, 0]) nase_vorn(rast_z);
}

// Buchstabe/Text in Deckel-Außenseite vertieft (Koordinaten wie im Gehäuse von oben gesehen; wird in gespiegelt() umgedreht)
tiefe = 0.7;
module gravur(s, x, y, size, ha = "center", xs = 1, va = "center") translate([x, y, -1]) linear_extrude(1 + tiefe) scale([xs, 1]) text(s, size = size, halign = ha, valign = va, font = font);

module deckel() {
    lippe = 4; tol = 0.35;
    nano_a = P(9.44 - 3.8, 42 - 1.4); nano_b = P(45 + 3.8, 57.24 + 1.4);
    x2a = P(x2_von, 0); x2b = P(x2_bis, 0); x1a = P(x1_von, 92); x1b = P(x1_bis, 92);
    usb = P(5, 49.6);
    steg_h = gesamt_h - (nano_oben + steg_spalt);   // Stege enden steg_spalt über der Nano-Platine
    // Merkmale in GEHÄUSE-Koordinaten; beim Umdrehen um die Y-Achse wird x → aus_w − x, daher hier gespiegelt
    module ohr(y) hull() {
        translate([aus_w + 3.5, y, 0]) cylinder(d = 8, h = 2);
        translate([aus_w - 1, y - 3.5, 0]) cube([1, 7, 2]);
    }
    module gespiegelt() { translate([aus_w, 0, 0]) mirror([1, 0, 0]) children(); }
    difference() {
        union() {
            cube([aus_w, aus_h, 2]);
            // Niederhalter: zwei Stege über den Nano-Längskanten, enden steg_spalt über der Nano-Platine → 2-3 mm Schaumstoff dazwischen
            gespiegelt() for (y = [nano_b[1] + 1.5, nano_a[1] - 4.5]) translate([nano_a[0] + 6, y, 2]) cube([nano_b[0] - nano_a[0] - 8, 3, steg_h]);
            // Schraubohren (Platte), passend zu den Säulen am Unterteil (rechts und USB-Seite links)
            gespiegelt() {
                for (y = trage_y) ohr(y);
                translate([aus_w, 0, 0]) mirror([1, 0, 0]) for (y = trage_y_usb) ohr(y);
            }
            translate([wand + tol, wand + tol, 2]) difference() {
                cube([in_w - 2*tol, in_h - 2*tol, lippe]);
                translate([1.6, 1.6, -1]) cube([in_w - 2*tol - 3.2, in_h - 2*tol - 3.2, lippe + 2]);
            }
        }
        gespiegelt() {
            // Lippe über der USB-Öffnung ausklinken (Stecker + Spiel)
            translate([wand - 0.1, usb[1] - 7.5, 1.99]) cube([tol + 1.6 + 0.6, 15, lippe + 1]);
            // Aussparung Schraubenzugang über den Klemmen, auf die Schraubenmitte zentriert (Platinen-y 6,5 bzw. 85,5), ±3,5 mm
            translate([x2a[0], P(0, 6.5)[1] - 3.5, -1]) cube([x2b[0] - x2a[0], 7, 4]);
            translate([x1a[0], P(0, 85.5)[1] - 3.5, -1]) cube([x1b[0] - x1a[0], 7, 4]);
            // Schraubenlöcher Ø 3,4 in den Ohren
            for (p = [for (y = trage_y) [aus_w + 3.5, y], for (y = trage_y_usb) [-3.5, y]]) translate([p[0], p[1], -1]) cylinder(d = 3.4, h = 4);
            // Buchstaben an den Öffnungen: je Klemme eine gerade Reihe auf gleicher Grundlinie, jeder Buchstabe mittig auf seinem Klemmenpin
            // (Raster 5,08 mm), 2 mm Abstand zur Schraubzugangs-Öffnung. Großbuchstabe = 1,012 × size hoch (gemessen, DejaVu Sans Bold).
            // size 6 → 6,07 mm hoch; in x auf 68 % gestaucht → breitestes Paar A|B 3,9 mm, Lücke ≥ 1,2 mm, senkrechter Strich ≈ 1,05 mm.
            bs = 6; bx = 0.68; kap = 1.012 * bs; luft = 2;
            for (i = [0:3]) {
                gravur(["A", "B", "C", "D"][i], P(16.5 + i*5.08, 0)[0], P(0, 85.5)[1] + 3.5 + luft, bs, "center", bx, "baseline");
                gravur(["E", "F", "G", "H"][i], P(10 + i*5.08, 0)[0], P(0, 6.5)[1] - 3.5 - luft - kap, bs, "center", bx, "baseline");
            }
            gravur("U", 5, usb[1], bs, "center", bx);   // linke Kante 3,3 mm vom Deckelrand, mittig auf der USB-Öffnung
            // Legende rechts neben den Öffnungen, eine Spalte in Lage-Reihenfolge (oben E–H, Mitte U, unten A–D), Höhe 5,06 mm, x 85 %.
            // Buchstaben-Spalte zentriert bei leg_x, Funktion links bündig bei leg_x + 4,4; Zeilenraster 9 mm, Block mittig auf dem Deckel.
            // Breite (gemessen): A-Hälfte 2,2 + „12V KL15“ bis leg_x + 34,7 → Block 37 mm, Rand je ≈ 6 mm (X1-Öffnung | Deckelkante).
            // „+“ weggelassen: sein senkrechter Strich wäre bei x 85 % nur 0,7 mm breit.
            leg_x = 41.5; leg_z = 9;
            leg = [["E", "TANK-A"], ["F", "TANK-B"], ["G", "TOG"], ["H", "ABS"], ["U", "USB"],
                   ["A", "ÖL"], ["B", "GEBER"], ["C", "GND"], ["D", "12V KL15"]];
            for (k = [0:8]) {
                y = aus_h/2 + (4 - k) * leg_z - 1.012 * 5.0 / 2;
                gravur(leg[k][0], leg_x, y, 5.0, "center", 0.85, "baseline");
                gravur(leg[k][1], leg_x + 4.4, y, 5.0, "left", 0.85, "baseline");
            }
        }
        // Rastnuten passend zu den Nasen (mittig → spiegelsymmetrisch): 1,6 mm hoch (Nase 1,0), montiert z 26,1 … 27,7
        for (y = [wand + tol - 0.01, aus_h - wand - tol - 0.7]) translate([aus_w/2 - 8.5, y, gesamt_h + deckel_t - (rast_z - 0.3 + 1.6)]) cube([17, 0.71, 1.6]);
    }
}

module buchse() {   // USB-Buchse am linken Ende (Arduino-Zeichnung: 9,5 lang, Überstand usb_vor; Breite Würth 8,0 ±0,25 → 8,5)
    a = P(5.64 - usb_vor, 53.87); translate([a[0], a[1], nano_oben]) cube([9.5, 8.5, usb_h]);
}
module attrappe_pcb() {   // nur zur Prüfung/Vorschau: Platine + Bauteile (Höhen: Datenblatt bzw. Annahme, s. o.)
    z0 = pcb_z;
    color("darkgreen") translate([P(5, 92)[0], P(5, 92)[1], z0]) cube([76, 92, pcb_t]);
    module box(x0, y0, x1, y1, h, zb = z0 + pcb_t) { a = P(x0, y1); translate([a[0], a[1], zb]) cube([x1 - x0, y1 - y0, h]); }
    color("orange") box(13.4, 79.8, 34.8, 90.9, 10);            // X1 (Höhe 10 mm angenommen)
    color("orange") box(7.5, 0, 27.5, 11.5, 10);                // X2 (ungefähr)
    color("red") box(58.15, 72.35, 69.95, 80.05, modul_h);      // Schaltreglermodul TSR 1 (Datenblatt: 11,7 × 7,5 × 10,1 mm)
    color("black") box(7.6, 55.5, 46.8, 59.1, sockel_h);        // J4
    color("black") box(7.6, 40.3, 46.8, 43.9, sockel_h);        // J3
    color("royalblue") box(5.64, 40.6, 48.8, 58.64, nano_t, nano_unten);   // Nano (Fall B: Stiftleistenkunststoff stift_h unter der Nano-Platine)
    color("silver") buchse();
    color("gray") for (l = loecher) { p = P(l[0], l[1]); translate([p[0], p[1], z0 + pcb_t]) cylinder(d = 5.8, h = 2); }   // Schraubenköpfe
}

// Stecker-Hüllkörper in Gehäusekoordinaten; sp = Aufmaß (mm) rundum für Abstandsprüfung, dx/dz = Verschiebung (Positivkontrolle)
module stecker(sp = 0, dx = 0, dz = 0) {
    ub = P(5, 49.6); xv = P(5.64 - usb_vor, 0)[0] - st_luft + dx; zc = nano_oben + usb_h/2 + dz;
    translate([xv - st_ofl - sp, ub[1] - st_ofb/2 - sp, zc - st_ofh/2 - sp]) cube([st_ofl + 2*sp, st_ofb + 2*sp, st_ofh + 2*sp]);   // Overmold nach außen (−x)
    translate([xv - sp, ub[1] - st_mb/2 - sp, zc - st_mh/2 - sp]) cube([st_ml + 2*sp, st_mb + 2*sp, st_mh + 2*sp]);                  // Metallteil nach innen
}
module deckel_ein() translate([aus_w, 0, gesamt_h + deckel_t]) rotate([0, 180, 0]) deckel();
// Prüfmodus: pr_teil = Hindernis, pr_sp = Aufmaß, pr_dx = Verschiebung (nur Prüfung)
pr_teil = "wand"; pr_sp = 0; pr_dx = 0; pr_dz = 0;
module pruef_region() {
    if (pr_teil == "wand")   translate([-0.5, -5, 0]) cube([wand + 40, aus_h + 10, gesamt_h + 5]);               // Wand + alles Innere (Unterteil)
    if (pr_teil == "saeule") for (y = trage_y_usb) translate([-9, y - 5, 3]) cube([8.99, 10, 40]);                // Säulen außerhalb der Wand
    if (pr_teil == "lasche") translate([-16, -5, -1]) cube([15.99, aus_h + 10, 20]);                              // Lasche + Rippe außerhalb der Wand
}
if (teil == "pruefung") intersection() { stecker(pr_sp, pr_dx, pr_dz); intersection() { unterteil(); pruef_region(); } }
else if (teil == "pruefung_buchse") intersection() { buchse(); union() { unterteil(); deckel_ein(); } }
else if (teil == "pruefung_deckel") intersection() { stecker(pr_sp, pr_dx, pr_dz); deckel_ein(); }
else if (teil == "passung_usb") { unterteil(); attrappe_pcb(); color("orange") stecker(); }
else if (teil == "unterteil") unterteil();
else if (teil == "deckel") deckel();
else if (teil == "attrappe") attrappe_pcb();
else if (teil == "deckel_montiert") translate([aus_w, 0, gesamt_h + deckel_t]) rotate([0, 180, 0]) deckel();   // Deckel in Einbaulage (von oben lesbar)
else if (teil == "passung") { unterteil(); attrappe_pcb(); }   // Draufsicht: Platine + Bauteile (Nano Fall B, Modul) im Unterteil
else if (teil == "montiert") { unterteil(); translate([aus_w, 0, gesamt_h + deckel_t]) rotate([0, 180, 0]) deckel(); if (attrappe) attrappe_pcb(); }
else { unterteil(); translate([aus_w + 20, 0, 0]) deckel(); }
