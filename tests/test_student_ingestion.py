from pathlib import Path

import fitz
import pytest
from langchain_core.documents import Document

from ingest.extract import extract_all, extract_document
from ingest.chunker import chunk_documents
from ingest.index import chunk_id

ROOT = Path(__file__).resolve().parents[1]


def test_existing_markdown_preserves_units_and_questions():
    syllabus = extract_document(str(ROOT / "student_part/data/syllabus/SVKM_NMIMS_Complete_Syllabus.md"))
    chunks = chunk_documents(syllabus)
    ml_units = [c.metadata["unit_number"] for c in chunks
                if c.metadata.get("course_name") == "Machine Learning"
                and c.metadata.get("chunk_type") == "syllabus_unit"]
    assert len(ml_units) >= 5
    assert len(ml_units) == len(set(ml_units))
    papers = extract_all(str(ROOT / "student_part/data/question_papers"))
    assert len(papers) == 2
    assert all(doc.metadata["type"] == "question_paper" for doc in papers)
    assert any(c.metadata.get("chunk_type") == "question" for c in chunk_documents(papers))


def test_pdf_syllabus_is_not_misclassified_by_word_question(tmp_path):
    path = tmp_path / "syllabus.pdf"
    with fitz.open() as pdf:
        page = pdf.new_page()
        page.insert_text((72, 72), "Machine Learning syllabus. Question answering and classification are topics.")
        pdf.save(path)
    docs = extract_document(str(path))
    assert docs[0].metadata["type"] == "syllabus"
    assert "Machine Learning" in docs[0].page_content
    assert chunk_documents(docs)


def test_bad_input_fails_visibly(tmp_path):
    bad = tmp_path / "broken.pdf"
    bad.write_bytes(b"not a PDF")
    with pytest.raises(RuntimeError, match="Cannot extract"):
        extract_document(str(bad))


def test_chunk_ids_survive_container_path_changes():
    metadata = {"source": "paper.md", "type": "question_paper", "chunk_index": 1}
    local = Document(page_content="Explain decision trees", metadata={**metadata, "filepath": "C:/data/paper.md"})
    docker = Document(page_content=local.page_content, metadata={**metadata, "filepath": "/app/data/paper.md"})
    assert chunk_id(local) == chunk_id(docker)
    docker.page_content = "Explain neural networks"
    assert chunk_id(local) != chunk_id(docker)
