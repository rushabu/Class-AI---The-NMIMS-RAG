import hashlib
import json
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import Mock

from qdrant_client import QdrantClient
from qdrant_client.models import Distance, PointStruct, VectorParams

from src.retrieval.hybrid_search import HybridSearchEngine
from src.retrieval.scope_router import ScopeRouter
from src.generation.answer_generator import AnswerGenerator
from src.utils.vector_db import VectorDBClient
from src.utils.bm25_persistence import BM25PersistenceManager
from rank_bm25 import BM25Okapi

ROOT = Path(__file__).resolve().parents[1]


def test_bm25_roundtrip_supports_faculty_integer_and_student_uuid_ids(tmp_path):
    persistence = BM25PersistenceManager(str(tmp_path))
    corpus = [["faculty", "policy"], ["student", "syllabus"]]
    ids = [123456789012345, "a7ac3963-ad85-5d02-9159-d2d34ab32b70"]
    assert persistence.save(BM25Okapi(corpus), corpus, ids)
    loaded = persistence.load()
    assert loaded is not None
    assert loaded[1:] == (corpus, ids)


def test_all_original_data_is_byte_identical():
    manifest = json.loads((ROOT / "md_files/data-manifest.json").read_text())
    for entry in manifest:
        path = ROOT / entry["path"]
        # Raw PDFs may be absent from a fresh Git checkout because they are ignored.
        if path.suffix.lower() == ".pdf" and not path.exists():
            continue
        data = path.read_bytes()
        assert len(data) == entry["size"], entry["path"]
        assert hashlib.sha256(data).hexdigest() == entry["sha256"], entry["path"]


def test_student_payload_retrieves_with_citable_metadata(tmp_path):
    client = QdrantClient(":memory:")
    client.create_collection("academic_rag", vectors_config=VectorParams(size=3, distance=Distance.COSINE))
    client.upsert("academic_rag", [PointStruct(id=1, vector=[1., 0., 0.], payload={
        "page_content": "Decision trees classify data using feature splits.",
        "metadata": {"source": "ML.md", "course_name": "Machine Learning", "chunk_type": "syllabus_unit"},
    })])
    db = VectorDBClient.__new__(VectorDBClient)
    db.client = client
    engine = HybridSearchEngine(db, "academic_rag")
    hits = engine._dense_search([1., 0., 0.], 5)
    assert len(hits) == 1
    assert hits[0].metadata["source"] == "ML.md"
    generator = AnswerGenerator.__new__(AnswerGenerator)
    sources = generator._extract_sources([{"text": hits[0].content, "metadata": hits[0].metadata}])
    assert sources[0]["doc_id"] == "ML.md"
    assert sources[0]["title"] == "Machine Learning"
    client.close()


def test_role_restrictions_cannot_be_overridden_by_scope():
    router = ScopeRouter.__new__(ScopeRouter)
    router.logger = Mock()
    router._retrieve_student_only = Mock(return_value={"chunks": []})
    router._retrieve_faculty_only = Mock(return_value={"chunks": []})
    router._retrieve_both_merged = Mock(return_value={"chunks": []})
    router.retrieve("leave policy", "student", "faculty")
    router.retrieve("leave policy", "unknown", "both")
    assert router._retrieve_student_only.call_count == 2
    router._retrieve_faculty_only.assert_not_called()
    router._retrieve_both_merged.assert_not_called()
