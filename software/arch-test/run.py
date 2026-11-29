#!/usr/bin/env python3
"""Runs the RISC-V architectural tests (riscv-arch-test 2.7.4, RV32I + RV32M)
on the EV19 core on the DE0-Nano and compares the signatures with the
reference signatures shipped with that release.

    python run.py fetch     clone riscv-arch-test 2.7.4 (pinned commit)
    python run.py build     assemble every test into ROM/RAM images
    python run.py idle      load the idle image; then press KEY0 once
    python run.py run       run all tests (core must be idle), write report

The tests are loaded over JTAG with the In-System Memory Content Editor and
the core is not reset between tests (see runner.S and run.tcl).
"""
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
SUITE = HERE / "riscv-arch-test"
BUILD = HERE / "build"
URL = "https://github.com/riscv-non-isa/riscv-arch-test.git"
TAG, COMMIT = "2.7.4", "96e3589a867955e94c95ba098822da54d3ae39c0"
ROM_WORDS, RAM_WORDS = 5120, 1024
RAM_BASE = 0x02000000

# Tests that are expected to stall the core go last (a stall ends the run).
LAST = ["fence-01", "lhu-align-01"]


def toolchain():
    mk = REPO / ".toolchain" / "toolchain.mk"
    cross = "riscv-none-embed-"
    if mk.exists():
        m = re.search(r"^CROSS := (.*)$", mk.read_text(), re.M)
        if m:
            cross = m.group(1).strip()
    return cross


def quartus_bin():
    for c in (os.environ.get("QUARTUS_ROOTDIR"), "C:/intelFPGA_lite/18.1/quartus",
              "/opt/intelFPGA_lite/18.1/quartus", str(Path.home() / "intelFPGA_lite/18.1/quartus")):
        if c and Path(c).is_dir():
            b = Path(c) / ("bin64" if os.name == "nt" else "bin")
            return b
    sys.exit("Quartus 18.1 not found; set QUARTUS_ROOTDIR")


def fetch():
    if not SUITE.exists():
        subprocess.check_call(["git", "-c", "advice.detachedHead=false", "clone", "-q", "--depth", "1", "--branch", TAG,
                               "--filter=blob:none", "--sparse", URL, str(SUITE)])
        subprocess.check_call(["git", "-C", str(SUITE), "sparse-checkout", "set",
                               "riscv-test-suite/env", "riscv-test-suite/rv32i_m/I",
                               "riscv-test-suite/rv32i_m/M"])
    head = subprocess.check_output(["git", "-C", str(SUITE), "rev-parse", "HEAD"], text=True).strip()
    if head != COMMIT:
        sys.exit(f"riscv-arch-test is at {head}, expected {COMMIT} ({TAG})")


def tests():
    out = []
    for ext in ("I", "M"):
        for s in sorted((SUITE / "riscv-test-suite/rv32i_m" / ext / "src").glob("*.S")):
            out.append((ext, s.stem, s))
    out.sort(key=lambda t: (t[1] in LAST, LAST.index(t[1]) if t[1] in LAST else 0))
    return out


def elf2mif(elf, mif, section, base, depth):
    subprocess.check_call([sys.executable, str(REPO / "tools/elf2mif.py"), str(elf), str(mif),
                           "--sections", section, "--base", hex(base), "--depth", str(depth)])


def symbols(cross, elf):
    out = subprocess.check_output([cross + "nm", str(elf)], text=True)
    return {p[2]: int(p[0], 16) for p in (l.split() for l in out.splitlines()) if len(p) == 3}


def build_one(cross, name, src, defines):
    d = BUILD / name
    d.mkdir(parents=True, exist_ok=True)
    elf = d / f"{name}.elf"
    subprocess.check_call([
        cross + "gcc", "-march=rv32im", "-mabi=ilp32", "-static", "-mcmodel=medany",
        "-fvisibility=hidden", "-nostdlib", "-nostartfiles", "-T", str(HERE / "link.ld"),
        "-I", str(HERE), "-I", str(SUITE / "riscv-test-suite/env"), "-DXLEN=32", *defines,
        str(HERE / "runner.S"), str(src), "-o", str(elf)])
    elf2mif(elf, d / "ROM.mif", ".text", 0, ROM_WORDS)
    elf2mif(elf, d / "RAM.mif", ".data", RAM_BASE, RAM_WORDS)
    return elf


def build():
    fetch()
    cross = toolchain()
    shutil.rmtree(BUILD, ignore_errors=True)
    idle = BUILD / "idle.S"
    BUILD.mkdir(parents=True)
    idle.write_text('#include "model_test.h"\n.section .text.init\n.globl rvtest_entry_point\n'
                    'rvtest_entry_point:\nRVMODEL_HALT\n.data\n.word 0\n')
    build_one(cross, "idle", idle, [])
    jobs = []
    too_big = []
    for ext, name, src in tests():
        try:
            elf = build_one(cross, name, src, ["-DTEST_CASE_1=True"])
        except subprocess.CalledProcessError:
            too_big.append(name)
            print(f"{ext} {name:16s} does not fit in the 20 KiB ROM / 4 KiB RAM, skipped")
            continue
        sym = symbols(cross, elf)
        first = (sym["begin_signature"] - RAM_BASE) // 4
        words = (sym["end_signature"] - sym["begin_signature"]) // 4
        size = subprocess.check_output([cross + "size", str(elf)], text=True).splitlines()[1].split()
        print(f"{ext} {name:16s} text {size[0]:>6} data {size[1]:>5}  signature {words} words")
        jobs.append(f"{name} {(BUILD / name / 'ROM.mif').as_posix()} "
                    f"{(BUILD / name / 'RAM.mif').as_posix()} {first} {words} 20")
    (BUILD / "jobs.txt").write_text("\n".join(jobs) + "\n")
    (BUILD / "too_big.txt").write_text("".join(n + "\n" for n in too_big))


def stp(*args):
    return subprocess.Popen([str(quartus_bin() / "quartus_stp"), *args], cwd=BUILD,
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)


def idle():
    p = subprocess.run([str(quartus_bin() / "quartus_stp"), "-t",
                        str(REPO / "tools/program-memories.tcl")], cwd=BUILD / "idle",
                       capture_output=True, text=True)
    print("idle image loaded; press KEY0 once" if p.returncode == 0 else p.stdout + p.stderr)


def run():
    out = BUILD / "signatures"
    shutil.rmtree(out, ignore_errors=True)
    out.mkdir()
    p = stp("-t", str(HERE / "run.tcl"), "jobs.txt", out.as_posix())
    status = {}
    for line in p.stdout:
        if line.startswith(("RESULT", "NOT_IDLE", "ERROR")):
            print(line.rstrip(), flush=True)
        if line.startswith("RESULT"):
            _, name, st, ms = line.split()
            status[name] = (st, int(ms))
    p.wait()
    report(status)


def report(status):
    rows, passed = [], 0
    too_big = (BUILD / "too_big.txt").read_text().split()
    for ext, name, _ in tests():
        ref = SUITE / "riscv-test-suite/rv32i_m" / ext / "references" / f"{name}.reference_output"
        exp = [l.strip().lower() for l in ref.read_text().split() if l.strip()]
        st, ms = status.get(name, ("NOT RUN", 0))
        if name in too_big:
            st = "not run: does not fit in the on-chip ROM/RAM"
        elif st == "TIMEOUT":
            st = "**core stalled** (no completion within the timeout)"
        if st == "DONE":
            got = (BUILD / "signatures" / f"{name}.signature").read_text().split()
            bad = [i for i, (a, b) in enumerate(zip(got, exp)) if a != b]
            bad += list(range(min(len(got), len(exp)), max(len(got), len(exp))))
            if bad:
                st = f"FAIL ({len(bad)}/{len(exp)} words differ, first at {bad[0]}: got {got[bad[0]] if bad[0] < len(got) else '-'}, expected {exp[bad[0]] if bad[0] < len(exp) else '-'})"
            else:
                st, passed = "pass", passed + 1
        rows.append(f"| RV32{ext} | `{name}` | {st} |")
    text = (f"riscv-arch-test {TAG} on EV19: {passed}/{len(rows)} passed\n\n"
            "| Ext | Test | Result |\n|---|---|---|\n" + "\n".join(rows) + "\n")
    (BUILD / "report.md").write_text(text)
    print("\n" + text)


if __name__ == "__main__":
    {"fetch": fetch, "build": build, "idle": idle, "run": run}[sys.argv[1] if len(sys.argv) > 1 else "build"]()
