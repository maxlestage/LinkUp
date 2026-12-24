#!/bin/sh
# Restaure une sauvegarde de backup.sh, serveur arrêté :
#   BACKUP_KEY=... sh infrastructure/deployment/restore.sh /chemin/sauvegarde.enc
# Rien n'est remplacé avant que la sauvegarde soit déchiffrée et vérifiée. Les données
# en place sont gardées à côté, sous un nom daté.
set -eu

: "${BACKUP_KEY:?BACKUP_KEY est obligatoire}"
source=${1:?usage : restore.sh FICHIER}
folder=$(cd "$(dirname "$0")/../.." && pwd)
database=${SOCIAL_DATABASE:-$folder/data/app.db}

umask 077
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

openssl enc -d -aes-256-cbc -pbkdf2 -iter 600000 -pass env:BACKUP_KEY -in "$source" -out "$work/all.tar.gz"
tar -C "$work" -xzf "$work/all.tar.gz"
[ "$(sqlite3 "$work/app.db" 'PRAGMA integrity_check')" = "ok" ] || { echo "la sauvegarde est abîmée" >&2; exit 1; }

aside="before-restore-$(date -u +%Y%m%dT%H%M%SZ)"
# Le journal de l'ancienne base (-wal, -shm) ne doit pas s'appliquer à la nouvelle.
for file in "$database" "$database-wal" "$database-shm"; do
  if [ -f "$file" ]; then mv "$file" "$file.$aside"; fi
done
if [ -d "$folder/uploads" ]; then mv "$folder/uploads" "$folder/uploads.$aside"; fi

mkdir -p "$(dirname "$database")"
cp "$work/app.db" "$database"
cp -R "$work/uploads" "$folder/uploads"
echo "sauvegarde restaurée dans $database"
