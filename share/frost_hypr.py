"""Event-driven Hyprland bridge for the Frost panel, overview and dock."""
import json
import os
from pathlib import Path
import re
import socket
import subprocess
import sys

ADDRESS = re.compile(r"0x[0-9a-fA-F]+")
MINIMIZED = "special:frost-minimized"
PARKED = "special:frost-sessions"
EVENTS = {
    "openwindow", "closewindow", "movewindowv2", "activewindowv2", "windowtitlev2",
    "workspacev2", "focusedmon", "changefloatingmode", "fullscreen", "configreloaded",
    "moveworkspacev2", "activespecial", "monitoradded", "monitorremoved",
}


def snapshot(clients, focused, current):
    """Hyprland also reports mapped clients on workspaces that aren't visible."""
    active = focused.get("address")
    work = current.get("id", 1)
    windows = []
    for row in clients:
        addr = row.get("address", "")
        if not ADDRESS.fullmatch(addr) or not row.get("mapped") or row.get("hidden"):
            continue
        ws = row.get("workspace", {})
        name = ws.get("name", "")
        windows.append(dict(id=addr, title=row.get("title") or row.get("class") or "Application",
                            app=row.get("class", ""), pid=row.get("pid", 0), active=addr==active,
                            workspace=ws.get("id", 1), minimized=name==MINIMIZED, parked=name==PARKED,
                            floating=bool(row.get("floating"))))
    return max(1,work), windows


class Hyprland:
    def __init__(self, desktop):
        from gi.repository import GLib
        self.glib = GLib
        self.desktop = desktop
        self.path = Path(os.environ["XDG_RUNTIME_DIR"])/"hypr"/os.environ["HYPRLAND_INSTANCE_SIGNATURE"]
        self.timer = None
        self.connect()

    def connect(self):
        self.events = socket.socket(socket.AF_UNIX)
        try:
            self.events.connect(str(self.path/".socket2.sock"))
        except OSError:
            self.events.close()
            self.glib.timeout_add(700,self.connect)
            return False
        self.pending = b""
        self.glib.io_add_watch(self.events.fileno(),self.glib.PRIORITY_DEFAULT,
                               self.glib.IO_IN | self.glib.IO_HUP | self.glib.IO_ERR,self.receive)
        self.refresh()
        return False

    def receive(self, fd, condition):
        try:
            data = self.events.recv(65536)
        except OSError:
            data = b""
        if not data:
            self.events.close()
            self.glib.timeout_add(700,self.connect)
            return False
        lines = (self.pending+data).split(b"\n")
        self.pending = lines.pop()
        if not self.timer and any(l.partition(b">>")[0].decode("ascii","ignore") in EVENTS for l in lines):
            self.timer = self.glib.timeout_add(32,self.refresh)
        return True

    def read(self, command):
        # Open and close a control socket per request. Never idle with one open.
        with socket.socket(socket.AF_UNIX) as sock:
            sock.settimeout(1)
            sock.connect(str(self.path/".socket.sock"))
            sock.sendall(("j/"+command).encode())
            reply = bytearray()
            while chunk := sock.recv(65536):
                reply.extend(chunk)
        return json.loads(reply)

    def refresh(self):
        self.timer = None
        try:
            current, rows = snapshot(self.read("clients"),self.read("activewindow"),self.read("activeworkspace"))
        except (OSError,ValueError,TypeError) as error:
            print("Hyprland snapshot:",error,file=sys.stderr,flush=True)
            self.timer = self.glib.timeout_add(600,self.refresh)
        else:
            self.desktop.workspace = current
            self.desktop.updated(rows)
        return False

    @staticmethod
    def dispatch(action):
        # Only expressions built from known selectors below reach hyprctl.
        try:
            result = subprocess.run(["hyprctl","dispatch","hl.dsp."+action], timeout=2,
                                    stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
            if result.returncode:
                print(result.stdout.strip(),file=sys.stderr,flush=True)
        except (OSError,subprocess.TimeoutExpired) as error:
            print(error,file=sys.stderr,flush=True)

    def workspace(self, number):
        if type(number) is int and 1 <= number <= 10:
            self.dispatch(f"focus({{ workspace = {number} }})")

    def move(self, addr, destination):
        if not ADDRESS.fullmatch(addr):
            return
        if destination in (MINIMIZED, PARKED):
            dest = f'"{destination}"'
        elif type(destination) is int and destination > 0:
            dest = str(destination)
        else:
            return
        self.dispatch(f'window.move({{ window = "address:{addr}", workspace = {dest}, follow = false }})')

    def send(self, id="", hide=(), toggle=False, full=False):
        known = {w["id"]:w for w in self.desktop.windows}
        for addr in hide:
            if addr in known and not known[addr]["parked"]:
                self.move(addr, PARKED)
        if not ADDRESS.fullmatch(id) or id not in known:
            return
        win = known[id]
        if toggle and win["active"] and not win["minimized"]:
            self.move(id, MINIMIZED)
            return
        if win["minimized"] or win["parked"]:
            self.move(id, self.desktop.workspace)
        target = f'window = "address:{id}"'
        self.dispatch("focus({ "+target+" })")
        if full:
            self.dispatch('window.fullscreen({ '+target+', action = "set", mode = "fullscreen" })')
