"""Broker tests. Run with Python and PyGObject, without starting a compositor."""
import os
from pathlib import Path
import runpy
import tempfile
import unittest
from unittest.mock import Mock, patch


class Sessions(unittest.TestCase):
    def setUp(self):
        tree = tempfile.TemporaryDirectory()
        self.addCleanup(tree.cleanup)
        env = dict(XDG_CONFIG_HOME=tree.name, XDG_RUNTIME_DIR=tree.name)
        with patch.dict(os.environ, env):
            self.mod = runpy.run_path(str(Path(__file__).resolve().parents[1]/"bin/frost-statusd"))
        with patch("gi.repository.GLib.timeout_add_seconds"):
            self.host = self.mod["Desktop"]()
        self.pref = self.mod["SESSION"]

    def test_return_preserves_window(self):
        proc = Mock()
        self.host.guests["niri"] = {"id":"editor", "proc":proc}
        reply = Mock()
        self.host.switch("niri", reply)
        reply.return_value.assert_called_once_with(None)
        self.assertEqual(self.pref.read_text().strip(), "niri")
        self.host.switch("frost")
        self.assertEqual(self.host.queue[-1]["hide"], ["editor"])
        self.assertEqual(self.pref.read_text().strip(), "frost")
        proc.terminate.assert_not_called()
        self.host.switch("niri")
        self.assertEqual(self.host.queue[-1]["id"], "editor")

    def test_failure_does_not_change_default(self):
        self.host.switch("frost")
        reply = Mock()
        with patch("shutil.which", return_value=None), patch("subprocess.Popen"):
            self.host.switch("gnome", reply)
        reply.return_dbus_error.assert_called_once()
        self.assertEqual(self.pref.read_text().strip(), "frost")

    def test_plasma_shares_display_and_waits_for_dbus(self):
        reply = Mock()
        with patch("shutil.which", return_value="/usr/bin/plasmashell"), patch("subprocess.Popen") as popen:
            popen.return_value.poll.return_value = None
            self.host.switch("kde", reply)
            self.assertEqual(popen.call_args.args[0], ["plasmashell"])
            self.assertFalse(self.pref.exists())
            self.host.plasma_started(None, "org.kde.plasmashell", ":1.20")
            reply.return_value.assert_called_once_with(None)
            self.assertEqual(self.pref.read_text().strip(), "kde")
            self.host.switch("frost")
            popen.return_value.terminate.assert_called_once()
            self.assertEqual(self.pref.read_text().strip(), "frost")

    def test_selection_waits_for_window(self):
        reply = Mock()
        with patch("shutil.which", return_value="/usr/bin/niri"), patch("subprocess.Popen") as popen:
            proc = popen.return_value
            proc.pid = os.getpgrp()
            self.host.switch("niri", reply)
            self.assertFalse(self.pref.exists())
            params = Mock()
            params.unpack.return_value = ('[{"id":"test","pid":%d}]' % os.getpid(),)
            self.host.method(None, None, None, None, "Windows", params, Mock())
            self.assertEqual(self.host.active, "niri")
            self.assertEqual(self.host.queue[-1]["id"], "test")
            proc.poll.return_value = 0
            self.host.check()
            self.assertEqual(self.host.active, "frost")

    def test_devkit_uses_its_own_process_group(self):
        proc = Mock(pid=974)
        with patch("os.getpgid", side_effect=[1018, 974]), patch.object(
                Path, "read_text", return_value="1018 (mutter-devkit) S 976 1018"):
            self.assertTrue(self.mod["child_window"]({"pid":1018}, proc))


if __name__ == "__main__":
    unittest.main()
