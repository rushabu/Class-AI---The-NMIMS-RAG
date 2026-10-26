"""Prepare local/Docker demo accounts without overwriting configured accounts."""
import argparse
import os
from pathlib import Path

import bcrypt
from dotenv import dotenv_values, set_key

ROOT = Path(__file__).resolve().parents[1]


def configure(password: str = "demo123") -> None:
    local_path = ROOT / "faculty_part/.env"
    if not local_path.exists():
        local_path.write_bytes((ROOT / ".env.local").read_bytes())
    student_path = ROOT / "student_part/.env"
    if not student_path.exists():
        student_path.write_bytes((ROOT / ".env.local").read_bytes())
    if os.name == "nt":
        candidates = [Path.home() / "AppData/Local/Programs/Tesseract-OCR/tesseract.exe",
                      Path(os.getenv("ProgramFiles", "C:/Program Files")) / "Tesseract-OCR/tesseract.exe"]
        for candidate in candidates:
            if candidate.exists():
                for env_path in (local_path, student_path):
                    if not dotenv_values(env_path).get("TESSERACT_PATH"):
                        set_key(str(env_path), "TESSERACT_PATH", candidate.as_posix(), quote_mode="always")
                break
    accounts = dotenv_values(local_path)
    for role in ("student", "faculty", "admin"):
        key = f"DEMO_USER_{role.upper()}"
        account = accounts.get(key)
        if not account:
            hashed = bcrypt.hashpw(password.encode(), bcrypt.gensalt()).decode()
            account = f"{role}@nmims.edu:{hashed}:{role}:{role.title()} Demo"
            set_key(str(local_path), key, account, quote_mode="always")
        if not dotenv_values(ROOT / ".env.docker").get(key):
            set_key(str(ROOT / ".env.docker"), key, account, quote_mode="always")
    print("Demo configuration ready. Existing accounts were preserved.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--password", default="demo123", help="Password for missing demo accounts only")
    configure(parser.parse_args().password)
