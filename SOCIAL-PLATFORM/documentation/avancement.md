# Avancement

Le périmètre est celui du cahier des charges 1.0. « Fait » veut dire : dans le code, avec
des tests que la CI lance. Ce qui dépend d'une capacité absente est expliqué dans le
[rapport de capacités](capacites.md). La version 1.0 n'est pas atteinte.

| Phase | Fait | Pas encore fait |
|---|---|---|
| 1. Fondations | rapport de capacités, organisation en crates, API versionnée, migrations versionnées, CI sur Linux et macOS (Intel) | files de tâches durables, stockage objet, applications natives |
| 2. Identité | inscription par e-mail, vérification de l'adresse, récupération du compte, connexion, TOTP (FACILE), profils, abonnements, amis, blocages, confidentialité, notifications | téléphone, passkeys, photo de profil et couverture, liste des appareils, alerte de connexion inhabituelle, regroupement et plages horaires des notifications |
| 3. Réseau social | publications, audiences, programmation, brouillons, commentaires, réactions, partages, citations, hashtags, recherche par mots, fils chronologique, abonnements, amis, vidéos, inspirations et communautés | fils « Pour toi », « Tendances » et « Professionnel », sondages, documents, listes personnalisées, modération préalable, autocomplétion et filtres de recherche ; dans l'éditeur : prévisualisation, mise en forme, retouche, découpage, sous-titres |
| 4. Médias | photos et galeries sans leurs métadonnées, vidéos et sons servis tels quels, tableaux | stories, albums, encodage, diffusion adaptative, chapitres, playlists, reprise de lecture, lives, recherche visuelle |
| 5. Échanges | conversations à deux et en groupe, communautés, rôles, modération de communauté | pièces jointes, réactions, transfert, recherche et épingles dans les messages, appels, salons, forums, rôles personnalisés, pages, espace professionnel, événements, client de chiffrement de bout en bout |
| 6. Intelligence | | recommandations, IA, traduction, recherche sémantique, statistiques, flux personnalisés |
| 7. Économie | pourboire ou don à un membre, et remboursement, par un prestataire | abonnements payants, contenus premium, boutique, commissions, publicité, espace créateur |
| 8. Industrialisation | sauvegarde, restauration et mesure de charge reproductibles | plusieurs instances, réplication, stockage et cache distribués, CDN |
| 9. Lancement | | bêtas, magasins d'applications, ouverture |

## Administration

- **Fait** : signalements, décisions motivées, suspensions, bannissements, recours, et cinq
  chiffres (comptes, publications, messages, signalements ouverts, taille des médias).
- **Pas encore fait** : recherche d'un utilisateur et historique de ses sanctions, suivi
  technique (serveurs, files, sauvegardes, alertes), suivi commercial.

## Par l'API seulement

Ces fonctions n'ont pas encore de page dans le site : brouillons, programmation et
expiration d'une publication, citations, réponses aux commentaires, liens et centres
d'intérêt du profil, paiements et remboursements.

## Plateformes

Il n'y a qu'un client : le site, qui s'adapte au téléphone et à l'ordinateur et peut
s'installer. Il n'existe pas d'application native pour iOS, Android ou l'ordinateur.

## Ce qui demande une personne

- l'analyse juridique avant l'ouverture au public (RGPD, DSA, mineurs, paiements) ;
- un audit de sécurité indépendant ;
- le choix du nom, et ceux d'un prestataire de paiement et d'un fournisseur d'e-mails ;
- les tests avec de vrais utilisateurs ;
- les comptes de développeur et la publication dans les magasins d'applications.

## Mesures

Les objectifs de performance se vérifient dans un environnement représentatif. La mesure
de la CI sert à repérer une régression : elle ne prouve pas que ces objectifs sont tenus.
