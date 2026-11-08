#!/usr/bin/env python3
"""Waybar-модуль: одна общая рамка, три режима.

Режим 1 — эквалайзер cava.
Режим 2 — кнопки управления мультимедиа (в той же пилюле).
Режим 3 — модуль скрыт.

cava держится запущенным constantly (на паузе), поэтому переключение между
режимами моментальное — никаких задержек на старт процесса.
"""

import os
import signal
import subprocess
import sys
import time
import threading
import queue

CONF = os.path.expanduser("~/.config/waybar/cava_raw.conf")
MODE_FILE = "/tmp/waybar_cava_mode"
PIDFILE = os.path.expanduser("~/.config/waybar/cava.pid")
BARS = 8
GLYPHS = "▁▂▃▄▅▆▇█"
FLAT = "▁" * BARS

mode = "1"
paused = False
needs_redraw = False
proc = None
stop_cava = False
out_q = queue.Queue(maxsize=1)


def get_mode():
    try:
        with open(MODE_FILE, encoding="utf-8") as f:
            m = f.read().strip()
    except OSError:
        return "1"
    return m if m in ("1", "2", "3") else "1"


def media_markup():
    try:
        out = subprocess.run(
            ["playerctl", "-l"], capture_output=True, text=True, timeout=3,
        ).stdout
        players = [p for p in out.split() if p != "playerctld"]
    except Exception:
        players = []
    if not players:
        icon = "\uf04b"
    else:
        chosen = None
        for p in players:
            try:
                st = subprocess.run(
                    ["playerctl", "-p", p, "status"],
                    capture_output=True, text=True, timeout=3,
                ).stdout.strip()
            except Exception:
                continue
            if st == "Playing":
                icon = "\uf04c"
                break
            if chosen is None and st:
                chosen = p
                icon = "\uf04b"
        else:
            icon = "\uf04b"
    # Отступы между кнопками, а не по краям — пилюля выглядит аккуратно
    return (
        '<span font_family="Symbols Nerd Font" size="large">\uf048</span>'
        '   '
        '<span font_family="Symbols Nerd Font" size="large">' + icon + '</span>'
        '   '
        '<span font_family="Symbols Nerd Font" size="large">\uf051</span>'
    )


def cava_reader():
    """Читает поток cava и кладёт полоски в out_q. Cava запускается один раз
    и держится на паузе (SIGSTOP), пока не понадобится."""
    global proc
    try:
        p = subprocess.Popen(
            ["cava", "-p", CONF],
            stdout=subprocess.PIPE,
            stderr=subprocess.DEVNULL,
            text=True,
            bufsize=1,
        )
    except Exception:
        proc = None
        return
    proc = p
    # Запускаем cava на паузе — он уже живой,只是 не отрисовывает
    os.kill(p.pid, signal.SIGSTOP)
    try:
        for line in p.stdout:
            if stop_cava:
                break
            if paused:
                continue
            parts = line.strip().rstrip(";").split(";")
            if len(parts) < BARS:
                continue
            bars = []
            for raw in parts[:BARS]:
                try:
                    value = int(raw)
                except ValueError:
                    value = 0
                value = max(0, min(value, len(GLYPHS) - 1))
                bars.append(GLYPHS[value])
            try:
                out_q.put("".join(bars), block=False)
            except queue.Full:
                pass
    finally:
        if p.poll() is None:
            p.terminate()
            try:
                p.wait(timeout=1)
            except subprocess.TimeoutExpired:
                p.kill()
        proc = None


def ensure_cava():
    """Запускает cava один раз, если ещё не запущен."""
    global stop_cava
    stop_cava = False
    if proc is not None and proc.poll() is None:
        return
    threading.Thread(target=cava_reader, daemon=True).start()


def kill_cava():
    global stop_cava, proc
    stop_cava = True
    if proc is not None and proc.poll() is None:
        proc.terminate()
        try:
            proc.wait(timeout=1)
        except subprocess.TimeoutExpired:
            proc.kill()
    proc = None


def on_toggle(_signum, _frame):  # SIGUSR1 — пауза/продолжить cava
    global paused
    paused = not paused
    if proc is not None and proc.poll() is None:
        os.kill(proc.pid, signal.SIGSTOP if paused else signal.SIGCONT)


def on_refresh(_signum, _frame):  # SIGUSR2 / RTMIN+9 — перерисовать
    global needs_redraw
    needs_redraw = True


signal.signal(signal.SIGUSR1, on_toggle)
signal.signal(signal.SIGUSR2, on_refresh)
try:
    signal.signal(signal.SIGRTMIN + 9, on_refresh)
except (ValueError, AttributeError):
    pass


def _kill_duplicates():
    """Завершить все остальные копии модуля и stray-каву (без pkill -f,
    чтобы не убить оболочку, из которой вызван скрипт)."""
    me = os.getpid()
    for entry in os.scandir("/proc"):
        if not entry.name.isdigit():
            continue
        pid = int(entry.name)
        if pid == me:
            continue
        try:
            with open(f"/proc/{pid}/cmdline", "rb") as f:
                cmdline = f.read().decode("utf-8", "replace")
        except OSError:
            continue
        if "cava_waybar.py" in cmdline:
            try:
                os.kill(pid, signal.SIGTERM)
            except OSError:
                pass
        elif "cava" in cmdline and "-p" in cmdline:
            try:
                os.kill(pid, signal.SIGTERM)
            except OSError:
                pass
    time.sleep(0.3)


def main():
    global mode, needs_redraw, paused

    _kill_duplicates()

    try:
        with open(PIDFILE, "w", encoding="utf-8") as f:
            f.write(str(os.getpid()))
    except OSError:
        pass

    # cava запускается сразу и держится на паузе — момент старта не влияет
    ensure_cava()

    # Стартовая строка
    print(FLAT if get_mode() == "1" else "", flush=True)

    while True:
        m = get_mode()

        # Входим в режим cava — мгновенно распечатываем плоскую линию,
        # затем показываем реальные полоски по мере прихода от cava
        if m == "1":
            if proc is not None and proc.poll() is None:
                os.kill(proc.pid, signal.SIGCONT)  # cava уже запущен
            paused = False
            print(FLAT, flush=True)  # мгновенно, без ожидания первого кадра
            while True:
                time.sleep(0.05)
                if get_mode() != "1":
                    break
                if needs_redraw:
                    needs_redraw = False
                try:
                    bars = out_q.get(timeout=0.05)
                    print(bars, flush=True)
                except queue.Empty:
                    continue

        elif m == "2":
            if proc is not None and proc.poll() is None:
                os.kill(proc.pid, signal.SIGSTOP)  # ставим cava на паузу
            paused = True
            print("", flush=True)  # скрыт — медиа-кнопки — отдельные модули
            while True:
                time.sleep(0.05)
                if get_mode() != "2":
                    break
                if needs_redraw:
                    needs_redraw = False
                    print("", flush=True)

        else:  # mode == "3" — скрыт
            if proc is not None and proc.poll() is None:
                os.kill(proc.pid, signal.SIGSTOP)
            paused = True
            print("", flush=True)
            time.sleep(0.1)


if __name__ == "__main__":
    try:
        main()
    except BrokenPipeError:
        pass
    finally:
        kill_cava()
        try:
            os.remove(PIDFILE)
        except OSError:
            pass
