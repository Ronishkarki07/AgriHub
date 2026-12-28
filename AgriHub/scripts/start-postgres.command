#!/bin/zsh
set -e
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
export HOMEBREW_NO_AUTO_UPDATE=1
pgbin="$(brew --prefix postgresql@16)/bin"

echo "brew services start postgresql@16"
brew services start postgresql@16

for attempt in {1..30}; do
  if "$pgbin/pg_isready" -q -h 127.0.0.1 -p 5432; then
    "$pgbin/psql" -X -w -h 127.0.0.1 -p 5432 -d postgres -c "SHOW server_version;"
    exit 0
  fi
  sleep 1
done
echo "PostgreSQL did not start. Check brew services info postgresql@16."
exit 1
