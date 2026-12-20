#!/usr/bin/env bash
# Stop and remove the app container (Mac and Linux).
set -euo pipefail

docker rm -f pm-app
