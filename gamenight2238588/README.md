# PatientZero
Auteur: Vincent Nadeau (équipe ScriptDude, travail en solo)

## Liens
- Installation : https://play.google.com/apps/internaltest/4700250843779579439

## 1. Le jeu
### But
Être le premier à posséder les 4 organes (coeur, cerveau, poumons, estomac), sains ou immunisés. Un organe infecté ne compte pas.

### Déroulement
- Jouable de 2 à 4 joueurs incluant le maître.
- Chacun reçoit 5 cartes. La main ne dépasse jamais 5 cartes.
- À son tour, on joue une carte ou on en défausse une, puis on pige 1 carte.
- Avec moins de 5 cartes, on peut aussi seulement piger (le tour passe).
- Le tour saute les joueurs déconnectés.

### Les cartes
Carte | Effet
-|-
Organe | Se pose sur son plateau (un seul de chaque couleur). 
Virus | Infecte l'organe adverse de même couleur. Un 2e virus le détruit.
Médicament | Soigne un organe infecté, ou immunise un organe sain.
Vol d'organe | Se joue en paire (même symbole) : vole un organe non immunisé.
Guérison totale | Agit comme un médicament, sauf qu'il ne peux pas être jouer sur un organe infecté. De plus, il immunise n'importe quelle organe de n'importe quelle couleur.
Pige aléatoire | Prend une carte au hasard dans la main d'un adversaire.
Échange de main | Échange sa main avec celle d'un adversaire.
Mutation | Devient la carte de son choix.
Refus | En possession, la carte offre la possibilité d'annuler une action le visant. Une fenêtre de 8 secondes apparaît lui permettant de la jouer ou pas tout de suite.

#### Composition du paquet
Carte | Quantité | Détail
-|-|-
Organe | 16 | 4 coeurs, 4 cerveaux, 4 estomac, 4 poumons
Virus | 12 | 3 par couleur
Médicaments | 12 | 3 par couleur
Vol d'organe | 16 | 4 cartes par symbole
Guérison total | 4
Échange de main | 4
Mutation | 4
Refus | 4
Pige aléatoire | 4
Total | 76 | cartes dans la pioche

### Pointage
- La partie se termine quand un joueur possède 4 organes valides déposé sur son plateau.
- Seul le maître la termine, et le classement s'affiche chez tous.  
- Pour le classement, le joueur ayant rassembler les 4 organes sains ou immunisés en premier devient le gagnant de la partie suivi des autres joueurs classés par leur pointage.
#### Barème des points
Action de la partie | Points
-|-
Déposer un organe | 5
Infecter un organe | 10
Détruire un organe | 20
Soigner ou immuniser un organe | 10
Voler un organe | 15
Gagner la partie | 40
Jouer une carte de pige aléatoire | 5
Échanger sa main | 10
Empêcher une attaque | 5

## 2. Salle d'écho
### Rôles
- Maître : crée la salle et l'arbitre. Il écoute l'écho, valide chaque demande avec les règles (reglesjeu.dart), puis écrit le nouvel état dans Firestore.
- Joueurs : envoient leurs demandent par l'écho et affichent l'état lu dans Firestore. Ils ignorent les messages qui ne les concernent pas.
- L'écho n'a pas d'historique : l'état durable (mains, plateaux, pioche) est dans le Firestore, et l'écho sert à prévenir rapidement le maître.

### Messages
Un seul type de message est envoyé dans l'écho : la **demande**.

- Envoyée par : un joueur (le maître aussi, pour ses propres coups).
- Traitée par : le maître, qui vérifie le coup puis écrit le résultat dans Firestore. Les autres joueurs ignorent le message.
- Contenu : `text` = "demande", `user` = identifiant du joueur, et `data` = ce que le joueur veut faire. `data` contient toujours le numéro du `tour`.

Action (`data.action`) | Ce que le joueur demande | Détails dans `data` |
-|-|-
`defausser` | Défausser une carte | carteId
`poser` | Poser un organe | carteId
`piger` | Piger une carte | (aucun)
`virus` | Poser un virus sur un adversaire | carteId, cibleUid
`medicament` | Poser un médicament sur son organe | carteId
`voler` | Voler un organe avec une paire | carteId, carteId2, cibleUid, couleurOrgane
`mutation` | Jouer une mutation | carteId, typeCible, couleur, cibleUid, couleurOrgane
`jouer` / `garder` | Répondre à une attaque quand on a un Refus | (aucun)

### Stabilité et messages manqués
- Le flux est coupé régulièrement par le serveur : le maître se reconnecte 1 seconde après chaque coupure.
- À chaque demande, l'arbitre relit l'état complet dans Firestore : il n'a
  rien à rattraper.
- Le champ `tour` écarte les demandes périmées ou reçues en double.
- Limite : une demande envoyée pendant la coupure est perdue. Le joueur
  réessaie.

## 3. Structure Firebase
Chemin | Contenu
-|-
`users/{uid}` | pseudo, photoUrl
`rooms/{code}` | echoId, masterUid, jeu, creeLe, etat (attente, en_cours, terminee, abandonnee), ordre, joueurActif, tour, defausse, nbPioche, nbCartes, plateaux, gagnant, enAttente
`rooms/{code}/joueurs/{uid}` | roster : uid, arriveLe, connecte
`rooms/{code}/pointage/{uid}` | points
`rooms/{code}/journal/{id}` | type, action, uid, date
`rooms/{code}/mains/{uid}` | cartes (privées)
`rooms/{code}/prive/pioche` | cartes (maître seulement)
Storage `profils/{uid}/photo.jpg` | photo de profil

- Le code de salle (6 caractères) est l'identifiant du document.  
- Le jeton de l'écho est stocké dans `echoId`, pour que les joueurs tapent un code court.  
- Une partie terminée reste consultable (roster, pointage, journal).

## 4. Règles de sécurité
**Contenu des règles** :
### Firestore
```js
rules_version = '2';

// Craft rules based on data in your Firestore database
// allow write: if firestore.get(
//    /databases/(default)/documents/users/$(request.auth.uid)).data.isAdmin;
service firebase.storage {
  match /b/{bucket}/o {
    match /profils/{uid}/{fichier} {
      allow read: if request.auth != null;

      allow create, update: if request.auth != null
        && request.auth.uid == uid
        && request.resource.size < 5000000
        && request.resource.contentType.matches('image/.*');

      allow delete: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```
### Storage
**Contenu des règles** :
```js
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {

    function estConnecte() {
      return request.auth != null;
    }

    function estMaitre(code) {
      return estConnecte() && get(/databases/$(database)/documents/rooms/$(code)).data.masterUid == request.auth.uid;
    }

    match /users/{uid} {
      allow read: if estConnecte();
      allow create, update: if estConnecte() && request.auth.uid == uid;
    }

    match /rooms/{code} {
      // La salle : tous lisent, juste le maître écrit
      allow read: if estConnecte();
      allow create: if estConnecte() && request.resource.data.masterUid == request.auth.uid;
      allow update, delete: if estConnecte() && resource.data.masterUid == request.auth.uid;

      // chacun gère son entrée, le maître peut retirer quelqu'un
      match /joueurs/{uid} {
        allow read: if estConnecte();
        allow create, update: if estConnecte() && request.auth.uid == uid;
        allow delete: if estConnecte() && (request.auth.uid == uid || estMaitre(code));
      }

      // tous lisent, seul le maître écrit
      match /pointage/{uid} {
        allow read: if estConnecte();
        allow write: if estMaitre(code);
      }
      match /journal/{id} {
        allow read: if estConnecte();
        allow write: if estMaitre(code);
      }

      // Chaque joueur lit la sienne, le maître écrit
      match /mains/{uid} {
        allow read: if estConnecte() && (request.auth.uid == uid || estMaitre(code));
        allow write: if estMaitre(code);
      }

      // Pioche : juste le maître
      match /prive/{doc} {
        allow read, write: if estMaitre(code);
      }
    }
  }
}
```

Limites : la limite de 4 joueurs est vérifiée par l'application, pas par les règles. Le maître peut lire les mains pour arbitrer.

## Clé d'API
Saisie dans la page Paramètres, sauvegardée localement (shared_preferences), jamais dans Firebase ni dans le dépôt. Un joueur qui rejoint n'en a pas besoin.

## 6. Limites connues
- Un joueur dont l'application plante n'est pas détecté comme déconnecté.
- Si le maître quitte, la partie est marqué comme abandonnée et y exclu les joueurs.
- Aucun chronomètre pour chaque tour de chaque joueur
- Tout utilisateur connecté peut lire les profils (pseudo et photo), parce que l'affichage des joueurs en a besoin.
