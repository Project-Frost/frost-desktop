import ctypes as C
import json
from pathlib import Path
import runpy
import tempfile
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
        for button,key in [(0,"Return"),(1,"Escape"),(9,"Left"),(10,"Right"),
                           (11,"Up"),(12,"Down"),(13,"Left"),(14,"Right")]:
            lib.SDL_JoystickSetVirtualButton(joy,button,1)
            self.assertEqual(pad.poll(),key)
            lib.SDL_JoystickSetVirtualButton(joy,button,0)
            self.assertIsNone(pad.poll())
        for axis,value,key in [(0,-24000,"Left"),(1,28000,"Down"),(0,100,None)]:
            lib.SDL_JoystickSetVirtualAxis(joy,axis,value)
            self.assertEqual(pad.poll(),key)
            lib.SDL_JoystickSetVirtualAxis(joy,axis,0)
        lib.SDL_GameControllerClose(pad.device)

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
                (path/"appmanifest_42.acf").write_text('"appid" "42" "name" "Sky" "StateFlags" "4"')
                (path/"appmanifest_43.acf").write_text('"appid" "43" "name" "Partial" "StateFlags" "2"')
            rom = home/"my game.zip"
            rom.touch()
            (playlists/"broken.lpl").write_text("bad")
            (playlists/"arcade.lpl").write_text(json.dumps({"items":[
                {"path":str(rom),"label":"Arcade","core_path":"DETECT"},
                {"path":"/missing.rom"}]}))
            self.assertEqual(list(library(home)),[
                ("Steam","Sky",["/bin/steam","-applaunch","42"]),
                ("Steam","Open Steam",["/bin/steam"]),
                ("RetroArch","Arcade",["/bin/retroarch",str(rom)]),
                ("RetroArch","Open RetroArch",["/bin/retroarch"])])


if __name__=="__main__":
    unittest.main()
