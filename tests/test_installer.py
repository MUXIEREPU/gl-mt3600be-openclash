"""No root privileges or router required. These tests never install real packages."""
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
BASH = os.environ.get("TEST_SHELL") or shutil.which("bash") or "/bin/sh"


def shell_path(path):
    text = str(path).replace("\\", "/")
    if len(text) > 1 and text[1] == ":":
        return "/" + text[0].lower() + text[2:]
    return text


class InstallerTests(unittest.TestCase):
    def sh(self, code, files=None):
        with tempfile.TemporaryDirectory() as folder:
            work = Path(folder)
            for name, value in (files or {}).items():
                (work / name).write_text(value, encoding="utf-8", newline="\n")
            env = dict(os.environ, FIXTURE=shell_path(work), INSTALLER=shell_path(ROOT / "install.sh"))
            script = 'set -- --library\n. "$INSTALLER"\nWORK="$FIXTURE"\n' + code
            return subprocess.run([BASH, "-c", script], env=env, capture_output=True, encoding="utf-8")

    def test_generated_distribution_matches_source(self):
        spec = importlib.util.spec_from_file_location("build", ROOT / "tools/build.py")
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        self.assertEqual(module.render(), (ROOT / "install.sh").read_text(encoding="utf-8"))

    def test_shell_syntax(self):
        p = subprocess.run([BASH, "-n", shell_path(ROOT / "install.sh")], capture_output=True)
        self.assertEqual(p.returncode, 0, p.stderr)

    def test_published_checksums_match_installer(self):
        digest = hashlib.sha256((ROOT / "install.sh").read_bytes()).hexdigest()
        self.assertEqual((ROOT / "SHA256SUMS").read_text().strip(), digest + "  install.sh")
        self.assertIn(digest + "  /tmp/gl-openclash-install.sh", (ROOT / "README.md").read_text(encoding="utf-8"))

    def test_help_does_not_require_router(self):
        p = subprocess.run([BASH, shell_path(ROOT / "install.sh"), "--help"], capture_output=True)
        self.assertEqual(p.returncode, 0, p.stderr)

    def test_exact_install_plan_allowed(self):
        p = self.sh('validate_plan "$WORK/plan" "$WORK/expected"', {"plan": "Installing bash (5.1.16-1) to root...\nInstalling ruby (3.0.4-1) to root...\n", "expected": "bash\nruby\n"})
        self.assertEqual(p.returncode, 0, p.stderr)

    def test_upgrade_rejected(self):
        p = self.sh('validate_plan "$WORK/plan" "$WORK/expected"', {"plan": "Upgrading libc on root from a to b...\n", "expected": ""})
        self.assertNotEqual(p.returncode, 0)

    def test_unapproved_dependency_rejected(self):
        p = self.sh('validate_plan "$WORK/plan" "$WORK/expected"', {"plan": "Installing bash (1) to root...\nInstalling dnsmasq (2) to root...\n", "expected": "bash\n"})
        self.assertNotEqual(p.returncode, 0)

    def test_missing_install_rejected(self):
        p = self.sh('validate_plan "$WORK/plan" "$WORK/expected"', {"plan": "", "expected": "bash\n"})
        self.assertNotEqual(p.returncode, 0)

    def test_hash_mismatch_rejected(self):
        p = self.sh('check_hash "$WORK/payload" ' + "0" * 64, {"payload": "corrupt"})
        self.assertNotEqual(p.returncode, 0)

    def test_correct_hash_allowed(self):
        digest = hashlib.sha256(b"verified").hexdigest()
        p = self.sh('check_hash "$WORK/payload" ' + digest, {"payload": "verified"})
        self.assertEqual(p.returncode, 0, p.stderr)

    def test_existing_plugin_refused_without_mutation(self):
        p = self.sh('installed_version() { echo 0.48.002; }; check_fresh; echo SHOULD_NOT_RUN')
        self.assertNotEqual(p.returncode, 0)
        self.assertNotIn("SHOULD_NOT_RUN", p.stdout)

    def test_wrong_device_refused(self):
        p = self.sh('id() { echo 0; }; command() { return 0; }; ubus() { echo "{}"; }; jsonfilter() { cat >/dev/null; echo other,router; }; check_device')
        self.assertNotEqual(p.returncode, 0)
        self.assertIn("GL-MT3600BE", p.stderr)

    def test_nonroot_refused(self):
        p = self.sh('id() { echo 1000; }; check_device')
        self.assertNotEqual(p.returncode, 0)

    def test_running_core_blocks_rollback_before_changes(self):
        p = self.sh('pidof() { echo 123; }; quarantine() { echo MUTATED; }; rollback_inactive')
        self.assertNotEqual(p.returncode, 0)
        self.assertNotIn("MUTATED", p.stdout)

    def test_enabled_config_blocks_rollback(self):
        p = self.sh('pidof() { return 1; }; uci() { echo 1; }; quarantine() { echo MUTATED; }; rollback_inactive')
        self.assertNotEqual(p.returncode, 0)
        self.assertNotIn("MUTATED", p.stdout)

    def test_boot_link_blocks_rollback(self):
        p = self.sh('pidof() { return 1; }; uci() { echo 0; }; find() { echo /etc/rc.d/S99openclash; }; inactive')
        self.assertNotEqual(p.returncode, 0)

    def test_disabled_without_core_is_inactive(self):
        p = self.sh('pidof() { return 1; }; uci() { echo 0; }; find() { :; }; inactive')
        self.assertEqual(p.returncode, 0, p.stderr)

    def test_manifest_has_only_expected_packages_and_hosts(self):
        m = json.loads((ROOT / "manifest.json").read_text())
        self.assertEqual(len(m["packages"]), 17)
        for p in m["packages"]:
            self.assertNotIn(p["name"], ["luci-base", "dnsmasq", "dnsmasq-full", "kernel"])
            self.assertFalse(p["name"].startswith(("kmod-", "gl-")))
            self.assertRegex(p["sha256"], r"^[a-f0-9]{64}$")
            self.assertTrue(p["url"].startswith(("https://fw.gl-inet.com/", "https://github.com/")))


if __name__ == "__main__":
    unittest.main()
