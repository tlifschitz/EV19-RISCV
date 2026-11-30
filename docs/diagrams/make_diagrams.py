#!/usr/bin/env python3
"""Generates the README diagrams (light and dark variants) as plain SVG.

    python docs/diagrams/make_diagrams.py

Redrawn in 2026 from the 2019 design: block structure from the VHDL in
hardware/Bloques, SoC contents and addresses from hardware/EV19_SoC.qsys and
VGASubsystem.qsys. The original 2019 draw.io diagrams are kept in docs/design.
Only the standard library is used; output goes to docs/images/diagrams/.
"""
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "images" / "diagrams"

FONT = "-apple-system, 'Segoe UI', Helvetica, Arial, sans-serif"
MONO = "ui-monospace, SFMono-Regular, Consolas, Menlo, monospace"

# One palette, two themes. Stage colours follow the 2019 datapath headers
# (Fetch amber, Decode blue, Execute red, Memory green, Write-back purple).
THEMES = {
    "light": dict(
        text="#1f2328", muted="#59636e", line="#424a53", box="#ffffff",
        faint="#d1d9e0", dim="#8c959f",
        fetch=("#9a6700", "#fff8c5"), decode=("#0969da", "#ddf4ff"),
        execute=("#cf222e", "#ffebe9"), memory=("#1a7f37", "#dafbe1"),
        wb=("#8250df", "#fbefff"), neutral=("#59636e", "#f6f8fa"),
    ),
    "dark": dict(
        text="#e6edf3", muted="#9198a1", line="#b7bdc8", box="#151b23",
        faint="#3d444d", dim="#656c76",
        fetch=("#d29922", "#2e2610"), decode=("#4493f8", "#0c2d55"),
        execute=("#f85149", "#3d1418"), memory=("#3fb950", "#0f2e1a"),
        wb=("#ab7df8", "#2b1d4a"), neutral=("#9198a1", "#212830"),
    ),
}


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


class Svg:
    def __init__(self, w, h, t):
        self.w, self.h, self.t, self.el = w, h, t, []

    # ---- primitives -------------------------------------------------------
    def text(self, x, y, s, size=11, anchor="start", color=None, weight=400,
             mono=False, rotate=None, italic=False):
        tr = f' transform="rotate({rotate} {x} {y})"' if rotate else ""
        it = ' font-style="italic"' if italic else ""
        self.el.append(
            f'<text x="{x}" y="{y}" font-size="{size}" text-anchor="{anchor}" '
            f'font-weight="{weight}" fill="{color or self.t["text"]}" '
            f'font-family="{MONO if mono else FONT}"{tr}{it}>{esc(s)}</text>')

    def rect(self, x, y, w, h, stroke, fill, r=6, sw=1.4, dash=None, opacity=None):
        d = f' stroke-dasharray="{dash}"' if dash else ""
        o = f' opacity="{opacity}"' if opacity is not None else ""
        self.el.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" '
                       f'fill="{fill}" stroke="{stroke}" stroke-width="{sw}"{d}{o}/>')

    def box(self, x, y, w, h, title, sub=None, kind="neutral", sub2=None,
            dash=None, faded=False, title_size=13, mono_sub=False):
        stroke = self.t["dim"] if faded else self.t[kind][0]
        self.rect(x, y, w, h, stroke, self.t["box"], dash=dash)
        lines = 1 + bool(sub) + bool(sub2)
        cy = y + h / 2 - (lines - 1) * 7.5 + 4.5
        self.text(x + w / 2, cy, title, title_size, "middle",
                  self.t["dim"] if faded else self.t["text"], 600)
        if sub:
            self.text(x + w / 2, cy + 15, sub, 10.5, "middle", self.t["muted"],
                      mono=mono_sub)
        if sub2:
            self.text(x + w / 2, cy + 29, sub2, 10.5, "middle", self.t["muted"],
                      mono=mono_sub)

    def band(self, x, y, w, h, kind):
        self.rect(x, y, w, h, "none", self.t[kind][1], r=8, sw=0, opacity=0.55)

    def pill(self, cx, y, label, kind, w=110):
        s, f = self.t[kind]
        self.rect(cx - w / 2, y, w, 24, s, f, r=12, sw=1.2)
        self.text(cx, y + 16.5, label, 12, "middle", s, 700)

    def mux(self, x, y, w, h, kind="neutral", slant=12):
        s = self.t[kind][0]
        pts = f"{x},{y} {x+w},{y+slant} {x+w},{y+h-slant} {x},{y+h}"
        self.el.append(f'<polygon points="{pts}" fill="{self.t["box"]}" '
                       f'stroke="{s}" stroke-width="1.4"/>')

    def bar(self, x, y, h, label):
        self.rect(x, y, 12, h, self.t["neutral"][0], self.t["neutral"][1], r=2, sw=1.2)
        self.text(x + 6, y + h + 14, label, 10, "middle", self.t["muted"], 600)

    def dot(self, x, y, color=None):
        self.el.append(f'<circle cx="{x}" cy="{y}" r="2.8" fill="{color or self.t["line"]}"/>')

    def adder(self, cx, cy, r=12):
        c = self.t["line"]
        self.el.append(f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{self.t["box"]}" '
                       f'stroke="{c}" stroke-width="1.4"/>')
        self.el.append(f'<path d="M{cx-6},{cy} H{cx+6} M{cx},{cy-6} V{cy+6}" '
                       f'stroke="{c}" stroke-width="1.6"/>')

    def wire(self, pts, color=None, arrow=True, dash=None, hops=(), width=1.4):
        """Orthogonal polyline. `hops` are points where this wire jumps over
        another one (only on horizontal segments)."""
        color = color or self.t["line"]
        d = f"M{pts[0][0]},{pts[0][1]}"
        for (x1, y1), (x2, y2) in zip(pts, pts[1:]):
            if y1 == y2:
                hs = sorted((hx for hx, hy in hops if hy == y1 and min(x1, x2) < hx < max(x1, x2)),
                            reverse=x2 < x1)
                for hx in hs:
                    sgn = 1 if x2 > x1 else -1
                    sweep = 1 if x2 > x1 else 0
                    d += f" L{hx - 5*sgn},{y1} A5,5 0 0 {sweep} {hx + 5*sgn},{y1}"
            d += f" L{x2},{y2}"
        dd = f' stroke-dasharray="{dash}"' if dash else ""
        mk = f' marker-end="url(#a{self.marker(color)})"' if arrow else ""
        self.el.append(f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{width}" '
                       f'stroke-linejoin="round"{dd}{mk}/>')

    _markers = None

    def marker(self, color):
        if self._markers is None:
            self._markers = {}
        if color not in self._markers:
            self._markers[color] = len(self._markers)
        return self._markers[color]

    def svg(self, title):
        defs = "".join(
            f'<marker id="a{i}" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" '
            f'markerHeight="7" orient="auto-start-reverse"><path d="M0,0 L10,5 L0,10 z" '
            f'fill="{c}"/></marker>' for c, i in (self._markers or {}).items())
        return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{self.w}" height="{self.h}" '
                f'viewBox="0 0 {self.w} {self.h}" role="img" aria-label="{esc(title)}">'
                f'<title>{esc(title)}</title><defs>{defs}</defs>\n'
                + "\n".join(self.el) + "\n</svg>\n")


# ---------------------------------------------------------------------------
def pipeline(t):
    s = Svg(1090, 525, t)
    L, M = t["line"], t["muted"]
    red = t["execute"][0]

    # stage bands and headers
    stages = [(20, 235, "fetch", "Fetch"), (267, 248, "decode", "Decode"),
              (527, 263, "execute", "Execute"), (802, 128, "memory", "Memory"),
              (942, 138, "wb", "Write-back")]
    for x, w, k, name in stages:
        s.band(x, 112, w, 288, k)
        s.pill(x + w / 2, 10, name, k, 104 if k != "wb" else 112)

    # hazard & forwarding unit, with stall/flush into the pipeline registers
    s.box(250, 44, 675, 38, "Hazard & forwarding unit",
          "stall: load-use, memory wait, multi-cycle divide  ·  flush: mispredicted branch  ·  selects forwarding",
          title_size=12)
    for x in (261, 521):
        s.wire([(x, 82), (x, 118)])

    for x, lab in ((255, "FE/DE"), (515, "DE/EX"), (790, "EX/ME"), (930, "ME/WB")):
        s.bar(x, 118, 274, lab)

    # ---------------- Fetch
    s.box(30, 112, 205, 50, "Branch predictor", "2-bit BHT  ·  tagged BTB", "fetch")
    s.mux(40, 190, 20, 110)
    s.box(90, 222, 56, 46, "PC", kind="fetch")
    s.wire([(60, 245), (90, 245)])
    s.wire([(146, 245), (205, 245), (205, 330), (255, 330)])
    s.wire([(190, 245), (190, 162)], arrow=True)
    s.wire([(190, 245), (190, 465)], hops=())
    s.dot(190, 245); s.dot(190, 330)
    s.adder(120, 330)
    s.wire([(190, 330), (133, 330)])
    s.wire([(120, 362), (120, 343)])
    s.text(120, 374, "4", 11, "middle", M)
    s.wire([(108, 330), (28, 330), (28, 280), (40, 280)])
    s.text(70, 322, "PC + 4", 10, "middle", M)
    s.wire([(51, 162), (51, 178), (30, 178), (30, 210), (40, 210)])
    s.text(57, 185, "predicted target", 10, "start", M)
    s.box(30, 465, 215, 46, "Instruction memory", "on-chip ROM, 20 KiB")
    s.wire([(225, 465), (225, 360), (255, 360)])
    s.text(213, 326, "PC", 10, "middle", M)
    s.text(230, 354, "instr.", 10, "start", M)

    # ---------------- Decode
    s.wire([(267, 360), (285, 360), (285, 140), (295, 140)])
    s.box(295, 120, 72, 40, "Decode", kind="decode", title_size=12)
    s.box(382, 114, 118, 52, "Control store", "45 × 18-bit words", "decode", title_size=12)
    s.wire([(367, 140), (382, 140)])
    s.wire([(500, 140), (515, 140)])
    s.text(441, 178, "control word", 10, "middle", M)
    s.box(310, 186, 120, 80, "Register file", "32 × 32 bit", "decode")
    for y in (200, 220, 290):
        s.wire([(285, y), (310, y)])
        s.dot(285, y)
    s.text(314, 203, "rs1", 9, "start", M); s.text(314, 223, "rs2", 9, "start", M)
    s.box(310, 274, 90, 32, "Immediate", kind="decode", title_size=11)
    s.wire([(430, 205), (515, 205)]); s.text(472, 200, "rs1 data", 10, "middle", M)
    s.wire([(430, 245), (515, 245)]); s.text(472, 240, "rs2 data", 10, "middle", M)
    s.wire([(400, 290), (600, 290)], hops=[(415, 290)])
    s.text(472, 285, "imm", 10, "middle", M)
    s.wire([(267, 330), (630, 330)], hops=[(285, 330), (415, 330)])
    s.text(472, 325, "PC", 10, "middle", M)

    # ---------------- Execute
    s.box(542, 180, 48, 90, "fwd", "mux", "execute", title_size=11)
    s.wire([(527, 205), (542, 205)]); s.wire([(527, 245), (542, 245)])
    s.mux(600, 232, 14, 68, slant=10)
    s.wire([(590, 245), (600, 245)])
    s.wire([(590, 205), (630, 205)])
    s.wire([(614, 266), (630, 266)])
    s.box(630, 180, 80, 110, "ALU", "MUL · DIV", "execute")
    s.wire([(710, 235), (790, 235)])
    s.text(752, 229, "result", 10, "middle", M)
    s.box(630, 305, 92, 44, "Branch", "compare · target", "execute", title_size=12)
    # data memory request leaves from Execute
    s.wire([(745, 235), (745, 465)]); s.dot(745, 235)
    s.text(738, 375, "addr · data", 10, "end", M)
    # mispredict: redirect PC and update predictor
    s.wire([(670, 349), (670, 418), (14, 418), (14, 137), (30, 137)], color=red,
           hops=[(190, 418), (225, 418), (415, 418)])
    s.wire([(14, 245), (40, 245)], color=red); s.dot(14, 245, red)
    s.text(545, 432, "mispredict: redirect PC, update predictor", 10, "middle", red)

    # ---------------- Memory
    s.wire([(802, 235), (930, 235)])
    s.box(815, 262, 95, 50, "Load align", "sign / zero ext.", "memory", title_size=12)
    s.wire([(862, 465), (862, 312)])
    s.wire([(910, 287), (930, 287)])
    s.box(560, 465, 365, 46, "Data memory interface",
          "Avalon-MM: on-chip RAM, SDRAM, peripherals")

    # ---------------- Write-back
    s.mux(965, 215, 18, 92)
    s.wire([(942, 235), (965, 235)]); s.wire([(942, 287), (965, 287)])
    s.wire([(983, 261), (1060, 261), (1060, 444), (415, 444), (415, 266)],
           hops=[(862, 444), (745, 444)])
    s.text(1000, 457, "write-back", 10, "end", M)

    # ---------------- forwarding paths (drawn above the pipeline registers)
    fw = t["execute"][0]
    s.wire([(1010, 261), (1010, 96), (554, 96), (554, 180)], color=fw); s.dot(1010, 261)
    s.wire([(812, 235), (812, 106), (578, 106), (578, 180)], color=fw); s.dot(812, 235)
    s.text(1004, 92, "forward from WB", 10, "end", fw)
    s.text(584, 120, "forward from MEM", 10, "start", fw)
    return s.svg("EV19 5-stage pipeline overview")


# ---------------------------------------------------------------------------
def soc(t):
    s = Svg(1000, 600, t)
    M = t["muted"]

    s.box(370, 14, 260, 64, "EV19 core", "RV32IM, 5-stage pipeline, 50 MHz", "decode")
    s.wire([(440, 78), (440, 132)]); s.text(446, 112, "instruction", 10, "start", M)
    s.wire([(560, 78), (560, 132)]); s.text(566, 112, "data", 10, "start", M)

    s.rect(20, 132, 960, 30, t["neutral"][0], t["neutral"][1], r=6)
    s.text(500, 152, "Avalon-MM interconnect (Platform Designer)", 12, "middle", t["text"], 600)

    # memories (left)
    s.text(30, 192, "Memory & custom IP", 12, "start", t["memory"][0], 700)
    mem = [(206, "ROM", "20 KiB on-chip · 0x0000_0000", None),
           (262, "RAM", "4 KiB on-chip · 0x0200_0000", None),
           (318, "Fractal generator", "custom IP stub · 0x0300_C000", "dash"),
           (374, "SDRAM controller", "32 MiB · 0x0400_0000", None)]
    for y, title, sub, d in mem:
        s.box(40, y, 250, 46, title, sub, "memory", dash="4 3" if d else None)
        s.wire([(30, y + 23), (40, y + 23)], arrow=False)
    s.wire([(30, 162), (30, 397)], arrow=False)
    s.text(173, 449, "frame buffers: 0x0500_0000", 10, "start", M)
    s.wire([(165, 420), (165, 470)])
    s.box(40, 470, 250, 46, "SDRAM chip", "32 MiB, 16-bit, on the DE0-Nano", dash="4 3")

    # peripherals (middle)
    s.text(330, 192, "Peripherals", 12, "start", t["fetch"][0], 700)
    s.wire([(480, 162), (480, 200)])
    s.rect(320, 200, 320, 268, t["fetch"][0], "none", r=8, sw=1.2)
    per = [("LEDs (MyGPIO)", "0x0100_1000"),
           ("Switches", "0x0100_1100"), ("Push buttons", "0x0100_1200"),
           ("PLL", "0x0100_1300"), ("ADC", "0x0100_2000"),
           ("Timer", "0x0100_4000"), ("Perf. counters", "0x0100_5000"),
           ("PS/2 keyboard", "0x0100_6100"), ("JTAG UART", "0x0100_C000")]
    for i, (n, a) in enumerate(per):
        x = 332 + (i % 2) * 152
        y = 212 + (i // 2) * 50
        s.box(x, y, 144, 42, n, a, "fetch", title_size=12, mono_sub=True)

    # video (right)
    s.text(680, 192, "Video", 12, "start", t["wb"][0], 700)
    s.rect(670, 200, 300, 268, t["wb"][0], "none", r=8, sw=1.2)
    vid = [(212, "Pixel buffer DMA", "control 0x0300_A000"),
           (276, "RGB resampler", "RGB565 → 30-bit · 0x0300_B000"),
           (340, "Dual-clock FIFO", "50 MHz → 25 MHz"),
           (404, "VGA controller", "640 × 480")]
    for y, n, sub in vid:
        s.box(682, y, 230, 48, n, sub, "wb", title_size=12)
    for y in (260, 324, 388):
        s.wire([(797, y), (797, y + 16)])
    s.text(803, 270, "Avalon-ST", 9, "start", M)
    s.wire([(940, 236), (912, 236)], arrow=False)
    s.wire([(940, 236), (940, 162)])
    s.text(934, 186, "DMA master: reads the frame buffer", 10, "end", M)
    s.wire([(797, 452), (797, 490)])
    s.box(682, 490, 230, 54, "EV19 VGA board", "resistor DAC, 4 bit/channel",
          sub2="→ VGA monitor", dash="4 3", title_size=12)

    # in the .qsys but disabled (enabled="0"): not generated, not synthesised
    s.box(320, 490, 320, 54, "Disabled in Platform Designer (not synthesised)",
          "system ID, LED PIO, accelerometer, I²C, SPI, UART, mouse",
          faded=True, dash="2 3", title_size=11)
    s.text(500, 580, "Dashed: off-chip or unfinished. Addresses as in hardware/EV19_SoC.qsys "
           "and software/src/HAL/EV19_Peripherals.h.", 10, "middle", M)
    return s.svg("EV19 System on Chip")


# ---------------------------------------------------------------------------
def predictor(t):
    s = Svg(700, 300, t)
    M, red = t["muted"], t["execute"][0]
    s.wire([(10, 150), (60, 150)], arrow=False); s.text(10, 142, "fetch PC", 11, "start", M)
    s.wire([(60, 70), (60, 255)], arrow=False); s.dot(60, 150); s.dot(60, 170)
    s.wire([(60, 70), (180, 70)], hops=[(120, 70)])
    s.wire([(60, 170), (180, 170)], hops=[(120, 170)])
    s.box(180, 40, 190, 62, "Branch history table", "2-bit counters, 4 per line", "fetch",
          title_size=12)
    s.box(180, 135, 190, 80, "Branch target buffer", "128 entries, tagged", "fetch",
          title_size=12)
    # update from Execute
    s.wire([(120, 14), (120, 88), (180, 88)], color=red, dash="5 3")
    s.wire([(120, 88), (120, 196), (180, 196)], color=red, dash="5 3")
    s.text(126, 26, "update from Execute (PC, taken, target)", 10, "start", red)
    # taken AND hit -> select
    gx, gy = 450, 92
    s.el.append(f'<path d="M{gx},{gy} h16 a18,18 0 0 1 0,36 h-16 z" fill="{t["box"]}" '
                f'stroke="{t["line"]}" stroke-width="1.4"/>')
    s.wire([(370, 70), (420, 70), (420, 100), (450, 100)]); s.text(395, 64, "taken", 10, "middle", M)
    s.wire([(370, 155), (420, 155), (420, 120), (450, 120)]); s.text(395, 149, "hit", 10, "middle", M)
    s.mux(560, 150, 22, 100)
    s.wire([(484, 110), (571, 110), (571, 156)])
    s.text(578, 132, "select", 10, "start", M)
    s.wire([(370, 185), (560, 185)]); s.text(465, 179, "predicted target", 10, "middle", M)
    s.adder(300, 255)
    s.wire([(60, 255), (288, 255)])
    s.wire([(300, 290), (300, 267)]); s.text(310, 293, "4", 11, "start", M)
    s.wire([(312, 255), (530, 255), (530, 225), (560, 225)]); s.text(420, 249, "PC + 4", 10, "middle", M)
    s.wire([(582, 200), (680, 200)]); s.text(631, 194, "next PC", 11, "middle", M)
    return s.svg("EV19 branch prediction unit")


# ---------------------------------------------------------------------------
# Behind the scenes: milestones from the team's chat and the file timestamps of
# the original archive (see the README). (month/day, time, title, detail,
# (quote, English translation), kind); kind: day, night (22:00-06:00) or key.
TIMELINE_2019 = [
    ("Apr 19", None, "RV32I chosen", "over RV32E", ("“la I es más estándar”", "the I is more standard"), "day"),
    ("Apr 20", "23:33", "First prototype", "adds two registers, then runs pipelined",
     ("Santi: “Ya es todo un micro, crecen rápido”",
      "it's a whole micro now, they grow up so fast"), "night"),
    ("May 23", "05:42", "First pipeline blocks", "simulated, saved at dawn", None, "night"),
    ("May 25", "23:00", "Simulation guide", "Como simular.doc", None, "night"),
    ("May 26", "22:07", "First run on the FPGA", None, None, "night"),
    ("May 28", "21:55", "First image on a VGA monitor", None, ("Seba: “Habemus vga”", "we have VGA"), "day"),
    ("May 31", "02:41", "Forwarding & hazard unit", "and its testbench", None, "night"),
    ("Jun 1", "17:34", "First program on the board", None,
     ("Tobi: “Anoten 1ro de junio como el día que nació”",
      "write down June 1st as the day it was born"), "key"),
    ("Jun 3", "02:33", "Three PCBs", "drawn in Altium", None, "night"),
    ("Jun 4", "06:33", "Mid-term presentation", "after an all-nighter", None, "night"),
    ("Jun 23", "01:04", "50 MHz", "predictor fixed, pipelined divider",
     ("Maxi: “va joya a 50mhz”", "runs great at 50 MHz"), "night"),
    ("Jul 2", "03:14", "Final delivery", "report finished; graded 11 out of 10", None, "key"),
    ("Jul 8", "01:18", "Mandelbrot works", "on the board", None, "night"),
    ("Jul 10", "02:25", "Fair poster", None, None, "night"),
    ("Jul 19", None, "ITBA electronics fair", "Festo prize", None, "key"),
]
TIMELINE_2026 = ("Nov 29", None, "Revived",
                 "back on the board: CoreMark 0.90/MHz, 35/39 arch tests",
                 None, "revival")
MONTHS = {"Apr": "April", "May": "May", "Jun": "June", "Jul": "July", "Nov": "November"}


def timeline(t):
    W, row = 1000, 64
    cx = W / 2
    col = {"day": t["decode"][0], "night": t["wb"][0], "key": t["fetch"][0],
           "revival": t["memory"][0]}
    fill = {"key": t["fetch"][1], "revival": t["memory"][1]}
    months = []
    for e in TIMELINE_2019:
        m = e[0].split()[0]
        if m not in months:
            months.append(m)
    s = Svg(W, 0, t)

    def moon(x, y, r, c):
        s.el.append(f'<path d="M{x},{y-r} A{r},{r} 0 1 0 {x},{y+r} '
                    f'A{r*0.72:.1f},{r} 0 1 1 {x},{y-r} Z" fill="{c}"/>')

    def mark(x, y, kind):
        c = col[kind]
        if kind in fill:
            s.el.append(f'<circle cx="{x}" cy="{y}" r="8" fill="{fill[kind]}" stroke="{c}" '
                        f'stroke-width="2"/>')
            s.el.append(f'<circle cx="{x}" cy="{y}" r="3.5" fill="{c}"/>')
        else:
            s.el.append(f'<circle cx="{x}" cy="{y}" r="6" fill="{t["box"]}" stroke="{c}" '
                        f'stroke-width="2"/>')
            if kind == "night":
                moon(x, y, 3.6, c)

    def event(y, e, side):
        day, tm, title, detail, quote, kind = e
        mark(cx, y, kind)
        x, a = (cx - 24, "end") if side == 0 else (cx + 24, "start")
        s.text(x, y - 4, title, 16, a, t["text"], 600)
        when = day + (f" · {tm}" if tm else "")
        s.text(x, y + 15, when + (f"  ·  {detail}" if detail else ""), 13.5, a, t["muted"])
        if quote:
            s.text(x, y + 33, quote[0], 13.5, a, col[kind], italic=True)
            s.text(x, y + 50, f"“{quote[1]}”", 12.5, a, t["muted"])
        return 36 if quote else 0

    y, cur, side = 22, None, 0
    for e in TIMELINE_2019:
        m = e[0].split()[0]
        if m != cur:
            y += 12 if cur else 0
            cur = m
            s.pill(cx, y, f"{MONTHS[m]} 2019", "neutral", w=116)
            y += 44
        y += row / 2
        extra = event(y, e, side)
        side ^= 1
        y += row / 2 + extra
    # the seven-year gap: break the spine with a zigzag
    zz = y + 8
    s.el.append(f'<path d="M{cx},{zz} l-7,6 l14,8 l-14,8 l7,6" fill="none" '
                f'stroke="{t["faint"]}" stroke-width="3" stroke-linejoin="round"/>')
    s.text(cx + 20, zz + 22, "seven years later", 13.5, "start", t["muted"], italic=True)
    y = zz + 36 + 10
    s.pill(cx, y, "2026", "memory", w=116)
    top2 = y
    y += 44 + row / 2
    event(y, TIMELINE_2026, 1)
    end = y + 14
    # spines drawn first so markers sit on top
    s.el.insert(0, f'<line x1="{cx}" y1="{top2}" x2="{cx}" y2="{end}" stroke="{t["faint"]}" '
                   f'stroke-width="3"/>')
    s.el.insert(0, f'<line x1="{cx}" y1="14" x2="{cx}" y2="{zz}" stroke="{t["faint"]}" '
                   f'stroke-width="3"/>')
    # legend; the height follows the layout
    s.h = end + 56
    lx, ly = cx - 300, s.h - 18
    for kind, lab in (("day", "milestone"), ("night", "between 22:00 and 06:00"),
                      ("key", "key moment")):
        mark(lx, ly, kind)
        s.text(lx + 14, ly + 5, lab, 13, "start", t["muted"])
        lx += 44 + len(lab) * 7.2
    return s.svg("EV19 timeline: 2019 milestones and the 2026 revival")


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for name, fn in (("pipeline", pipeline), ("soc", soc), ("branch-predictor", predictor),
                     ("timeline", timeline)):
        for theme, t in THEMES.items():
            (OUT / f"{name}-{theme}.svg").write_text(fn(t), encoding="utf-8", newline="\n")
            print("wrote", OUT / f"{name}-{theme}.svg")


if __name__ == "__main__":
    main()
