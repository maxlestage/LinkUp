# Capacités de RYTHME et FACILE

Ce rapport décide de l'architecture : une capacité n'est utilisée que si elle a
été trouvée dans les sources ou la documentation des versions ci-dessous.

- RYTHME 4.0.2 et FACILE 0.8.1, les versions que la CI installe.
- « Non trouvé » veut dire : absent de la référence du langage, de la référence
  du framework et de leurs manifestes `Cargo.toml`. Ce n'est pas un essai.

## Ce qui existe

| Besoin | Capacité | Source |
|---|---|---|
| Modules | `use` relie des fichiers par chemin relatif | référence de RYTHME, 4.9 |
| Tests | `test`, `assert`, et `facile test` contre l'application | `testing.md` |
| HTTP | HTTP/1.1, HTTPS et HTTP/2 ; HTTP/3 selon la compilation | `deploy.md`, `Cargo.toml` |
| Temps réel | WebSocket (`on_ws`) et Server-Sent Events (`on_sse`) | `reference.md` |
| Données | SQLite, PostgreSQL, MySQL, Redis, MongoDB, Nuage DB, mémoire | `orm.md` |
| Transactions, migrations | `db.transaction`, `migrations` | `orm.md` |
| Cache | stockage clé-valeur `kv`, avec expiration | `reference.md` |
| Comptes | mots de passe Argon2id, codes TOTP, limite des essais | `authentication.md` |
| Fichiers | `multipart`, `send_file` avec `Range` | `requests.md` |
| Protection | pare-feu, CSRF, limite de débit, en-têtes (`mw.shield`) | `security.md` |
| Webhooks signés | `mw.signature`, HMAC-SHA256 | `middlewares.md` |
| Exploitation | `health`, `metrics` (Prometheus), OpenAPI | `operations.md` |
| Web installable | `pwa` : manifeste et service worker | `views.md` |
| Fenêtres de bureau | `play` et `app` de RYTHME : Linux, macOS, Windows | `Cargo.toml` de RYTHME |

## Ce qui n'a pas été trouvé

| Besoin | Conséquence | Ce qu'il faudrait ajouter |
|---|---|---|
| Compilation native iOS et Android | pas d'application native ; le web s'installe sur l'écran d'accueil | une cible mobile et un moteur d'interface dans RYTHME |
| WebRTC | pas d'appel audio ou vidéo | une pile WebRTC, et l'accès au micro et à la caméra depuis les îlots |
| Codecs et encodage vidéo | une vidéo est servie telle qu'elle a été envoyée, avec lecture partielle ; ni résolutions multiples, ni HLS ou DASH | une interopérabilité native contrôlée vers un encodeur |
| Interopérabilité native (FFI) | pas d'appel à une bibliothèque compilée | un mécanisme du langage, avec une liste de bibliothèques permises |
| Passkeys pour les comptes | mot de passe et TOTP | WebAuthn dans `auth.accounts` |
| Notifications mobiles poussées | notifications lues dans l'application | un fournisseur optionnel, appelé par HTTP |
| Files de tâches durables | les publications programmées reposent sur leur date, sans tâche de fond | une file dans la base, et un processus qui la lit |

## Plateformes

| Plateforme | Serveur FACILE | Client |
|---|---|---|
| Linux | vérifié par la CI | navigateur |
| macOS | testé par la CI sur Mac Intel ; un programme existe pour Apple silicon, que la CI ne teste pas | navigateur |
| Windows | pas de programme FACILE publié | navigateur |
| iOS, Android | sans objet | navigateur, installable |

## Décisions qui en découlent

1. Un monolithe modulaire : une application FACILE, une crate par domaine.
2. Une crate est un dossier relié par `use`. Il n'est créé que lorsqu'il a du code.
3. Les moteurs de base sont interchangeables par l'ORM : aucun SQL dans les crates.
4. Les moments sont des textes ISO 8601 en UTC, comparables entre eux.
5. Les appels, l'encodage et les applications natives attendent les capacités ci-dessus.
