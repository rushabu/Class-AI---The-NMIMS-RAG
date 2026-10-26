# Contributing

Use the root README for architecture and INSTALL.md for runnable commands. Avoid
copying setup instructions or performance claims into additional status documents.

Install `requirements-dev.txt` in the project virtual environment. Run
`python -m pytest` and `python -m pip check` from the root after code changes.
Tests are under `faculty_part/tests/` and `tests/`; live service checks use
`scripts/health_check.py`. The checked-in evaluation queries under
`faculty_part/eval/golden/queries.jsonl` are fixtures, not measured accuracy claims.

Keep faculty and student source documents in their existing data directories.
Describe faculty documents in `faculty_part/data/metadata.json`. Never reset a
collection as part of a normal startup. Restart the API after indexing.

Update requirements.txt when adding a real import dependency, then verify the
resolver and refresh direct pins in requirements-lock.txt. Production requirements
include that same lock. Keep secrets and generated caches out of Git.
