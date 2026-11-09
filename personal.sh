#!/bin/sh
# Личная сборка NagramXF собирается в GitHub Actions этого репозитория (.github/workflows/build.yml).
# personal.sh запускает её сейчас, не дожидаясь расписания, и ждёт результата.
set -eu
GH=oviron/NagramXF-personal
gh workflow run build.yml -R "$GH"
sleep 5
RUN=$(gh run list -R "$GH" -w build.yml -L 1 --json databaseId --jq '.[0].databaseId')
gh run watch "$RUN" -R "$GH" --exit-status
gh release list -R "$GH" -L 1
