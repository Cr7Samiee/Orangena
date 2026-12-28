import json
import subprocess
import sys
import tempfile
import threading
import unittest
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

from assistant_backend import AssistantBackend, AssistantConfig, redact_sensitive


class TestAssistantBackend(unittest.TestCase):
    def setUp(self) -> None:
        self.tmpdir = tempfile.TemporaryDirectory()
        self.audit_log = Path(self.tmpdir.name) / "audit.log"
        # Use unused local ports so Ollama and llama.cpp are unreachable by default
        self.config = AssistantConfig(
            ollama_url="http://127.0.0.1:59999",
            llama_cpp_url="http://127.0.0.1:59998",
            cloud_enabled=False,
            audit_log_path=self.audit_log,
        )
        self.backend = AssistantBackend(self.config)

    def tearDown(self) -> None:
        self.tmpdir.cleanup()

    def test_no_model_offline_status_and_cloud_disabled(self) -> None:
        status = self.backend.status_summary()
        self.assertFalse(status["ollama_available"])
        self.assertFalse(status["llama_cpp_available"])
        self.assertFalse(status["llama_available"])
        self.assertEqual(status["models"], [])
        self.assertFalse(status["cloud_enabled"])
        self.assertIn("Offline", status["mode"])

        resp = self.backend.handle_prompt("hello")
        self.assertIn("No local AI model is installed", resp["reply"])
        self.assertIsNone(resp["proposal"])

    def test_voice_status_and_offline_conversation(self) -> None:
        status = self.backend.status_summary()
        self.assertIn("tts_available", status)
        self.assertIn("stt_available", status)
        self.assertIn("microphone_available", status)

        help_resp = self.backend.handle_prompt("what can you do")
        self.assertIn("open allowlisted apps", help_resp["reply"])
        self.assertIsNone(help_resp["proposal"])

        time_resp = self.backend.handle_prompt("what time is it")
        self.assertIn("local time", time_resp["reply"])

        self.assertFalse(self.backend.speak_text("")["ok"])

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

    def test_ollama_llama_chat_and_redaction(self) -> None:
        received_payloads = []

        class MockOllama(BaseHTTPRequestHandler):
            def log_message(self, format, *args):
                return

            def do_GET(self):
                if self.path == "/api/tags":
                    body = json.dumps({
                        "models": [{"name": "mistral:latest"}, {"name": "llama3.2:latest"}]
                    }).encode("utf-8")
                    self.send_response(200)
                    self.send_header("Content-Type", "application/json")
                    self.end_headers()
                    self.wfile.write(body)

            def do_POST(self):
                if self.path == "/api/chat":
                    length = int(self.headers.get("Content-Length", "0"))
                    data = json.loads(self.rfile.read(length).decode("utf-8"))
                    received_payloads.append(data)
                    body = json.dumps({
                        "message": {"role": "assistant", "content": "Hello from local Llama 3.2!"}
                    }).encode("utf-8")
                    self.send_response(200)
                    self.send_header("Content-Type", "application/json")
                    self.end_headers()
                    self.wfile.write(body)

        server = HTTPServer(("127.0.0.1", 0), MockOllama)
        port = server.server_address[1]
        thread = threading.Thread(target=server.serve_forever, daemon=True)
        thread.start()
        try:
            cfg = AssistantConfig(
                ollama_url=f"http://127.0.0.1:{port}",
                llama_cpp_url="http://127.0.0.1:59998",
                cloud_enabled=False,
                audit_log_path=self.audit_log,
            )
            backend = AssistantBackend(cfg)
            status = backend.status_summary()
            self.assertTrue(status["llama_available"])
            self.assertEqual(status["active_model"], "llama3.2:latest")

            resp = backend.handle_prompt("Explain Btrfs with token=supersecret123")
            self.assertEqual(resp["reply"], "Hello from local Llama 3.2!")
            self.assertEqual(resp["model"], "llama3.2:latest")
            self.assertEqual(resp["backend"], "ollama")
            sent_user_msg = received_payloads[0]["messages"][-1]["content"]
            self.assertNotIn("supersecret123", sent_user_msg)
            self.assertIn("[REDACTED]", sent_user_msg)
        finally:
            server.shutdown()
            server.server_close()

    def test_llama_cpp_server_chat(self) -> None:
        class MockLlamaCpp(BaseHTTPRequestHandler):
            def log_message(self, format, *args):
                return

            def do_GET(self):
                if self.path == "/v1/models":
                    body = json.dumps({"data": [{"id": "llama-3.1-8b-instruct.gguf"}]}).encode("utf-8")
                    self.send_response(200)
                    self.send_header("Content-Type", "application/json")
                    self.end_headers()
                    self.wfile.write(body)

            def do_POST(self):
                if self.path == "/v1/chat/completions":
                    body = json.dumps({
                        "choices": [{"message": {"role": "assistant", "content": "Reply from llama.cpp"}}]
                    }).encode("utf-8")
                    self.send_response(200)
                    self.send_header("Content-Type", "application/json")
                    self.end_headers()
                    self.wfile.write(body)

        server = HTTPServer(("127.0.0.1", 0), MockLlamaCpp)
        port = server.server_address[1]
        thread = threading.Thread(target=server.serve_forever, daemon=True)
        thread.start()
        try:
            cfg = AssistantConfig(
                ollama_url="http://127.0.0.1:59999",
                llama_cpp_url=f"http://127.0.0.1:{port}",
                cloud_enabled=False,
                audit_log_path=self.audit_log,
            )
            backend = AssistantBackend(cfg)
            resp = backend.handle_prompt("Hi llama.cpp")
            self.assertEqual(resp["reply"], "Reply from llama.cpp")
            self.assertEqual(resp["backend"], "llama.cpp")
            self.assertEqual(resp["model"], "llama-3.1-8b-instruct.gguf")
        finally:
            server.shutdown()
            server.server_close()

    def test_wake_phrase_and_open_app_intent(self) -> None:
        launched = []
        resp = self.backend.handle_prompt(
            "ok orangena please enter konsole",
            launcher=lambda cmd: launched.append(cmd),
        )
        self.assertEqual(launched, [["konsole"]])
        self.assertEqual(resp["launched_app"], "Konsole")
        self.assertIn("Opening Konsole", resp["reply"])

        launched.clear()
        resp2 = self.backend.handle_prompt(
            "hey orangena open files",
            launcher=lambda cmd: launched.append(cmd),
        )
        self.assertEqual(launched, [["dolphin"]])
        self.assertEqual(resp2["launched_app"], "Dolphin Files")

        with self.assertRaises(ValueError):
            self.backend.build_proposal("open_app", "rm -rf /")


if __name__ == "__main__":
    unittest.main()