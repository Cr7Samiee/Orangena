import subprocess
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

from recovery_backend import RecoveryBackend, parse_snapper_list

SAMPLE_SNAPPER_LIST = """ # | Type   | Pre # | Date                     | User | Cleanup | Description              | Userdata
---+--------+-------+--------------------------+------+---------+--------------------------+---------
0  | single |       |                          | root |         | current                  |
1  | single |       | Sun 27 Dec 2026 09:42:00 | root | number  | baseline-2026-12-27-0942 |
2* | single |       | Sun 27 Dec 2026 10:15:00 | root | number  | pre-update               |
"""


class TestRecoveryBackend(unittest.TestCase):
    def test_parse_snapper_list(self) -> None:
        items = parse_snapper_list(SAMPLE_SNAPPER_LIST)
        self.assertEqual(len(items), 3)
        self.assertEqual(items[1].snapshot_id, 1)
        self.assertEqual(items[1].description, "baseline-2026-12-27-0942")
        self.assertEqual(items[2].snapshot_id, 2)

    def test_rollback_requires_confirmation_and_rejects_zero(self) -> None:
        calls = []
        backend = RecoveryBackend(
            runner=lambda cmd: calls.append(cmd) or subprocess.CompletedProcess(cmd, 0, stdout="", stderr="")
        )
        with self.assertRaises(ValueError):
            backend.rollback_to(0, confirmed=True)

        blocked = backend.rollback_to(1, confirmed=False)
        self.assertEqual(blocked["status"], "confirmation_required")
        self.assertEqual(calls, [])

        ok = backend.rollback_to(1, confirmed=True)
        self.assertTrue(ok["ok"])
        self.assertEqual(calls[0][:2], ["pkexec", "snapper"])


if __name__ == "__main__":
    unittest.main()
