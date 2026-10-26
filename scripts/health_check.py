"""Read-only checks shared by PowerShell and shell launchers."""
import argparse
import json
import sys
from urllib.error import URLError
from urllib.request import urlopen


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--api", default="http://localhost:8000")
    parser.add_argument("--qdrant", default="http://localhost:6333")
    parser.add_argument("--ollama", default="http://localhost:11434")
    args = parser.parse_args()
    failed = False
    for name, url in (("Qdrant", args.qdrant + "/readyz"),
                      ("Ollama", args.ollama + "/api/tags"),
                      ("API", args.api + "/health")):
        try:
            with urlopen(url, timeout=15) as response:
                body = response.read().decode()
            if name == "API" and json.loads(body).get("status") != "healthy":
                raise ValueError("API reports degraded dependencies")
            print(f"OK {name}: {url}")
        except (URLError, ValueError, OSError) as error:
            print(f"FAIL {name}: {error}")
            failed = True
    print("Qdrant dashboard: " + args.qdrant + "/dashboard")
    return int(failed)


if __name__ == "__main__":
    sys.exit(main())
