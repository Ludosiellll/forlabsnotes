"""Управление виртуальной машиной QEMU на раннере GitHub через ветку репозитория.

Команды лежат в cmd/<vm>/NNN.json (список шагов), результаты — в out/<vm>/NNN/ (снимки экрана, журнал).
Шаги:
  {"key": "ret"} | {"key": ["ctrl","alt","delete"]}   — нажатие (одновременное) клавиш QEMU qcode
  {"type": "Text 123"}                                — набор текста (раскладка US)
  {"click": [x, y]} | {"dclick": [x, y]} | {"rclick": [x, y]}  — мышь, координаты экрана
  {"move": [x, y]}
  {"wait": 5}                                         — пауза, секунды
  {"stable": 600}                                     — ждать, пока экран не перестанет меняться (до N секунд)
  {"shot": "name"}                                    — снимок out/<vm>/NNN/name.png
  {"watch": [60, 1800]}                               — снимок каждые 60 с в течение 1800 с (с отправкой)
  {"sh": "команда"}                                   — команда на раннере (вывод в журнал)
  {"qmp": {"execute": "...", "arguments": {...}}}     — команда QMP как есть (сброс, USB-диск и т. п.)
Кириллица в "type" набирается теми же клавишами, что в раскладке ЙЦУКЕН (раскладку в Windows включить заранее).
  {"quit": true}                                      — выключить машину и завершить
После каждого пакета делается снимок last.png и всё отправляется в ветку.
"""
from __future__ import annotations

import hashlib
import json
import os
import socket
import subprocess
import sys
import time
from pathlib import Path

VM = sys.argv[1]
QMP = sys.argv[2]
BRANCH = os.environ.get("BRANCH", "ks-lr25-26")
ROOT = Path.cwd()
CMD = ROOT / "cmd" / VM
OUT = ROOT / "out" / VM

US = {
    **{c: c for c in "abcdefghijklmnopqrstuvwxyz"},
    **{str(d): str(d) for d in range(10)},
    " ": "spc", "-": "minus", "=": "equal", "[": "bracket_left", "]": "bracket_right", ";": "semicolon",
    "'": "apostrophe", "`": "grave_accent", "\\": "backslash", ",": "comma", ".": "dot", "/": "slash",
}
RU_KEYS = dict(zip("йцукенгшщзхъфывапролджэячсмитьбюё",
                   ["q", "w", "e", "r", "t", "y", "u", "i", "o", "p", "bracket_left", "bracket_right",
                    "a", "s", "d", "f", "g", "h", "j", "k", "l", "semicolon", "apostrophe",
                    "z", "x", "c", "v", "b", "n", "m", "comma", "dot", "grave_accent"]))
SHIFTED = {"!": "1", "@": "2", "#": "3", "$": "4", "%": "5", "^": "6", "&": "7", "*": "8", "(": "9", ")": "0",
           "_": "minus", "+": "equal", "{": "bracket_left", "}": "bracket_right", ":": "semicolon",
           '"': "apostrophe", "~": "grave_accent", "|": "backslash", "<": "comma", ">": "dot", "?": "slash"}


class Qmp:
    def __init__(self, path):
        for _ in range(120):
            try:
                self.s = socket.socket(socket.AF_UNIX)
                self.s.connect(path)
                break
            except OSError:
                time.sleep(1)
        self.f = self.s.makefile("rw")
        self.f.readline()
        self.cmd("qmp_capabilities")

    def cmd(self, name, **args):
        self.f.write(json.dumps({"execute": name, "arguments": args} if args else {"execute": name}) + "\n")
        self.f.flush()
        while True:
            r = json.loads(self.f.readline())
            if "return" in r or "error" in r:
                return r

    def keys(self, codes):
        return self.cmd("send-key", keys=[{"type": "qcode", "data": c} for c in codes], **{"hold-time": 60})

    def type(self, text):
        for ch in text:
            if ch in US:
                self.keys([US[ch]])
            elif ch.isupper() and ch.lower() in US:
                self.keys(["shift", US[ch.lower()]])
            elif ch in SHIFTED:
                self.keys(["shift", SHIFTED[ch]])
            elif ch == "\n":
                self.keys(["ret"])
            elif ch in RU_KEYS:
                self.keys([RU_KEYS[ch]])
            elif ch.lower() in RU_KEYS:
                self.keys(["shift", RU_KEYS[ch.lower()]])
            else:
                raise ValueError(f"нет клавиши для {ch!r}")
            time.sleep(0.03)

    def move(self, x, y, w, h):
        ev = [{"type": "abs", "data": {"axis": "x", "value": int(x * 32767 / (w - 1))}},
              {"type": "abs", "data": {"axis": "y", "value": int(y * 32767 / (h - 1))}}]
        return self.cmd("input-send-event", events=ev)

    def button(self, btn, down):
        return self.cmd("input-send-event", events=[{"type": "btn", "data": {"down": down, "button": btn}}])

    def shot(self, path: Path):
        path.parent.mkdir(parents=True, exist_ok=True)
        r = self.cmd("screendump", filename=str(path), format="png")
        if "error" in r:
            ppm = path.with_suffix(".ppm")
            self.cmd("screendump", filename=str(ppm))
            subprocess.run(["convert", str(ppm), str(path)], check=False)
            ppm.unlink(missing_ok=True)
        return path


def screen_size(path: Path):
    with open(path, "rb") as f:
        head = f.read(24)
    return int.from_bytes(head[16:20], "big"), int.from_bytes(head[20:24], "big")


def digest(q: Qmp, tmp: Path):
    q.shot(tmp)
    return hashlib.md5(tmp.read_bytes()).hexdigest()


def git(*args):
    return subprocess.run(["git", *args], capture_output=True, text=True)


def push(msg):
    git("add", "-A", "out")
    git("commit", "-qm", msg)
    for _ in range(5):
        git("pull", "-q", "--rebase", "-X", "theirs", "origin", BRANCH)
        if git("push", "-q", "origin", f"HEAD:{BRANCH}").returncode == 0:
            return True
        time.sleep(3)
    return False


def run_batch(q: Qmp, n: str, steps, log):
    d = OUT / n
    d.mkdir(parents=True, exist_ok=True)
    w, h = 1024, 768
    try:
        w, h = screen_size(q.shot(d / "_size.png"))
        (d / "_size.png").unlink()
    except Exception:
        pass
    for st in steps:
        log.write(json.dumps(st, ensure_ascii=False) + "\n")
        if "key" in st:
            k = st["key"]
            r = q.keys(k if isinstance(k, list) else [k])
            time.sleep(st.get("pause", 0.4))
        elif "type" in st:
            q.type(st["type"])
            r = {"return": "typed"}
        elif any(c in st for c in ("click", "dclick", "rclick", "move")):
            kind = next(c for c in ("click", "dclick", "rclick", "move") if c in st)
            x, y = st[kind]
            r = q.move(x, y, w, h)
            time.sleep(0.2)
            if kind != "move":
                btn = "right" if kind == "rclick" else "left"
                for _ in range(2 if kind == "dclick" else 1):
                    q.button(btn, True)
                    time.sleep(0.08)
                    q.button(btn, False)
                    time.sleep(0.12)
            time.sleep(st.get("pause", 0.6))
        elif "wait" in st:
            time.sleep(st["wait"])
            r = {"return": "waited"}
        elif "stable" in st:
            tmp = d / "_tmp.png"
            last, same, t0 = None, 0, time.time()
            while time.time() - t0 < st["stable"]:
                cur = digest(q, tmp)
                same = same + 1 if cur == last else 0
                last = cur
                if same >= st.get("count", 3):
                    break
                time.sleep(st.get("every", 5))
            tmp.unlink(missing_ok=True)
            r = {"return": f"stable after {int(time.time() - t0)} s"}
        elif "shot" in st:
            q.shot(d / f"{st['shot']}.png")
            r = {"return": "shot"}
        elif "watch" in st:
            every, total = st["watch"]
            t0, k = time.time(), 0
            while time.time() - t0 < total:
                q.shot(d / f"watch_{k:03d}.png")
                k += 1
                if k % 5 == 0:
                    log.flush()
                    push(f"{VM} {n} watch {k}")
                time.sleep(every)
            r = {"return": f"{k} shots"}
        elif "sh" in st:
            p = subprocess.run(st["sh"], shell=True, capture_output=True, text=True, timeout=st.get("timeout", 600))
            r = {"rc": p.returncode, "out": (p.stdout + p.stderr)[-4000:]}
        elif "qmp" in st:
            c = st["qmp"]
            r = q.cmd(c["execute"], **c.get("arguments", {}))
            time.sleep(st.get("pause", 1))
        elif st.get("quit"):
            q.cmd("system_powerdown")
            return False
        else:
            r = {"error": "unknown step"}
        log.write("  -> " + json.dumps(r, ensure_ascii=False)[:4000] + "\n")
    time.sleep(1)
    q.shot(d / "last.png")
    return True


def main():
    q = Qmp(QMP)
    OUT.mkdir(parents=True, exist_ok=True)
    q.shot(OUT / "boot.png")
    push(f"{VM} started")
    git("pull", "-q", "--rebase", "-X", "theirs", "origin", BRANCH)
    # пакеты, лежавшие в ветке до запуска машины, относятся к прошлым запускам
    done = {p.stem for p in CMD.glob("*.json")} if CMD.exists() else set()
    t_end = time.time() + float(os.environ.get("VM_MINUTES", "330")) * 60
    while time.time() < t_end:
        git("pull", "-q", "--rebase", "-X", "theirs", "origin", BRANCH)
        todo = sorted(p for p in CMD.glob("*.json") if p.stem not in done) if CMD.exists() else []
        if not todo:
            time.sleep(10)
            continue
        for p in todo:
            done.add(p.stem)
            steps = json.loads(p.read_text(encoding="utf-8"))
            with open(OUT / f"{p.stem}.log", "w", encoding="utf-8") as log:
                try:
                    alive = run_batch(q, p.stem, steps, log)
                except Exception as e:  # noqa: BLE001
                    log.write(f"ERROR {e!r}\n")
                    alive = True
            push(f"{VM} batch {p.stem}")
            if not alive:
                return
    q.shot(OUT / "timeout.png")
    push(f"{VM} timeout")


if __name__ == "__main__":
    main()
