#!/bin/sh
# Sauvegarde chiffrée de la base SQLite et des fichiers envoyés, serveur en marche :
#   BACKUP_KEY=... sh infrastructure/deployment/backup.sh /chemin/sauvegarde.enc
# Gardez BACKUP_KEY et APP_KEY ailleurs que la sauvegarde : sans elles, elle est inutilisable.
set -eu

: "${BACKUP_KEY:?BACKUP_KEY est obligatoire}"
target=${1:?usage : backup.sh FICHIER}
folder=$(cd "$(dirname "$0")/../.." && pwd)
database=${SOCIAL_DATABASE:-$folder/data/app.db}

[ -f "$database" ] || { echo "base introuvable : $database" >&2; exit 1; }

umask 077
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# `.backup` copie un état cohérent, même pendant des écritures. La base est copiée
# avant les fichiers : chaque fichier qu'elle nomme existe déjà.
sqlite3 "$database" ".backup '$work/app.db'"
[ "$(sqlite3 "$work/app.db" 'PRAGMA integrity_check')" = "ok" ] || { echo "la copie est abîmée" >&2; exit 1; }

mkdir "$work/uploads"
if [ -d "$folder/uploads" ]; then cp -R "$folder/uploads/." "$work/uploads/"; fi

tar -C "$work" -czf "$work/all.tar.gz" app.db uploads
openssl enc -aes-256-cbc -pbkdf2 -iter 600000 -salt -pass env:BACKUP_KEY -in "$work/all.tar.gz" -out "$target"
echo "sauvegarde écrite : $target"
