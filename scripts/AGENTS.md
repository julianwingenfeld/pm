# Scripts

Start and stop the app as a Docker container named `pm-app` on port 8000.

- `start.sh` (Mac/Linux), `start.ps1` (Windows): build the `pm-app` image from the project root, replace any existing container, and run it detached with `--env-file .env`, `-p 8000:8000`, and the named volume `pm-data` mounted at `/app/data`
- `stop.sh` (Mac/Linux), `stop.ps1` (Windows): stop and remove the container (the `pm-data` volume is kept)

Requires Docker and a `.env` file in the project root.
