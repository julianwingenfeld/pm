# Project Plan

Each part has a checklist of substeps, tests, and success criteria. Check off items as they are completed. Parts marked "user sign-off" must not proceed until the user approves.

## Key design decisions

- **Single container, single port.** FastAPI serves the API under `/api/*` and the statically exported Next.js site at `/`. The container listens on port 8000.
- **Static frontend.** Next.js uses `output: "export"`. The build output (`frontend/out`) is copied into the image and mounted with FastAPI `StaticFiles(html=True)`.
- **Multi-stage Dockerfile.** A Node stage builds the frontend, then a Python stage uses `uv` to install backend dependencies and run `uvicorn`.
- **Auth.** `POST /api/login` checks the hardcoded credentials (`user` / `password`) and stores the username in a signed session cookie (Starlette `SessionMiddleware`). `POST /api/logout` clears it, and `GET /api/me` returns the current user. Board endpoints return 401 without a session.
- **Persistence.** SQLite file in a `data/` directory, mounted as a Docker volume so it survives restarts. Tables are created and the `user` row is seeded on startup if missing.
- **Board API.** `GET /api/board` returns the whole board and `PUT /api/board` replaces it. The frontend sends the full board after every change. This keeps the API minimal and matches how the AI returns updates.
- **AI.** Uses the OpenAI Python SDK pointed at OpenRouter (`base_url="https://openrouter.ai/api/v1"`) with model `openai/gpt-oss-120b`, reading `OPENROUTER_API_KEY` from `.env`. Structured Outputs come from a Pydantic model passed as a JSON schema.
- **Testing.** Backend uses pytest with FastAPI `TestClient` and a temporary SQLite file per test. Frontend uses Vitest for units and Playwright for e2e (against the running container from Part 3 onward). AI calls are mocked in tests except the explicit connectivity test.

## Part 1: Plan

- [x] Review existing frontend code
- [x] Create `frontend/AGENTS.md` describing the existing frontend
- [x] Expand this document with substeps, tests, and success criteria
- [x] User reviews and approves the plan (user sign-off)

Success criteria: user has approved this plan.

## Part 2: Scaffolding

- [x] `backend/` as a uv project (`pyproject.toml`) with `fastapi`, `uvicorn`; dev deps `pytest`, `httpx`
- [ ] Generate `backend/uv.lock` (blocked: TLS to files.pythonhosted.org fails on this network)
- [x] `backend/app/main.py`: FastAPI app with `GET /api/health` returning `{"status": "ok"}`, and a static `hello world` HTML page served at `/` from a placeholder static directory
- [x] `Dockerfile` at project root (Python stage only for now) using `uv sync --frozen` and running `uvicorn` on port 8000
- [x] `.dockerignore` (exclude `node_modules`, `.venv`, `.next`, `out`, `data`, `.env`, test outputs)
- [x] `scripts/start.sh` (Mac/Linux) and `scripts/start.ps1` (Windows): build the image, then run the container detached with `--env-file .env`, `-p 8000:8000`, and the named volume `pm-data` at `/app/data`
- [x] `scripts/stop.sh` and `scripts/stop.ps1`: stop and remove the container
- [x] Update `scripts/AGENTS.md` and `backend/AGENTS.md`
- [x] Minimal root `README.md` with start/stop instructions
- [ ] Run pytest and the manual container checks below

Tests:
- pytest: `GET /api/health` returns 200 and `{"status": "ok"}`; `GET /` returns HTML containing "hello world"
- Manual: run the start script, open `http://localhost:8000` to see the hello world page, `curl http://localhost:8000/api/health` returns ok, the stop script removes the container

Success criteria: one command starts the container on each OS, and both the static page and the API call work.

## Part 3: Add in Frontend

- [ ] Set `output: "export"` in `frontend/next.config.ts`; confirm `npm run build` produces `frontend/out`
- [ ] Add a Node build stage to the Dockerfile; copy `out/` into the Python stage and serve it at `/` (replacing the hello world page)
- [ ] Make sure `/api/*` routes take precedence over static files
- [ ] Add card editing (title and details) to `KanbanCard`, since the business requirements need it and the demo lacks it
- [ ] Point Playwright at the container (`baseURL` configurable via env, default `http://127.0.0.1:8000`) while keeping the dev server option
- [ ] Add `test-results/` and `playwright-report/` to `frontend/.gitignore` and untrack `frontend/test-results/.last-run.json`

Tests:
- Vitest: existing tests pass; new tests for editing a card (save and cancel)
- Playwright against the container: board loads at `/`, add card, edit card, delete card, rename column, drag between columns, reorder within a column
- pytest: `GET /` returns the exported `index.html`; `/api/health` still works

Success criteria: the start script serves the Kanban demo at `http://localhost:8000/` and all unit and e2e tests pass.

## Part 4: Fake user sign in

- [ ] Backend: add `SessionMiddleware` (secret from env with a dev default); `POST /api/login`, `POST /api/logout`, `GET /api/me`
- [ ] Frontend: on load, call `/api/me`; show a login form if unauthenticated, otherwise show the board
- [ ] Login form (username, password, purple submit button) with an error message on bad credentials
- [ ] Logout button in the board header
- [ ] Frontend dev workflow: Next.js dev server proxies or rewrites `/api` to the backend (dev only; not used in the static export)

Tests:
- pytest: login succeeds with correct credentials and sets a cookie; wrong credentials return 401; `/api/me` returns 401 before login and the username after; logout clears the session
- Vitest: login form renders, submits credentials, shows the error on failure; board is shown when `/api/me` succeeds (fetch mocked)
- Playwright: visiting `/` shows the login form; a bad login shows an error; a good login shows the board; reload keeps you logged in; logout returns to the login form

Success criteria: the board is only reachable after logging in as `user` / `password`, and logout works.

## Part 5: Database modeling (user sign-off)

- [ ] Write `docs/DATABASE.md` proposing the schema and approach:
  - `users (id INTEGER PK, username TEXT UNIQUE NOT NULL, created_at)`
  - `boards (id INTEGER PK, user_id INTEGER UNIQUE REFERENCES users(id), data TEXT NOT NULL /* BoardData JSON */, updated_at)`
  - The board is stored as one JSON document in the same `BoardData` shape the frontend uses (`columns` with `cardIds`, plus `cards` by id). Reads and writes are whole-board.
  - `UNIQUE(user_id)` enforces one board per user for the MVP while allowing multiple users
  - New users get a board seeded with the default 5 columns and no cards (or the demo cards; to be decided at sign-off)
  - Access with the standard library `sqlite3` module; database file at `data/app.db`, created on startup if missing
- [ ] Include an example JSON board document in the doc
- [ ] User reviews and approves (user sign-off)

Success criteria: user has approved `docs/DATABASE.md`.

## Part 6: Backend

- [ ] `backend/app/db.py`: connect, create tables if missing, seed `user` and their board
- [ ] Pydantic models mirroring `Card`, `Column`, `BoardData`
- [ ] `GET /api/board`: returns the current user's board
- [ ] `PUT /api/board`: validates and saves the board, returns it
- [ ] Validation: every `cardIds` entry exists in `cards`, every card appears in exactly one column, column count is fixed at 5
- [ ] Database path configurable via env so tests can use a temporary file

Tests (pytest):
- Database file and tables are created when missing; the seed is idempotent
- `GET /api/board` returns 401 without a session and the seeded board with one
- `PUT /api/board` saves and persists across a new client or app instance
- Invalid boards (unknown card id, duplicate card, wrong column count, malformed body) return 422
- Users are isolated (a second user inserted directly does not see the first user's board)

Success criteria: all backend tests pass, and the board survives a container restart.

## Part 7: Frontend + Backend

- [ ] `src/lib/api.ts`: `getBoard()`, `saveBoard(board)`
- [ ] `KanbanBoard` loads the board from the API after login (with a simple loading state) instead of using `initialData`
- [ ] Every mutation (move, rename, add, edit, delete) updates local state and then `PUT`s the full board
- [ ] Debounce column-title saves so they don't fire on every keystroke
- [ ] Show a small error message if a save fails

Tests:
- Vitest: board renders from mocked API data; each mutation calls `saveBoard` with the expected board
- Playwright against the container: make each kind of change, reload, and verify it persisted; restart the container (stop and start scripts) and verify the data is still there
- pytest suite still passes

Success criteria: the Kanban is fully persistent per user and all tests pass.

## Part 8: AI connectivity

- [ ] Add the `openai` dependency; `backend/app/ai.py` with a client configured for OpenRouter and model `openai/gpt-oss-120b`
- [ ] Pass `.env` into the container (already handled by `--env-file` in the start scripts)
- [ ] Temporary or dev endpoint `GET /api/ai/test`, which asks "What is 2+2?" and returns the reply

Tests:
- pytest (unit): the client is configured with the OpenRouter base URL and model (AI mocked)
- pytest (integration, skipped when `OPENROUTER_API_KEY` is unset): the real call to "What is 2+2?" returns text containing "4"
- Manual: `curl http://localhost:8000/api/ai/test` inside the running container returns an answer containing 4

Success criteria: a real round trip to OpenRouter works from inside the container.

## Part 9: AI with board context and Structured Outputs

- [ ] `POST /api/chat` with body `{ message, history: [{role, content}] }`, authenticated
- [ ] Build the prompt: a system prompt explaining the board format and rules, the current board JSON, the history, and the new message
- [ ] Structured Output schema (Pydantic): `{ reply: str, board: BoardData | null }`, where `board` is the full updated board when the AI chooses to change it
- [ ] If `board` is present, validate it with the same rules as `PUT /api/board` and save it; if it is invalid, return the reply without applying the update
- [ ] Response: `{ reply, board }`, where `board` is the saved board or null
- [ ] Remove the `/api/ai/test` endpoint, or keep it if still useful

Tests (pytest, AI mocked):
- The prompt includes the current board JSON, history, and message
- Reply-only response leaves the database unchanged and returns `board: null`
- Response with a board update saves it and returns it
- Invalid AI board is not saved
- 401 without a session
- Integration test (skipped without a key): ask the AI to add a card to Backlog and verify the returned board contains it

Success criteria: chat replies work, and the AI can create, edit, and move one or more cards through structured output, with changes saved.

## Part 10: AI chat sidebar

- [ ] `ChatSidebar` component: collapsible right-hand panel with a message list, input, and send button (purple), styled with the project color scheme
- [ ] Conversation history kept in client state and sent with each request
- [ ] Loading indicator while waiting for the AI
- [ ] When the response includes `board`, replace the board state so the UI refreshes immediately
- [ ] Layout works alongside the 5-column board on desktop widths

Tests:
- Vitest (fetch mocked): sending a message shows the user and assistant messages; history is sent on later messages; a response with `board` updates the rendered board; loading and error states
- Playwright against the container with the real AI (skipped without a key): ask the AI to create a card and see it appear on the board without reloading; reload and confirm it persisted

Success criteria: the user can chat with the AI in the sidebar, and AI-driven board changes appear instantly and persist.
