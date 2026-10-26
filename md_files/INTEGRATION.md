# Upstream integration

Source: https://github.com/Shrey-Parekh/ClassAi

Imported revision: `8d82d2b` (shallow clone, fetched 2026-10-26).
Original local baseline: `9f32426`.

The upstream `Faculty Part` / `Student Part` paths map to the existing
`faculty_part` / `student_part` folders. Upstream source changes, UI assets,
and fixes were imported; unchanged files already matched. Source data was not
overwritten. Syllabus Markdown differs only in line endings between repositories.

Local adaptations retain the root Docker stack, support Python 3.13, pass the
Ollama host URL to indexing, preserve student PDF input support in the canonical
indexer, normalize student metadata for citations, and share one reranker instance.
BGE reranking uses Sentence Transformers CrossEncoder with sigmoid, as supported
by the model card: https://huggingface.co/BAAI/bge-reranker-v2-m3.

Removed disconnected student TF-IDF/RAG implementations, source-rewriting model
switch scripts, unused faculty preprocessing/dual-encoder utilities, and duplicate
status/setup documentation. Existing tests and evaluation fixtures remain.

Data preservation is recorded in data-manifest.json (SHA-256 and byte count of all
12 original data files, including ignored PDFs). The original Git baseline retains
the removed tracked code for rollback. No collections or Docker volumes were reset.
The ignored .upstream-classai/ clone is retained for comparison and is excluded
from Docker builds.

## Upstream files integrated

- `faculty_part/config/chunking_config.py`
- `faculty_part/eval/metrics.py`
- `faculty_part/frontend/base.css`
- `faculty_part/frontend/chat.css`
- `faculty_part/frontend/chat.html`
- `faculty_part/frontend/chat.js`
- `faculty_part/frontend/index.html`
- `faculty_part/frontend/renderer.js`
- `faculty_part/frontend/signin.css`
- `faculty_part/frontend/signin.html`
- `faculty_part/frontend/signin.js`
- `faculty_part/frontend/style.css`
- `faculty_part/scripts/analyze_context_usage.py`
- `faculty_part/src/api/main.py`
- `faculty_part/src/chunking/document_chunker.py`
- `faculty_part/src/generation/answer_generator.py`
- `faculty_part/src/generation/prompt_templates.py`
- `faculty_part/src/retrieval/bge_reranker.py`
- `faculty_part/src/retrieval/hybrid_search.py`
- `faculty_part/src/retrieval/pipeline.py`
- `faculty_part/src/retrieval/query_understanding.py`
- `faculty_part/src/retrieval/scope_router.py`
- `faculty_part/src/utils/bm25_persistence.py`
- `faculty_part/src/utils/cache_manager.py`
- `faculty_part/src/utils/llm.py`
- `faculty_part/src/utils/rate_limiter.py`
- `student_part/ingest/index.py`
- `student_part/scripts/reset_db.py`

## Removed unused implementation files

- `faculty_part/src/utils/chunk_preprocessor.py`
- `faculty_part/src/utils/dual_encoder_embeddings.py`
- `faculty_part/src/utils/query_normalizer.py`
- `student_part/check_ml_units.py`
- `student_part/quick_test.py`
- `student_part/setup.py`
- `student_part/switch_embeddings.py`
- `student_part/switch_model.py`
- `student_part/test_system.py`
- `student_part/scripts/append_db.py`
- `student_part/src/analysis.py`
- `student_part/src/catalog.py`
- `student_part/src/config.py`
- `student_part/src/ingest.py`
- `student_part/src/local_ocr.py`
- `student_part/src/pdf_processing.py`
- `student_part/src/rag.py`
- `student_part/src/tavily_client.py`
- `student_part/src/vector_store.py`
- `student_part/src/__init__.py`
- `student_part/rag/chain.py`
- `student_part/rag/retriever.py`

Additional superseded helpers removed:

- `faculty_part/check_db.py`
- `student_part/check_db.py`
- `faculty_part/scripts/check_chunks.py`
- `faculty_part/optimize_ollama.ps1`

The LLM timeout is configurable (300 seconds by default) after the first live
Gemma request exceeded the upstream 120-second limit.

## Verification snapshot: 2026-10-26

- Original Git baseline: 10 tests passed, 7 failed. Integrated code: all 30 tests passed.
- Windows Python 3.13.6: runtime imports, pip dependency check, Python compilation,
  JavaScript/PowerShell syntax checks, and undefined-name checks passed.
- Both Docker images built using Python 3.13. The faculty image imports the app
  and passes pip check; both images exclude local .env files.
- The student image extracted all four source documents (including OCR) and
  produced 165 chunks, matching the local ingestion result.
- Qdrant contains 92 faculty chunks from three PDFs and 165 student chunks.
  Two faculty chunks were deliberately filtered as boilerplate/too short;
  no document or embedding failures occurred.
- Both collection BM25 indexes persisted successfully after the integer-ID fix.
- Live API health returned 200 with Qdrant/Ollama healthy. A signed-in live query
  returned all six Machine Learning units with the correct syllabus citation.
- All 12 original data files, including ignored PDFs, matched their saved SHA-256 hashes.

These are observed checks for this revision and PC, not performance or accuracy
benchmarks. The optional Gemini provider was not exercised against its remote API.
