"""Exercise the window bridge without a compositor or real applications."""
from pathlib import Path
from types import SimpleNamespace
import sys
import unittest
from unittest.mock import Mock

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"share"))
from frost_hypr import MINIMIZED, PARKED, Hyprland, snapshot


def client(addr="0x1af", **fields):
    item = {"address":addr,"class":"frost-terminal","pid":177,"mapped":True,
            "workspace":{"id":3,"name":"3"}}
    return dict(item,**fields)


class Desktop(unittest.TestCase):
    def setUp(self):
        self.bridge = Hyprland.__new__(Hyprland)
        self.bridge.dispatch = Mock()
        self.bridge.desktop = SimpleNamespace(workspace=3,windows=[])

    def test_inactive_workspaces_remain_reachable(self):
        ws, windows = snapshot([client(visible=False),client("0x9",mapped=False),
                               client("0x23",hidden=True),client("invalid")],{},{"id":2})
        self.assertEqual(ws,2)
        self.assertEqual([w["id"] for w in windows],["0x1af"])
        self.assertFalse(windows[0]["active"])
        self.assertEqual(windows[0]["workspace"],3)

    def test_minimize_and_restore(self):
        self.bridge.desktop.windows = snapshot([client()],{"address":"0x1af"},{"id":3})[1]
        self.bridge.send(id="0x1af",toggle=True)
        self.assertIn(MINIMIZED,self.bridge.dispatch.call_args.args[0])
        self.assertIn("follow = false",self.bridge.dispatch.call_args.args[0])
        self.bridge.desktop.windows = snapshot([client(workspace={"id":-5,"name":MINIMIZED})],{},{"id":3})[1]
        self.bridge.send(id="0x1af",toggle=True)
        calls = self.bridge.dispatch.call_args_list
        self.assertIn("workspace = 3",calls[-2].args[0])
        self.assertTrue(calls[-1].args[0].startswith("focus("))

    def test_hide_and_restore_guest(self):
        self.bridge.desktop.windows = snapshot([client()],{},{"id":3})[1]
        self.bridge.send(hide=["0x1af"])
        self.assertIn(PARKED,self.bridge.dispatch.call_args.args[0])
        self.bridge.desktop.windows = snapshot([client(workspace={"id":-4,"name":PARKED})],{},{"id":3})[1]
        self.bridge.send(id="0x1af",full=True)
        self.assertIn("window.fullscreen",self.bridge.dispatch.call_args.args[0])

    def test_unknown_window_or_invalid_workspace_cannot_dispatch(self):
        for number in [0,11,-1,True,"1",None]:
            self.bridge.workspace(number)
        self.bridge.send(id="0xa")
        self.bridge.send(hide=["0x22"])
        self.bridge.move("0x1af","special:arbitrary")
        self.bridge.move("not a selector",1)
        self.bridge.dispatch.assert_not_called()
        self.bridge.workspace(10)
        self.bridge.dispatch.assert_called_once_with("focus({ workspace = 10 })")

    def test_event_chunks_coalesce(self):
        self.bridge.pending = b""
        self.bridge.events = Mock()
        self.bridge.events.recv.side_effect = [b"worksp",b"acev2>>2,2\nopenwindow>>",b"1,1,1,1\n"]
        self.bridge.glib = Mock()
        self.bridge.timer = None
        for _ in range(3):
            self.assertTrue(self.bridge.receive(None,None))
        self.bridge.glib.timeout_add.assert_called_once()


if __name__ == "__main__":
    unittest.main()
