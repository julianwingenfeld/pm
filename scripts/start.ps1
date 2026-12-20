# Start the app container (Windows).
$root = Split-Path $PSScriptRoot -Parent

docker build -t pm-app $root
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

docker rm -f pm-app *> $null
docker run -d --name pm-app --env-file (Join-Path $root ".env") -p 8000:8000 -v pm-data:/app/data pm-app
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "Running at http://localhost:8000"
