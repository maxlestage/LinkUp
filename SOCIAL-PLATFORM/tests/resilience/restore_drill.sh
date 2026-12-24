#!/bin/sh
# L'exercice de restauration, contre un vrai serveur : créer un compte, publier une
# photo, sauvegarder, tout effacer, restaurer, se reconnecter et tout retrouver.
# La mesure de charge est faite ensuite, sur le serveur restauré.
set -eu

folder=$(cd "$(dirname "$0")/../.." && pwd)
[ ! -e "$folder/data/app.db" ] || { echo "data/app.db existe déjà : l'exercice l'effacerait" >&2; exit 1; }
[ ! -e "$folder/uploads" ] || { echo "uploads/ existe déjà : l'exercice l'effacerait" >&2; exit 1; }

export PORT=3999
export DATABASE_URL="sqlite://data/app.db"
export APP_KEY="cle-de-test-seulement-0123456789-0123456789"
export BACKUP_KEY="cle-de-sauvegarde-de-test"
base="http://localhost:$PORT"
work=$(mktemp -d)
server=""

stop() {
  if [ -n "$server" ]; then kill "$server" 2>/dev/null || true; wait "$server" 2>/dev/null || true; server=""; fi
}
trap 'stop; rm -rf "$work"' EXIT

start() {
  facile serve "$folder" &
  server=$!
  tries=0
  until curl -fs -o /dev/null "$base/health"; do
    tries=$((tries + 1))
    [ "$tries" -lt 30 ] || { echo "le serveur ne démarre pas" >&2; exit 1; }
    sleep 1
  done
}

# Le premier identifiant d'une réponse JSON.
first_id() { grep -o '"id": *"[^"]*"' | head -n 1 | sed 's/.*"\([^"]*\)"$/\1/'; }

mkdir -p "$folder/data"
start
curl -fsS -o /dev/null -c "$work/before" \
  --data-urlencode "name=Ada" --data-urlencode "email=ada@example.com" \
  --data-urlencode "password=correct horse battery" \
  --data-urlencode "password_confirmation=correct horse battery" "$base/register"
# Une image PNG d'un point, gardée dans la base, et une vidéo, gardée sur le disque :
# les deux doivent revenir à l'octet près.
printf '\211PNG\r\n\032\n\000\000\000\015IHDR\000\000\000\001\000\000\000\001\010\006\000\000\000\037\025\304\211' > "$work/photo.png"
printf '\000\000\000\012IDAT\170\234\143\000\001\000\000\005\000\001\015\012\055\264\000\000\000\000IEND\256B\140\202' >> "$work/photo.png"
printf '\000\000\000\030ftypisom' > "$work/film.mp4"
film=$(curl -fsS -b "$work/before" -F "file=@$work/film.mp4;type=video/mp4" "$base/api/v1/media" | first_id)
[ -n "$film" ] || { echo "la vidéo n'a pas été gardée" >&2; exit 1; }
photo=$(curl -fsS -b "$work/before" -F "file=@$work/photo.png;type=image/png" "$base/api/v1/media" | first_id)
post=$(curl -fsS -b "$work/before" -H "content-type: application/json" \
  -d "{\"kind\":\"photo\",\"body\":\"a garder\",\"audience\":\"private\",\"media\":[\"$photo\"]}" "$base/api/v1/posts" | first_id)
[ -n "$post" ] || { echo "la publication n'a pas été créée" >&2; exit 1; }

sh "$folder/infrastructure/deployment/backup.sh" "$work/backup.enc"
if grep -q "ada@example.com" "$work/backup.enc"; then echo "la sauvegarde n'est pas chiffrée" >&2; exit 1; fi

stop
rm -rf "$folder/data" "$folder/uploads"
sh "$folder/infrastructure/deployment/restore.sh" "$work/backup.enc"
start

curl -fsS -o /dev/null -c "$work/after" \
  --data-urlencode "email=ada@example.com" --data-urlencode "password=correct horse battery" "$base/login"
curl -fsS -b "$work/after" "$base/api/v1/posts/$post" | grep -q "a garder"
curl -fsS -b "$work/after" "$base/api/v1/media/$photo" | cmp - "$work/photo.png"
curl -fsS -b "$work/after" "$base/api/v1/media/$film" | cmp - "$work/film.mp4"
echo "restauration vérifiée : le compte, la publication, la photo et la vidéo sont revenus"

rythme "$folder/tests/performance/load.ry" "$base"
stop
rm -rf "$folder/data" "$folder/uploads"
