import asyncio
import json
from unittest.mock import Mock

import bcrypt
import pytest
from fastapi.testclient import TestClient

from src.api import main as api
from src.utils.cache_manager import CacheManager
from src.utils.conversation_manager import ConversationManager
from src.utils.rate_limiter import RateLimiter


@pytest.fixture
def client(monkeypatch, tmp_path):
    hashed = bcrypt.hashpw(b"test-password", bcrypt.gensalt()).decode()
    monkeypatch.setattr(api, "DEMO_USERS", {
        "staff@example.test": {"password_hash": hashed, "role": "faculty", "name": "Test Faculty"},
    })
    monkeypatch.setattr(api, "active_tokens", {})
    monkeypatch.setattr(api, "rate_limiter", RateLimiter(100, 60))
    monkeypatch.setattr(api, "llm_semaphore", asyncio.Semaphore(3))
    monkeypatch.setattr(api, "cache_manager", CacheManager(str(tmp_path / "cache")))
    monkeypatch.setattr(api, "conversation_manager", ConversationManager(str(tmp_path / "conversations")))
    monkeypatch.setattr(api, "scope_router", Mock(retrieve=Mock(return_value={
        "chunks": [{"text": "A cited policy", "score": 0.9, "metadata": {"source": "policy.pdf"}}],
        "metadata": {}, "intent": "general", "domain": "policies",
    })))
    monkeypatch.setattr(api, "answer_generator", Mock(generate=Mock(return_value={
        "confidence": "high", "structured": {"title": "Policy", "sections": []},
        "sources": [{"doc_id": "policy", "title": "Policy", "date": "", "applies_to": ""}],
        "chunks_used": 1,
    })))
    # No lifespan context: these contract tests do not download/load models.
    return TestClient(api.app)


def signin(client):
    response = client.post("/api/auth/signin", json={"email": "staff@example.test", "password": "test-password"})
    assert response.status_code == 200
    return {"Authorization": "Bearer " + response.json()["token"]}


def test_signin_role_is_server_owned_and_signout_revokes_token(client):
    response = client.post("/api/auth/signin", json={
        "email": "staff@example.test", "password": "test-password", "role": "admin",
    })
    assert response.json()["role"] == "faculty"
    token = response.json()["token"]
    assert token in api.active_tokens
    assert client.post("/api/auth/signout", headers={"Authorization": "Bearer " + token}).status_code == 200
    assert token not in api.active_tokens
    assert client.post("/api/auth/signin", json={"email": "staff@example.test", "password": "wrong"}).status_code == 401


def test_json_and_sse_return_the_same_cited_result(client):
    headers = signin(client)
    body = {"query": "Explain the leave policy", "scope": "faculty", "top_k": 5}
    result = client.post("/query", json=body, headers=headers)
    assert result.status_code == 200
    streamed = client.post("/query", json={**body, "stream": True}, headers=headers)
    assert streamed.status_code == 200
    events = streamed.text.split("\n\n")
    result_event = next(event for event in events if event.startswith("event: result\n"))
    assert json.loads(result_event.split("data: ", 1)[1]) == result.json()
    assert "event: done" in streamed.text
    assert result.json()["sources"][0]["title"] == "Policy"


def test_cache_keeps_staff_and_student_scopes_separate(client):
    headers = signin(client)
    for scope in ("faculty", "student", "faculty"):
        assert client.post("/query", headers=headers, json={"query": "Explain policy", "scope": scope}).status_code == 200
    assert api.scope_router.retrieve.call_count == 2


def test_query_validation_and_frontend_assets(client):
    assert client.post("/query", json={"query": "x"}).status_code == 400
    for path in ("/", "/signin", "/chat", "/static/base.css", "/static/chat.js"):
        assert client.get(path).status_code == 200
