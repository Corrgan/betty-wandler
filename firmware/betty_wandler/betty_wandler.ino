/*
  Betty-Wandler v1 – ein Arduino Nano für Tankanzeige + Öltemperatur/TOG (ArduinoTog) im VW T3 Syncro
  mit Audi-A6-C5-Kombi. Platine „Betty-Wandler v1“ (22.11.2026).

  Tank:  T3-Tankgeber an Klemme GEBER (gegen Masse, 150 Ω Pull-up auf der Platine) → A2.
         Ausgang: 8 Widerstände in Reihe (2,0 … 120 Ω), je per PhotoMOS-Relais überbrückt → Kombi sieht ≈ 4,2 … 375 Ω
         (Minimum = 5 × R_ON + 3 × R_ON_B, nicht 0 Ω; „ohm 0“ ergibt 4,2 Ω). Größte Stufenlücke im Bereich 65 … 280 Ω: 3,95 Ω.
         Ausfallverhalten: K1–K3 (120/130/62 Ω) sind Öffner (stromlos ZU), K4–K8 Schließer. Stromlos (12 V/5 V weg, Nano fehlt,
         Reset, Bootloader) liegen ≈ 65,5 Ω am Ausgang = „leer“. Geber offen oder kurzgeschlossen → fest 65 Ω.
         NICHT abgedeckt: hängender Nano mit gehaltenen Pins (letzter Wert bleibt, kein Watchdog), lose Ausgangsklemme/Draht,
         fehlende Masse.
         Umrechnung Geber-Ω → Kombi-Ω über eine Kalibriertabelle im EEPROM (per USB einmessen, s. u.).
  Öl:    Fühler an Klemme OEL (1 kΩ Pull-up) → A1, Schwellen + Pulsmuster unverändert aus ArduinoTog
         (arduino_tog_new.ino), aber ohne delay(): läuft nicht blockierend neben der Tankanzeige.
  TOG:   Nano-Pin D6 → 1 kΩ → Klemme TOG (direkt wie bisher; D5/D6 sind Arduino-Pins, keine Platinen-Bauteile).
  ABS:   Nano-Pin D5 → MOSFET → Klemme ABS. Der MOSFET zieht die Leitung nach Masse, wenn D5 HIGH ist
         (bisher war D5 selbst LOW = Leitung an Masse; gleiche Wirkung, aber das Kombi kann den Pin nicht mehr beschädigen).

  USB-Befehle (Serieller Monitor, 115200 Baud, Zeilenende „Neue Zeile“):
    hilfe            Übersicht
    status           Geber-Ω, Kombi-Ω, Öl-Rohwert/Stufe
    ohm <wert>       Kombi-Ausgang fest auf <wert> Ω (Kalibrieren: welcher Wert zeigt leer/¼/½/¾/voll?)
    auto             zurück in den Normalbetrieb (Tabelle)
    neu              Tabelle leeren (vor dem Neu-Einmessen)
    hier <kombi>     Punkt mit dem AKTUELL gemessenen Geber-Ω und <kombi> Ω anhängen (bequem beim Tanken; max. 8, Reihenfolge egal –
                     die Tabelle wird nach Geber-Ω sortiert)
    punkt <i> <geber> <kombi>   vorhandenen Punkt i überschreiben (i < Punktzahl) oder genau einen neuen anhängen (i = Punktzahl)
    tabelle          Tabelle anzeigen     speichern   Tabelle ins EEPROM
    Zahlen mit Punkt oder Komma, werden geprüft (Fehlermeldung bei Unsinn); Zeilen > 47 Zeichen werden verworfen (nicht gekürzt).
    Ohne „neu“ vorher gilt die Platzhalter-/gespeicherte Tabelle weiter: „hier“ hängt dann an die alten Punkte an.
*/
#include <EEPROM.h>
#include <math.h>
#include <stddef.h>

// ---------------- Pins ----------------
const uint8_t PIN_TOG = 6, PIN_ABS = 5;
const uint8_t PIN_OEL = A1, PIN_GEBER = A2;
const uint8_t RELAIS[8] = {2, 3, 4, 7, 8, 9, 10, 11};                 // überbrücken RC8..RC1
const uint8_t OEFFNER = 0xE0;        // Bit 5..7 = D9, D10, D11 (K3, K2, K1: GAQY412S, Öffner): Pin HIGH = Relais OFFEN
// 120 Ω statt 270 Ω: sonst Lücke 255…272 Ω (270 > Summe der übrigen 255,1 Ω); jetzt größte Lücke im Bereich 65…280 Ω = 3,95 Ω
const float   R_KETTE[8] = {2.0, 3.9, 8.2, 16.0, 33.0, 62.0, 130.0, 120.0}; // Ω, zu RELAIS[i]; Summe 375,1 Ω
const float   R_ON = 0.35;           // Schließer K4–K8, AQY212GS (Datenblatt: typ. 0,34 Ω, max. 0,7 Ω; nach dem Aufbau ggf. nachmessen)
const float   R_ON_B = 0.8;          // Öffner K1–K3, GAQY412S (Datenblatt: typ. 0,8 Ω, max. 1,5 Ω)
const float   R_PULLUP_GEBER = 150.0;
const float   HYSTERESE = 1.0;       // Ω: im Normalbetrieb nur umschalten, wenn die neue Stufe um mehr als das besser trifft (kein Flattern/Zwischenwerte)
const float   GEBER_KURZ = 20.0;     // Ω: darunter Kurzschluss (der Geber liefert 36 … 170 Ω)
const float   OHM_FEHLER = 65.0;     // Ω am Ausgang bei Geberfehler = „leer“, unabhängig von der Tabelle
const uint8_t FEHLER_N = 5;          // Geberfehler erst nach so vielen Messungen in Folge (≈ 1,7 s) übernehmen

// ---------------- Öl / TOG (aus ArduinoTog, unverändert) ----------------
const int ANALOG_VALUES[] = {983, 939, 915, 889, 863, 839, 815, 782, 755, 726, 700, 663, 645, 621, 583, 502, 473, 449, 414, 384, 359, 332, 0};
const unsigned int LOW_US[]  = {23000, 26250, 27000, 28000, 28500, 29250, 30250, 31000, 31750, 32500, 33250, 34000, 35000, 35750, 36750, 37500, 38250, 39250, 40000, 41000, 41750, 42750, 44500};
const unsigned int HIGH_US[] = {24000, 27000, 27750, 28250, 29250, 30000, 30750, 31500, 32500, 33250, 34000, 35000, 35750, 36750, 37500, 38250, 39250, 40000, 40750, 41750, 42750, 43500, 45250};
const uint8_t NUM_LEVELS = sizeof(ANALOG_VALUES) / sizeof(ANALOG_VALUES[0]);

// ---------------- Kalibriertabelle (EEPROM) ----------------
struct Tabelle { uint16_t magic; uint8_t n; float geber[8]; float kombi[8]; uint16_t crc; };
const uint16_t MAGIC = 0xB378;       // 0xB377 = alte Tabelle ohne Prüfsumme (wird verworfen)
const uint16_t MAGIC_ALT = 0xB377;
Tabelle tab;
// Startwert bis zum Einmessen (Forenwerte, vom Halter bestätigt 21.12.2026):
// T3-Geber 36 Ω voll / 65 Ω halb / 170 Ω leer → A6-C5-Kombi 280 Ω voll / 160 Ω halb / 65 Ω leer (Richtung umgekehrt)
void tabelleStandard() {
  tab.magic = MAGIC; tab.n = 3;
  tab.geber[0] = 36;  tab.kombi[0] = 280;
  tab.geber[1] = 65;  tab.kombi[1] = 160;
  tab.geber[2] = 170; tab.kombi[2] = 65;
}
uint16_t crcTabelle() {                 // CRC-16/CCITT über alles vor dem crc-Feld
  uint16_t c = 0xFFFF; const uint8_t *p = (const uint8_t *)&tab;
  for (size_t i = 0; i < offsetof(Tabelle, crc); i++) {
    c ^= (uint16_t)p[i] << 8;
    for (uint8_t b = 0; b < 8; b++) c = (c & 0x8000) ? (c << 1) ^ 0x1021 : (c << 1);
  }
  return c;
}
bool zahlOk(float v) { return !isnan(v) && !isinf(v); }
// gültig: Magic, CRC, n ≤ 8, alle Werte endlich, Geber-Ω aufsteigend (gleiche Werte ok, interpol fängt sie ab)
bool tabelleGueltig() {
  if (tab.magic != MAGIC || tab.n > 8 || tab.crc != crcTabelle()) return false;
  for (uint8_t i = 0; i < tab.n; i++) {
    if (!zahlOk(tab.geber[i]) || !zahlOk(tab.kombi[i])) return false;
    if (i && tab.geber[i] < tab.geber[i - 1]) return false;
  }
  return true;
}

// ---------------- Zustand ----------------
float geberOhm = 0, kombiSoll = 0, kombiIst = 0;
float geberGlatt = -1;               // geglätteter Geber-Ω, −1 = noch keine gültige Messung
int oelRoh = 0; uint8_t oelStufe = NUM_LEVELS - 1;
bool festModus = false; float festOhm = 0;
uint8_t aktiveMaske = OEFFNER;       // Bit = Widerstand überbrückt; nach setup() (alle Pins LOW) sind nur die Öffner zu
bool geberFehler = false;            // offen oder kurz; erst nach FEHLER_N fehlerhaften Messungen in Folge wahr
bool geberKurz = false;              // Art des bestätigten Fehlers
uint8_t fehlerZaehler = 0;

// ---------------- Hilfen ----------------
float leseGeberOhm() {
  long s = 0;
  for (uint8_t i = 0; i < 16; i++) s += analogRead(PIN_GEBER);
  float u = s / 16.0;                                   // 0 … 1023
  if (u >= 1022) return 9999;                           // Geber offen
  return R_PULLUP_GEBER * u / (1023.0 - u);
}

float interpol(float g) {
  if (tab.n == 0) return g;
  if (g <= tab.geber[0]) return tab.kombi[0];
  for (uint8_t i = 1; i < tab.n; i++)
    if (g <= tab.geber[i])
      return tab.kombi[i-1] + (tab.kombi[i] - tab.kombi[i-1]) * (g - tab.geber[i-1]) / (tab.geber[i] - tab.geber[i-1]);
  return tab.kombi[tab.n - 1];
}

// Beste Relais-Kombination für den Zielwiderstand (Bit gesetzt = Relais zu = Widerstand überbrückt)
float ohmVonMaske(uint8_t m) {
  float r = 0;
  for (uint8_t i = 0; i < 8; i++) r += (m & (1 << i)) ? ((OEFFNER & (1 << i)) ? R_ON_B : R_ON) : R_KETTE[i];
  return r;
}
// Relais i schließen (überbrücken) oder öffnen; beim Öffner ist die LED genau dann an, wenn er offen sein soll
void schalte(uint8_t i, bool zu) {
  bool oeffner = OEFFNER & (1 << i);
  digitalWrite(RELAIS[i], (zu != oeffner) ? HIGH : LOW);
}
void setzeAusgang(float ziel, float hyst) {
  uint8_t best = 0; float bestFehler = 1e9;
  for (uint16_t m = 0; m < 256; m++) {
    float f = fabs(ohmVonMaske(m) - ziel);
    if (f < bestFehler) { bestFehler = f; best = m; }
  }
  // Hysterese: bleibt die aktuelle Stufe höchstens hyst Ω schlechter als die beste, nicht umschalten
  if (fabs(ohmVonMaske(aktiveMaske) - ziel) - bestFehler <= hyst) best = aktiveMaske;
  if (best != aktiveMaske) {
    // erst überbrücken, dann öffnen → dazwischen kein höherer Widerstand (= Sprung Richtung „voll“)
    for (uint8_t i = 0; i < 8; i++) if (best & (1 << i)) schalte(i, true);
    for (uint8_t i = 0; i < 8; i++) if (!(best & (1 << i))) schalte(i, false);
    aktiveMaske = best;
  }
  kombiIst = ohmVonMaske(best);
}

// ---------------- TOG nicht blockierend ----------------
// Phasen: 20 ms HIGH, LOW_US LOW, HIGH_US HIGH, dann 250 ms Pause (wie im Original)
uint8_t togPhase = 0; unsigned long togStart = 0, togDauer = 0;
void togSchritt() {
  unsigned long jetzt = micros();
  if (jetzt - togStart < togDauer) return;
  togStart = jetzt;
  switch (togPhase) {
    case 0: digitalWrite(PIN_TOG, HIGH); togDauer = 20000UL;                 togPhase = 1; break;
    case 1: digitalWrite(PIN_TOG, LOW);  togDauer = LOW_US[oelStufe];        togPhase = 2; break;
    case 2: digitalWrite(PIN_TOG, HIGH); togDauer = HIGH_US[oelStufe];       togPhase = 3; break;
    default: digitalWrite(PIN_TOG, LOW); togDauer = 250000UL;                togPhase = 0; break;
  }
}

void leseOel() {
  long s = 0;
  for (uint8_t i = 0; i < 8; i++) s += analogRead(PIN_OEL);
  oelRoh = s / 8;
  uint8_t st = NUM_LEVELS - 1;
  for (uint8_t i = 0; i < NUM_LEVELS; i++) if (oelRoh >= ANALOG_VALUES[i]) { st = i; break; }
  if (togPhase == 0) oelStufe = st;   // Stufe nur zwischen zwei Pulsfolgen wechseln
}

// ---------------- Seriell ----------------
char zeile[48]; uint8_t zl = 0; bool zuLang = false;
// Zahl mit Punkt oder Komma, Bereich lo..hi, sonst false (Fehlermeldung macht der Aufrufer)
bool leseZahl(const char *t, float lo, float hi, float &out) {
  if (!t) return false;
  char buf[16]; uint8_t n = 0;
  for (; t[n] && n < sizeof(buf) - 1; n++) buf[n] = (t[n] == ',') ? '.' : t[n];
  if (t[n]) return false;                       // zu lang
  buf[n] = 0;
  char *ende; double v = strtod(buf, &ende);
  if (ende == buf || *ende || !zahlOk((float)v) || v < lo || v > hi) return false;
  out = (float)v; return true;
}
void zahlFehler(const __FlashStringHelper *was) { Serial.print(F("Fehler: ")); Serial.print(was); Serial.println(F(" ungueltig (Zahl, Punkt oder Komma)")); }
void hilfe() {
  Serial.println(F("Befehle: status | ohm <w> | auto | neu | hier <kombi> | punkt <i> <geber> <kombi> | tabelle | speichern"));
}
void zeigeTabelle() {
  Serial.print(F("Tabelle (")); Serial.print(tab.n); Serial.println(F(" Punkte): Geber-Ohm -> Kombi-Ohm"));
  for (uint8_t i = 0; i < tab.n; i++) { Serial.print(i); Serial.print(F(": ")); Serial.print(tab.geber[i]); Serial.print(F(" -> ")); Serial.println(tab.kombi[i]); }
}
void sortiere() {
  for (uint8_t a = 0; a < tab.n; a++) for (uint8_t b = a + 1; b < tab.n; b++)
    if (tab.geber[b] < tab.geber[a]) { float t = tab.geber[a]; tab.geber[a] = tab.geber[b]; tab.geber[b] = t;
                                       t = tab.kombi[a]; tab.kombi[a] = tab.kombi[b]; tab.kombi[b] = t; }
}
// Keine Lücken: i muss ein vorhandener Punkt (überschreiben) oder genau tab.n (anhängen) sein. Index = Zeile VOR dem Sortieren.
void setzePunkt(int i, float g, float k) {
  if (i < 0 || i > tab.n || i > 7) { Serial.print(F("i muss 0..")); Serial.print(min((int)tab.n, 7)); Serial.println(F(" sein (keine Luecken)")); return; }
  tab.geber[i] = g; tab.kombi[i] = k; if (i == tab.n) tab.n = i + 1;
  sortiere(); zeigeTabelle();
}
void befehl(char *c) {
  char *cmd = strtok(c, " ");
  if (!cmd) return;
  if (!strcmp(cmd, "status")) {
    Serial.print(F("Geber ")); Serial.print(geberOhm); Serial.print(F(" Ohm -> Kombi soll ")); Serial.print(kombiSoll);
    Serial.print(F(" / ist ")); Serial.print(kombiIst); Serial.print(F(" Ohm (Maske 0x")); Serial.print(aktiveMaske, HEX);
    Serial.print(F(")  Oel roh ")); Serial.print(oelRoh); Serial.print(F(" Stufe ")); Serial.print(oelStufe);
    Serial.println(festModus ? F("  [FEST]") : F(""));
    if (geberFehler) Serial.println(geberKurz ? F("!! Geber-Kurzschluss nach Masse (wird als leer angezeigt)")
                                              : F("!! Geber offen/Leitungsbruch (wird als leer angezeigt)"));
    else if (fehlerZaehler) Serial.println(F("(Geber meldet Fehler - noch nicht lange genug, letzter gueltiger Wert bleibt)"));
  } else if (!strcmp(cmd, "ohm")) {
    char *w = strtok(NULL, " "); float v;
    if (!w) hilfe();
    else if (!leseZahl(w, 0, 600, v)) { zahlFehler(F("ohm-Wert (0..600)")); }
    else { festOhm = v; festModus = true; Serial.print(F("fest auf ")); Serial.println(festOhm); }
  } else if (!strcmp(cmd, "auto")) { festModus = false; Serial.println(F("Normalbetrieb"));
  } else if (!strcmp(cmd, "punkt")) {
    char *a = strtok(NULL, " "), *b = strtok(NULL, " "), *d = strtok(NULL, " ");
    float g, k, iz;
    if (!a || !b || !d) hilfe();
    else if (!leseZahl(a, 0, 7, iz) || iz != (int)iz) zahlFehler(F("Index i (0..7, ganze Zahl)"));
    else if (!leseZahl(b, 0, 1000, g)) zahlFehler(F("Geber-Ohm (0..1000)"));
    else if (!leseZahl(d, 0, 600, k)) zahlFehler(F("Kombi-Ohm (0..600)"));
    else setzePunkt((int)iz, g, k);
  } else if (!strcmp(cmd, "hier")) {
    char *d = strtok(NULL, " "); float k;
    if (!d) hilfe();
    else if (!leseZahl(d, 0, 600, k)) zahlFehler(F("Kombi-Ohm (0..600)"));
    else if (tab.n >= 8) Serial.println(F("Tabelle voll (8 Punkte) - erst \"neu\" oder \"punkt <i> ...\""));
    else if (geberFehler || geberGlatt < 0 || geberOhm < GEBER_KURZ || geberOhm > 1000) Serial.println(F("Fehler: kein gueltiger Geber-Wert (offen, Kurzschluss oder noch keine Messung) - nichts gespeichert"));
    else {
      float roh = leseGeberOhm();
      if (roh < 1000 && fabs(roh - geberOhm) > 2.0) { Serial.print(F("Hinweis: Rohwert ")); Serial.print(roh); Serial.println(F(" Ohm weicht vom geglaetteten ab - evtl. noch ~30 s warten und wiederholen")); }
      setzePunkt(tab.n, geberOhm, k);
    }
  } else if (!strcmp(cmd, "neu")) { tab.n = 0; Serial.println(F("Tabelle leer - jetzt \"hier <kombi>\" je Fuellstand, dann \"speichern\" (ohne Punkte gilt 1:1)"));
  } else if (!strcmp(cmd, "tabelle")) { zeigeTabelle();
  } else if (!strcmp(cmd, "speichern")) { tab.crc = crcTabelle(); EEPROM.put(0, tab); Serial.println(F("gespeichert"));
  } else hilfe();
}
void leseSeriell() {
  while (Serial.available()) {
    char ch = Serial.read();
    if (ch == '\n' || ch == '\r') {
      if (zuLang) Serial.println(F("Fehler: Zeile zu lang (max. 47 Zeichen) - verworfen"));
      else if (zl) { zeile[zl] = 0; befehl(zeile); }
      zl = 0; zuLang = false;
    }
    else if (zl < sizeof(zeile) - 1) zeile[zl++] = ch;
    else zuLang = true;
  }
}

// ---------------- Setup / Loop ----------------
void setup() {
  pinMode(PIN_TOG, OUTPUT); digitalWrite(PIN_TOG, LOW);
  pinMode(PIN_ABS, OUTPUT); digitalWrite(PIN_ABS, HIGH);       // MOSFET an → ABS-Leitung an Masse (wie bisher D5 LOW)
  for (uint8_t i = 0; i < 8; i++) { pinMode(RELAIS[i], OUTPUT); digitalWrite(RELAIS[i], LOW); }   // wie stromlos ≈ 65,5 Ω
  Serial.begin(115200);
  EEPROM.get(0, tab);
  Serial.println(F("Betty-Wandler v1"));
  if (!tabelleGueltig()) {
    Serial.println(tab.magic == MAGIC_ALT ? F("Hinweis: alte Tabelle ohne Pruefsumme verworfen - Standardtabelle, bitte neu einmessen und speichern")
                                          : F("Hinweis: keine gueltige Tabelle im EEPROM - Standardtabelle (neu einmessen und speichern)"));
    tabelleStandard();
  }
  hilfe();
}

unsigned long tLetzt = 0;
// Messen/Rechnen nur in der 250-ms-Pause zwischen zwei TOG-Pulsfolgen (togPhase 0 = Pause läuft) und nur,
// wenn noch genug Pause übrig ist – sonst würden analogRead und die Relais-Suche die µs-genauen Pulse verzögern.
bool pauseFrei() { return togPhase == 0 && (micros() - togStart) < togDauer - 30000UL; }
void loop() {
  togSchritt();
  if (!pauseFrei()) return;
  leseSeriell();
  if (millis() - tLetzt >= 200) {           // frühestens alle 200 ms – da nur in der TOG-Pause gemessen wird, real ca. alle 330–360 ms (≈ 3 Messungen/s)
    tLetzt = millis();
    leseOel();
    float g = leseGeberOhm();
    bool neuBerechnen = true;
    bool offen = g >= 1000, kurz = g < GEBER_KURZ;
    if (offen || kurz) {                      // Fehler erst nach FEHLER_N Messungen in Folge übernehmen, bis dahin letzten gültigen Wert halten; nie in den Mittelwert
      if (fehlerZaehler < 255) fehlerZaehler++;
      if (fehlerZaehler >= FEHLER_N) { geberFehler = true; geberKurz = kurz; geberOhm = g; }
      else neuBerechnen = festModus;          // noch nicht bestätigt: letzten Wert/Ausgang halten („ohm <wert>“ gilt trotzdem)
    } else {
      // Gleitender Mittelwert gegen Schwappen im Tank: Faktor 0,035 bei ≈ 0,35 s Messabstand → Zeitkonstante ≈ 10 s
      // Filter neu setzen beim Start und beim Übergang Fehler → gültig
      geberGlatt = (geberGlatt < 0 || geberFehler) ? g : geberGlatt + (g - geberGlatt) * 0.035;
      geberOhm = geberGlatt; geberFehler = false; fehlerZaehler = 0;
    }
    if (neuBerechnen) {
      kombiSoll = festModus ? festOhm : (geberFehler ? OHM_FEHLER : interpol(geberOhm));
      setzeAusgang(kombiSoll, festModus ? 0.0 : HYSTERESE);
    }
  }
}
