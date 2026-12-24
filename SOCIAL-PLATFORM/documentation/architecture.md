# Architecture

SOCIAL-PLATFORM est un monolithe modulaire : une seule application FACILE, une crate
par domaine. Les choix viennent du [rapport de capacités](capacites.md).

## Les couches

| Couche | Dossier | Rôle |
|---|---|---|
| Pages | `applications/web/` | affichent ce que l'API répond et envoient des formulaires |
| Interface partagée | `interfaces/` | composants, structure des pages, textes de chaque langue |
| API | `crates/api/` | lit la requête, appelle les crates, montre le résultat |
| Métier | `crates/` | tables, règles et permissions |
| Données | l'ORM de FACILE | le moteur se choisit par `DATABASE_URL` |

Une crate est un dossier relié par `use`. Il n'est créé que lorsqu'il a du code : les
domaines du cahier des charges qui n'ont pas encore de dossier ne sont pas commencés.

## Les dépendances entre crates

RYTHME refuse deux fichiers qui s'utilisent en cercle. Chaque ligne n'utilise que des
crates des lignes précédentes.

1. `core`
2. `profiles`
3. `relationships`, `groups`, `identity`
4. `posts`
5. `media`, `reactions`, `comments`, `notifications`, `moderation`, `feed`, `messaging`, `payments`
6. `pins`, `search`, `security`
7. `privacy`, qui rassemble les données d'une personne
8. `api`

## Les règles à garder

- **Une seule règle de visibilité.** `posts.can_see` décide de qui voit une publication.
  Fils, recherche, tableaux et médias passent par elle.
- **Absent plutôt qu'interdit.** Ce qu'une personne n'a pas le droit de voir répond 404.
- **Les identifiants internes ne sortent pas.** L'API ne montre que `public_id`, un UUID.
- **Les moments sont en UTC**, en texte ISO 8601 : ils se comparent tels quels.
- **Pagination par curseur** : le curseur est l'identifiant public de la dernière ligne reçue.
- **Écritures liées dans une transaction** : une publication et ses médias, une décision
  et son effet, une suppression de compte.
- **Aucun SQL dans les crates**, pour pouvoir changer de moteur.

## L'API

Elle est versionnée sous `/api/v1`, et décrite par `/api/v1/openapi.json`, que FACILE
produit à partir des routes. Une erreur a toujours un `status` et un texte `error`.
Les créations sensibles à la répétition acceptent une clé d'idempotence.

## Évoluer

Un domaine se sépare du monolithe quand une mesure de charge le justifie, pas avant.
Les crates n'échangent que par leurs fonctions : c'est cette frontière qu'un service
distinct reprendrait.
