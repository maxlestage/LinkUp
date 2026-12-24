#!/bin/sh
# Les migrations, contre une vraie base SQLite : migrer une base vide crée toutes les
# tables, et migrer une seconde fois ne rejoue rien.
set -eu

folder=$(cd "$(dirname "$0")/../.." && pwd)
name="migrations-test.db"
database="$folder/data/$name"
[ ! -e "$database" ] || { echo "$database existe déjà : ce test l'effacerait" >&2; exit 1; }

export DATABASE_URL="sqlite://data/$name"
trap 'rm -f "$database" "$database-wal" "$database-shm"' EXIT

ask() { sqlite3 "$database" "$1"; }

mkdir -p "$folder/data"
facile db:migrate "$folder"
[ -f "$database" ] || { echo "la base n'a pas été créée : $database" >&2; exit 1; }

for table in profiles email_checks follows friendships blocks groups group_members posts post_tags media media_contents \
  reactions saved_posts shares comments notifications notification_preferences conversations \
  conversation_members messages reports moderation_decisions boards board_members pins \
  payments payment_events; do
  found=$(ask "SELECT count(*) FROM sqlite_master WHERE type = 'table' AND name = '$table'")
  [ "$found" = "1" ] || { echo "la table $table manque" >&2; exit 1; }
done

first=$(ask "SELECT count(*) FROM facile_migrations")
[ "$first" -ge 1 ] || { echo "aucune migration n'est retenue" >&2; exit 1; }

facile db:migrate "$folder"
second=$(ask "SELECT count(*) FROM facile_migrations")
[ "$first" = "$second" ] || { echo "une migration a été rejouée : $first puis $second" >&2; exit 1; }

[ "$(ask 'PRAGMA integrity_check')" = "ok" ] || { echo "la base est abîmée" >&2; exit 1; }
[ -z "$(ask 'PRAGMA foreign_key_check')" ] || { echo "une clé étrangère ne mène nulle part" >&2; exit 1; }

facile db:status "$folder"
echo "migrations vérifiées : $second passée(s), aucune rejouée"
