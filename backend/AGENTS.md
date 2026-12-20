# Backend

FastAPI app managed with uv (Python 3.14). Runs in Docker via the root `Dockerfile` on port 8000.

## Structure

- `pyproject.toml`, `uv.lock` - dependencies (`fastapi`, `uvicorn`; dev: `pytest`, `httpx`)
- `app/main.py` - FastAPI app. API routes live under `/api`; static files from `app/static` are mounted at `/` last, so API routes take precedence
- `app/static/index.html` - placeholder hello world page that calls `/api/health` (to be replaced by the Next.js export)
- `tests/` - pytest tests using FastAPI `TestClient`

## Routes

- `GET /api/health` - returns `{"status": "ok"}`

## Commands (run in `backend/`)

- `uv sync` - install dependencies
- `uv run pytest` - run tests
- `uv run uvicorn app.main:app --reload` - local dev server on port 8000
