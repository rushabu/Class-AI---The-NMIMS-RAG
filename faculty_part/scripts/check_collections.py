"""Read-only inspection of the configured faculty/student Qdrant collections."""
import os
from pathlib import Path
from dotenv import load_dotenv
from qdrant_client import QdrantClient

load_dotenv(Path(__file__).resolve().parents[1] / ".env")


def check_collections():
    client = QdrantClient(url=os.getenv("QDRANT_URL", "http://localhost:6333"), api_key=os.getenv("QDRANT_API_KEY") or None)
    ready = True
    dimensions = []
    try:
        for role, key, default in (("faculty", "FACULTY_COLLECTION_NAME", "faculty_chunks"), ("student", "STUDENT_COLLECTION_NAME", "academic_rag")):
            name = os.getenv(key, default)
            if not client.collection_exists(name):
                print(f"MISSING {role}: {name}; run the relevant indexer (INSTALL.md)")
                ready = False
                continue
            info = client.get_collection(name)
            count = client.count(name).count
            dimensions.append(info.config.params.vectors.size)
            print(f"{role}: {name}, {count} chunks, {dimensions[-1]} dimensions, {info.status}")
            ready = ready and count > 0
        if len(set(dimensions)) > 1:
            print("ERROR: collection embedding dimensions differ")
            ready = False
        return ready
    finally:
        client.close()


if __name__ == "__main__":
    raise SystemExit(0 if check_collections() else 1)
