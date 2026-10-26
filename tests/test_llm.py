from unittest.mock import Mock

from src.utils.llm import LLMClient


def test_configured_timeout_supports_slow_local_models(monkeypatch):
    monkeypatch.setenv("LLM_TIMEOUT_SECONDS", "420")
    monkeypatch.setenv("LLM_PROVIDER", "ollama")
    monkeypatch.setattr(LLMClient, "ping", lambda self: None)
    post = Mock(return_value=Mock(json=lambda: {"response": "A grounded answer"}))
    monkeypatch.setattr("src.utils.llm.requests.post", post)
    client = LLMClient()
    assert client.generate("Explain this policy") == "A grounded answer"
    assert post.call_args.kwargs["timeout"] == 420
