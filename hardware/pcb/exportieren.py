"""Fertigungsdaten aus betty-wandler.kicad_pcb erzeugen (KiCad 9: kicad-cli) → fertigung/
   Gerber-JLCPCB.zip (Gerber + Bohrdateien + Job), CPL-JLCPCB.csv; prüft BOM-JLCPCB.csv (von Hand gepflegt) gegen die Platine.
Ablauf: python3 platine.py → python3 fuellen.py betty-wandler.kicad_pcb → kicad-cli pcb drc … → python3 exportieren.py
"""
import csv, glob, os, shutil, subprocess, sys, tempfile, zipfile

HIER = os.path.dirname(os.path.abspath(__file__))
PCB = os.path.join(HIER, "betty-wandler.kicad_pcb")
OUT = os.path.join(HIER, "fertigung")
LAYER = "F.Cu,B.Cu,F.Paste,B.Paste,F.Silkscreen,B.Silkscreen,F.Mask,B.Mask,Edge.Cuts"


def cli(*a):
    subprocess.run(["kicad-cli", *a], check=True, stdout=subprocess.DEVNULL)


with tempfile.TemporaryDirectory() as tmp:
    g = os.path.join(tmp, "gerber"); os.makedirs(g)
    cli("pcb", "export", "gerbers", "--layers", LAYER, "-o", g + "/", PCB)
    cli("pcb", "export", "drill", "--format", "excellon", "--excellon-separate-th", "--excellon-units", "mm", "-o", g + "/", PCB)
    z = os.path.join(OUT, "Gerber-JLCPCB.zip")
    with zipfile.ZipFile(z, "w", zipfile.ZIP_DEFLATED) as zf:
        for f in sorted(glob.glob(g + "/*")):
            zf.write(f, os.path.basename(f))
    pos = os.path.join(tmp, "pos.csv")
    cli("pcb", "export", "pos", "--format", "csv", "--units", "mm", "--side", "front", "-o", pos, PCB)
    rows = list(csv.DictReader(open(pos)))
    refs = set()
    with open(os.path.join(OUT, "CPL-JLCPCB.csv"), "w", newline="") as fh:
        w = csv.writer(fh, lineterminator="\n")
        w.writerow(["Designator", "Mid X", "Mid Y", "Layer", "Rotation"])
        for r in rows:
            ref = r["Ref"]
            if ref.startswith("H"):        # Befestigungslöcher
                continue
            refs.add(ref)
            w.writerow([ref, "%.3fmm" % float(r["PosX"]), "%.3fmm" % float(r["PosY"]), "Top", "%g" % float(r["Rot"])])

bom = set()
for r in csv.DictReader(open(os.path.join(OUT, "BOM-JLCPCB.csv"))):
    bom.update(x.strip() for x in r["Designator"].split(","))
print("Gerber-ZIP:", z, "| CPL-Zeilen:", len(refs))
if bom != refs:
    print("BOM ≠ Platine: nur BOM:", sorted(bom - refs), "nur Platine:", sorted(refs - bom)); sys.exit(1)
print("BOM und CPL enthalten dieselben", len(bom), "Bauteile")
