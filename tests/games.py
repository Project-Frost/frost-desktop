import ctypes as C
import json
from pathlib import Path
import runpy
import subprocess
import sys
import tempfile
import time
import unittest
from unittest.mock import patch

game = runpy.run_path(str(Path(__file__).resolve().parents[1]/"bin/frost-game"))
library = game["library"]


class Games(unittest.TestCase):
    def test_virtual_controller(self):
        try:
            pad = game["Pad"]()
        except OSError as error:
            self.skipTest(str(error))
        lib = pad.lib
        if lib.SDL_NumJoysticks() or not hasattr(lib,"SDL_JoystickAttachVirtual"):
            self.skipTest("Run on an isolated SDL2 test host")
        index = lib.SDL_JoystickAttachVirtual(1,6,15,0)
        self.assertGreaterEqual(index,0)
        self.addCleanup(lib.SDL_JoystickDetachVirtual,index)
        lib.SDL_JoystickOpen.restype = C.c_void_p
        joy = C.c_void_p(lib.SDL_JoystickOpen(index))
        self.assertTrue(joy)
        self.addCleanup(lib.SDL_JoystickClose,joy)
        for button,key in [(5,"Guide"),(0,"Return"),(1,"Escape"),(9,"Left"),(10,"Right"),
                           (11,"Up"),(12,"Down"),(13,"Left"),(14,"Right")]:
            lib.SDL_JoystickSetVirtualButton(joy,button,1)
            self.assertEqual(pad.poll(),key)
            lib.SDL_JoystickSetVirtualButton(joy,button,0)
            self.assertIsNone(pad.poll())
        for axis,value,key in [(0,-24000,"Left"),(1,28000,"Down"),(0,100,None)]:
            lib.SDL_JoystickSetVirtualAxis(joy,axis,value)
            self.assertEqual(pad.poll(),key)
            lib.SDL_JoystickSetVirtualAxis(joy,axis,0)
        for device in pad.devices:
            lib.SDL_GameControllerClose(device)

    @patch("shutil.which", side_effect=lambda n: "/bin/"+n if n!="flatpak" else None)
    def test_clients(self, _):
        with tempfile.TemporaryDirectory() as temp:
            home = Path(temp)
            main = home/".local/share/Steam/steamapps"
            extra = home/"Game Drive/steamapps"
            playlists = home/".config/retroarch/playlists"
            for folder in (main,extra,playlists):
                folder.mkdir(parents=True)
            (main/"libraryfolders.vdf").write_text(f'"path" "{extra.parent}"')
            for path in (main, extra):
                (path/"appmanifest_42.acf").write_text('"appid" "42" "name" "Sky" "StateFlags" "4" "LastPlayed" "1700000000"')
                (path/"appmanifest_43.acf").write_text('"appid" "43" "name" "Partial" "StateFlags" "2"')
            rom = home/"my game.zip"
            rom.touch()
            (playlists/"broken.lpl").write_text("bad")
            (playlists/"arcade.lpl").write_text(json.dumps({"items":[
                {"path":str(rom),"label":"Arcade: 1","core_path":"DETECT"},
                {"path":"/missing.rom"}]}))
            cache = home/".local/share/Steam/appcache/librarycache/42"
            (cache/"0f3a").mkdir(parents=True)
            (cache/"library_600x900.jpg").touch()
            (cache/"0f3a/library_hero.jpg").touch()
            box = home/".config/retroarch/thumbnails/arcade/Named_Boxarts/Arcade_ 1.png"
            box.parent.mkdir(parents=True)
            box.touch()
            games = list(library(home))
            self.assertEqual([(g.source,g.name,g.command,g.client) for g in games],[
                ("Steam","Sky",["/bin/steam","-applaunch","42"],False),
                ("Steam","Open Steam",["/bin/steam"],True),
                ("RetroArch","Arcade: 1",["/bin/retroarch",str(rom)],False),
                ("RetroArch","Open RetroArch",["/bin/retroarch"],True)])
            self.assertEqual((games[0].cover,games[0].hero,games[0].played),
                             (str(cache/"library_600x900.jpg"),str(cache/"0f3a/library_hero.jpg"),1700000000))
            self.assertEqual((games[2].cover,games[2].hero,games[2].detail),(str(box),"","arcade"))

    def test_session(self):
        child = subprocess.Popen(["sh","-c","sleep 60 & wait"],start_new_session=True)
        session = game["Session"](game["Game"]("Local","Sleep",[]),child.pid,child)
        self.assertTrue(session.alive())
        while len(game["descendants"](child.pid)) < 2:
            time.sleep(.01)
        session.close()
        child.wait(5)
        self.assertFalse(session.alive())

    def test_steam_process(self):
        child = subprocess.Popen([sys.executable,"-c","import sys; sys.stdin.read()","SteamLaunch","AppId=4242"],stdin=subprocess.PIPE)
        self.addCleanup(child.communicate)
        while b"SteamLaunch" not in Path(f"/proc/{child.pid}/cmdline").read_bytes():
            time.sleep(.01)
        self.assertEqual(game["steam_process"]("4242"),child.pid)
        self.assertIsNone(game["steam_process"]("424"))

    def test_held_direction_repeats(self):
        pad = game["Pad"].__new__(game["Pad"])
        pad.last,pad.since = None,0
        pad.poll = lambda: "Down"
        self.assertEqual([bool(pad.press(t)) for t in (0,.2,.41,.45,.51)],[True,False,True,False,True])
        pad.poll = lambda: "Return"
        self.assertEqual([pad.press(t) for t in (1,2)],["Return",None])


if __name__=="__main__":
    unittest.main()
