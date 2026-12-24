# SOCIAL-PLATFORM

Un réseau social universel : publications, photos et vidéos, communautés, messagerie
et tableaux d'inspiration, avec un seul compte. Tout le code applicatif est écrit en
RYTHME, avec le framework FACILE. Le nom du produit reste à définir.

## Lancer

Les versions utilisées sont celles que fixe `.github/workflows/ci.yml` : RYTHME 4.0.2
et FACILE 0.8.1. Depuis la racine du dépôt :

    facile dev SOCIAL-PLATFORM      # http://localhost:3000
    facile check SOCIAL-PLATFORM    # vérifie le code sans le servir
    facile test SOCIAL-PLATFORM     # les tests, en mémoire

Sans réglage, les données restent en mémoire et disparaissent à l'arrêt.
`DATABASE_URL` choisit une vraie base, par exemple `sqlite://app.db`.

## Organisation

| Dossier | Contenu |
|---|---|
| `app.ry` | ce que FACILE sert |
| `platform.ry` | l'assemblage : les modèles et les routes de chaque crate |
| `crates/` | les règles métier, un dossier par domaine, et l'API dans `crates/api/` |
| `interfaces/` | composants, navigation et textes, en français et en anglais |
| `applications/web/` | les pages du site |
| `infrastructure/deployment/` | sauvegarde et restauration |
| `tests/` | parcours de bout en bout, charge et restauration |
| `documentation/` | les documents ci-dessous |

## Documentation

- [Capacités de RYTHME et FACILE](documentation/capacites.md) : ce qui existe et ce qui manque
- [Architecture](documentation/architecture.md)
- [Guide d'utilisation](documentation/guide-utilisateur.md)
- [Sécurité et données personnelles](documentation/securite.md)
- [Exploitation](documentation/exploitation.md) : déployer, sauvegarder, restaurer
- [Avancement](documentation/avancement.md) : ce qui est fait et ce qui ne l'est pas
