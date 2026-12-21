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

    @patch("gi.repository.GLib.timeout_add_seconds")
    @patch("subprocess.Popen")
    def test_shell_switch_and_crash(self, start, timer):
        marker = self.mod["RUN"] / "serpantinum"
        marker.touch()
        self.host.use_serpantinum = True
        first, second = Mock(), Mock()
        first.poll.return_value = second.poll.return_value = None
        start.side_effect = [first, second]
        self.host.update_shell()
        self.host.active = "hyprland"
        self.host.update_shell()
        first.terminate.assert_called_once()
        first.wait.assert_not_called()
        self.host.active = "frost"
        self.host.update_shell()
        start.assert_called_once_with(["frost-serpantinum"])
        first.poll.return_value = 0
        self.host.update_shell()
        self.assertIs(self.host.shell, second)
        self.assertTrue(marker.exists())
        second.poll.return_value = 1
        self.host.update_shell()
        self.assertFalse(marker.exists())
        self.assertFalse(self.host.use_serpantinum)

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

            self.assertEqual(self.pref.read_text().strip(), "niri")

    def test_task_click_cannot_select_desktop(self):
        import json
        self.host.guests["niri"] = {"id":"nested","proc":Mock()}
        self.host.windows = [{"id":"nested"},{"id":"terminal"}]
        self.host.finish("frost")
        tasks = json.loads((self.mod["RUN"]/"tasks.json").read_text())
        self.assertEqual(tasks["windows"], [{"id":"terminal"}])
        params = Mock()
        params.unpack.return_value = ("nested",)
        self.host.method(None,None,None,None,"Activate",params,Mock())
        self.assertEqual(self.pref.read_text().strip(),"frost")

    def test_saved_session_restored_on_login(self):
        self.pref.write_text("hyprland\n")
        params = Mock()
        params.unpack.return_value = ("wayland-test", ":9")
        with patch.dict(os.environ), patch.object(self.host,"switch") as select, \
                patch.dict(self.host.method.__globals__, {"catalog": Mock()}), \
                patch("gi.repository.Gio.AppInfoMonitor.get"):
            self.host.method(None,None,None,None,"Ready",params,Mock())
            select.assert_called_once_with("hyprland")

    def test_plasma_exit_keeps_preference(self):
        self.host.finish("kde")
        self.host.plasma = Mock()
        self.host.plasma.poll.return_value = 1
        self.host.check()
        self.assertEqual(self.host.active, "frost")
        self.assertEqual(self.pref.read_text().strip(), "kde")

    def test_child_uses_its_own_process_group(self):
        proc = Mock(pid=974)
        with patch("os.getpgid", side_effect=[1018, 974]), patch.object(
                Path, "read_text", return_value="1018 (mutter-devkit) S 976 1018"):
            self.assertTrue(self.mod["child_window"]({"pid":1018}, proc))


if __name__ == "__main__":
    unittest.main()
