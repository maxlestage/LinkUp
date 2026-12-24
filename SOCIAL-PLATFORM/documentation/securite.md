# Sécurité et données personnelles

Ce document décrit ce que fait le code, puis ce qui manque avant une ouverture au public.

## Ce qui protège les comptes

- Les mots de passe, la double authentification (TOTP), la limite des essais et les
  sessions sont ceux de FACILE (`auth.accounts`). Aucune crate ne lit un mot de passe.
- L'identifiant de départ d'un profil est tiré au hasard : il ne révèle pas l'adresse e-mail.
- L'adresse e-mail n'est montrée qu'à son propriétaire, dans ses réglages et son export.
- Un lien de vérification est valable un jour. L'ouvrir ne suffit pas : il faut confirmer,
  car certaines messageries ouvrent les liens toutes seules. Un seul envoi par minute.
- Une adresse non vérifiée n'empêche pas d'utiliser le réseau.

## Ce qui protège les contenus

| Règle | Où |
|---|---|
| Une seule fonction décide de qui voit une publication | `posts.can_see` |
| Un fichier n'est servi qu'aux personnes qui voient sa publication | `media.seen` |
| Un contenu interdit répond 404, comme un contenu absent | chaque crate |
| Les rôles d'une communauté sont vérifiés par le serveur | `groups.require` |
| Un compte suspendu ou banni ne peut plus écrire, par l'API comme par le site | `security.guard` |
| Les textes écrits par les personnes sont échappés dans les pages | FACILE, et un test |

## Ce qui protège le serveur

- `mw.shield()` apporte le pare-feu, la limite de débit, le contrôle des formulaires
  envoyés par un autre site et les en-têtes de sécurité.
- Les fichiers acceptés sont une liste fermée de types ; le SVG, qui peut contenir un
  script, est refusé. Le nom donné par le visiteur n'est jamais utilisé.
- Une photo est relue bloc par bloc : seuls les blocs utiles à l'image sont gardés, donc ni
  position, ni date, ni appareil. Un fichier qui n'est pas l'image annoncée est refusé.
- Les crates n'écrivent aucun SQL : l'ORM passe les valeurs en paramètres.
- Les secrets viennent de variables d'environnement, jamais du dépôt.

## Paiements

Le prestataire encaisse sur sa propre page : aucune donnée bancaire n'arrive ici. Un
paiement ne change d'état que sur un message signé, dont le montant est comparé au nôtre.

## Modération

Chaque décision garde son motif et son auteur. La personne concernée peut la lire et la
contester une fois ; un autre modérateur examine le recours.

## Droits sur ses données

- **Accès et portabilité** : export en JSON depuis les réglages.
- **Effacement** : la suppression du compte efface le profil, les contenus et les fichiers.
  Les paiements restent, sans le nom de la personne, pour la comptabilité.
- Les sauvegardes déjà faites gardent les données jusqu'à leur propre suppression : la
  durée de conservation des sauvegardes est à fixer avant l'ouverture.

## Faiblesses connues

À traiter avant une ouverture au public :

- **Métadonnées des vidéos et des sons** : ces fichiers sont gardés tels quels. Une vidéo
  MP4 est refusée quand le serveur y reconnaît une position, sous les deux formes que les
  téléphones écrivent le plus souvent ; une autre forme, la date ou l'appareil passeraient.
- **Type des vidéos et des sons** : il est cru sur parole, leur contenu n'est pas analysé.
- **Contournement d'un bannissement** : supprimer son compte efface aussi les décisions
  qui le visaient, et rien n'empêche d'en créer un autre.
- **Chiffrement de bout en bout** : le serveur sait garder des messages qu'il ne lit pas,
  mais aucun client ne les chiffre encore. Une conversation ordinaire est lisible par qui
  administre la base.
- **Mineurs** : aucun contrôle de l'âge.
- **Audit et analyse juridique** : ni l'un ni l'autre n'a été fait. Les tests ne les
  remplacent pas.
