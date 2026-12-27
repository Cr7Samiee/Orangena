import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

from assistant_backend import AssistantBackend, AssistantConfig, redact_sensitive


class TestAssistantBackend(unittest.TestCase):
    def setUp(self) -> None:
        self.tmpdir = tempfile.TemporaryDirectory()
        self.audit_log = Path(self.tmpdir.name) / "audit.log"
        # Use an unused local port so Ollama is guaranteed unreachable
        self.config = AssistantConfig(
            ollama_url="http://127.0.0.1:59999",
            cloud_enabled=False,
            audit_log_path=self.audit_log,
        )
        self.backend = AssistantBackend(self.config)

    def tearDown(self) -> None:
        self.tmpdir.cleanup()

    def test_no_model_offline_status_and_cloud_disabled(self) -> None:
        status = self.backend.status_summary()
        self.assertFalse(status["ollama_available"])
        self.assertEqual(status["models"], [])
        self.assertFalse(status["cloud_enabled"])
        self.assertIn("Offline", status["mode"])

        resp = self.backend.handle_prompt("hello")
        self.assertIn("No local AI model is installed", resp["reply"])
        self.assertIsNone(resp["proposal"])

    def test_rejects_unallowlisted_tool(self) -> None:
        with self.assertRaises(ValueError):
            self.backend.build_proposal("arbitrary_shell")

    def test_privileged_proposal_requires_confirmation_and_logs(self) -> None:
        proposal = self.backend.build_proposal("propose_snapshot", "test-snap")
        self.assertTrue(proposal.requires_confirmation)
        self.assertFalse(proposal.approved)

        blocked = self.backend.execute_proposal(proposal)
        self.assertFalse(blocked["ok"])
        self.assertEqual(blocked["status"], "confirmation_required")

        proposal.approved = True
        executed = self.backend.execute_proposal(
            proposal,
            runner=lambda cmd: subprocess.CompletedProcess(cmd, 0, stdout="2\n", stderr=""),
        )
        self.assertTrue(executed["ok"])
        self.assertEqual(executed["status"], "executed")

        lines = self.audit_log.read_text(encoding="utf-8").strip().splitlines()
        self.assertEqual(len(lines), 2)
        self.assertEqual(json.loads(lines[0])["status"], "blocked_unconfirmed")
        self.assertEqual(json.loads(lines[1])["status"], "executed")

    def test_redact_sensitive_strips_secrets(self) -> None:
        raw = "token=my-secret-value and sk-1234567890abcdef1234"
        redacted = redact_sensitive(raw)
        self.assertNotIn("my-secret-value", redacted)
        self.assertNotIn("sk-1234567890abcdef1234", redacted)
        self.assertIn("[REDACTED]", redacted)
        self.assertIn("[REDACTED_API_KEY]", redacted)


if __name__ == "__main__":
    unittest.main()
