# Starting ClassAI After a Restart

## Every time you want to run the project

Open PowerShell in the project folder and run:

```powershell
docker-compose up -d
```

That's it. Wait ~30 seconds and go to http://localhost:8000

---

## To stop it when you're done

```powershell
docker-compose down
```

---

## To check if everything is running fine

```powershell
.\health_check.ps1
```

---

## One-time only commands (already done, don't repeat)

These were run during initial setup. Only run again if you wipe Docker or switch laptops:

```powershell
# Pull Ollama models
ollama pull gemma3:12b
ollama pull bge-m3

# Index faculty documents
docker-compose exec faculty_api python scripts/ingest_new.py --input data/raw --metadata data/metadata.json

# Index student documents
docker-compose --profile indexing run --rm student_indexer
```

---

## Login credentials

| Role    | Email                  | Password |
|---------|------------------------|----------|
| Student | student@nmims.edu      | demo123  |
| Faculty | faculty@nmims.edu      | demo123  |
| Admin   | admin@nmims.edu        | demo123  |
