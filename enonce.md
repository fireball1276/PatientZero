# Travail de synthèse : Game Night

# Consignes

* Le travail peut être réalisé en équipe jusqu'à 4 personnes.
* Ce travail compte pour 20 % de la note finale et il fait partie de l'évaluation certificative
    * 40% de la note sera réservée pour évaluer le travail réalisé par l'équipe
    * 60% de la note sera fait à l'aide d'un examen portant sur votre travail et réalisé individuelements. Ainsi tous les membres de l'équipe doivent comprendre le travail réalisé.
* La date de remise est le 11 décembre 2026 durant la période de cours. Pour permettre une démonstration de l'application et la réalisation de l'examen sur le TP aucun retard ne sera permis.
* L'examen portant sur le TP se tiendra durant le dernier cours de la session soit le 14 et 15 décembre.
* Le travail doit être remis par « commit » dans le projet Github Classroom, aucune autre méthode de remise ne sera acceptée.
* La proposition de jeu (voir [Proposition de jeu](#proposition-de-jeu)) doit être remise lors du mini TP 3 et être approuvée par l'enseignant **avant** de commencer l'implémentation. 

# Alternative

Vous trouverez ici la description d'un travail alternatif que vous pouvez effectuer comme travail final au lieu de celui décrit ici. Il est possible pour vous de proposer un travail différent pour le cours. Le document suivant indique les règles à suivre si vous désirez prendre cette approche: [21 - TP Final - alternative](21%20-%20TP%20Final%20-%20alternative.md)

>[!warning] Si vous désirez faire une alternative au TP, vous devez le faire approuver par votre enseignant. Le mini TP 3 doit représenter la proposition que vous désirez faire en expliquant pourquoi ce travail permet d'accomplir les apprentissages demandés

# Concept

Créer une application mobile Flutter de jeu multijoueur en temps réel : **"Game Night"**. Celle-ci doit permettre à plusieurs utilisateurs, chacun sur son propre appareil, de :
- Créer une salle de jeu (l'application **maître**) ou rejoindre une salle existante.
- Jouer ensemble à un jeu en temps réel que vous aller construire et dont les règles sont gérés par votre application.
- Suivre les pointages en direct et consulter les résultats finaux.

Note "Game Night" ici est une nom de code et ne doit pas être le nom de votre application pour éviter que tous les applications aient le même noms ce qui rendrera difficile l'installation sur l'appareil de test de l'enseignant donc il faut éviter que deux équipes utilisent le même nom d'application.

Une application doit pouvoir agir comme **application maître** : c'est elle qui crée la salle, qui arbitre la partie, qui modifie les points et qui décide de la fin du jeu. Les autres applications sont des **joueurs** qui rejoignent la salle et qui échangent des messages avec le maître (et entre eux, selon le jeu). Donc ici il y a une application mais elle fonctionne avec deux modes différents pour permettre de faire le jeu.

>[!warning] Ici il n'y a pas de validation de règles par le serveur d'échange de message. Ainsi il est possible et normal que les application joueurs reçoivent des messages destinés aux autres joueurs. Dans ce scénario les applications joueurs doivent simplement ignorer les messages (sans tricher). Ceci permet de conserver le travail simple. Par exemple, vous faites une application pour jouer à la dame de piques et l'application maitre distribue les cartes. Tous les applications vont voir les cartes distribuées par l'application maitre mais chaque application affiche uniquement les cartes destinées à leur utilisateur et les autres cartes seront ignorées

Votre application devra contenir les fonctionnalités spécifiées. Vous aurez la flexibilité de choisir le jeu, les types d'interfaces et la structure que vous désirez tant que les fonctionnalités décrites soient présentes. L'interface doit être conviviale.

## Proposition de jeu

Vous devez définir l'idée de votre jeu et le concept des échanges entre les applications (quels messages le maître et les joueurs s'envoient, et dans quel ordre). Cette proposition est remise dans un petit travail lors du **mini TP 3**. Elle doit contenir :
- Le nom du jeu et ses règles en quelques paragraphes
- Le nombre de joueurs minimum et maximum
- Le rôle de l'application maître et celui des joueurs
- La liste des types de messages échangés par la salle d'écho (nom, contenu, qui l'envoie, qui le reçoit)
- Comment le pointage est calculé


>[!warning] Votre proposition doit être approuvée par votre enseignant. Le jeu doit être suffisamment complexe pour justifier l'utilisation du temps réel. **Des jeux simples tels que tic-tac-toe ou pierre-papier-ciseaux ne sont pas acceptés.**

## Répo

Le répo pour votre travail sera crée après la remise de votre mini test 3 qui fournira les membres de l'équipe ainsi que le concept que vous allez développer.

### Idées de jeux

Ces idées sont des points de départ, vous pouvez en proposer d'autres :
- Style JackBox (questions/réponses, dessin, votes)
- Jeux de cartes (variés)
- Jeu de Meme (Afficher un photos et des participants écrivent un texte humoristique et l'ensemble des participants votes.)
- Mémoire
- Tetris (probablement difficile dans les concepts vues)
- Snake
- BlackBox (https://fr.wikipedia.org/wiki/Black_Box_(jeu))
- Échecs (C'est pour toi Val!) 
- Autre jeux que vous pouvez définir

Le jeu doit permettre une **interaction entre les participants** de la salle. Il doit être amusant et engageant pour les utilisateurs.

# Données et utilisateurs

Votre application doit supporter plusieurs utilisateurs. Un utilisateur qui ouvre l'application pour la première fois doit obtenir un compte **automatiquement** (sans formulaire d'inscription), lui permettant d'avoir accès aux services de votre application. Cependant l'utilisateur doit entré un nom d'utilisateur qui servira à l'affichage dans les parties et les pointages.

Toutes les données persistantes de l'application sont stockées dans **Firebase**. Votre application doit permettre de gérer les données suivantes :

## Utilisateurs et profils

* Le compte est créé automatiquement lors de la première connexion à l'application (par exemple avec l'authentification anonyme de Firebase) et les informations de l'utilisateur sont stockées dans Firebase.
* L'utilisateur doit créer un profil comprenant :
    * Un pseudo
    * Une photo de profil (prise avec la caméra ou choisie dans la galerie)
* Ces informations sont affichées dans l'application et conservées dans Firebase pour une utilisation future (l'utilisateur ne doit pas recréer son profil à chaque ouverture de l'application).
* Un utilisateur peut modifier son profil. Les modifications sont mises à jour dans Firebase.
* Un utilisateur peut voir les pseudos et photos de profil des autres utilisateurs présents dans sa salle, mais **il ne peut jamais modifier les informations des autres utilisateurs**.

## Salles, roster, pointage et journal

Pour chaque partie, vous devez conserver dans Firebase :

* **Salle** : identifiant de la salle, utilisateur maître, état de la partie (en attente, en cours, terminée), date de création, jeu.
* **Roster** : la liste des joueurs de la salle (référence vers le profil, date d'arrivée, état connecté ou non).
* **Pointage** : les points de chaque joueur dans la partie.
* **Journal** : un historique des événements importants de la partie (arrivée d'un joueur, début de partie, action de jeu, points accordés, fin de partie, etc.) avec leur date/heure.

>[!note] Votre structure de données doit permettre de revoir une partie terminée (roster, pointage final et journal).

>[!warning] Seul l'application maitre peut modifier les entrées pour une partie dans la base de données.

Il doit être possible pour tous les utilisateur de voir la liste des parties et leurs détails.

## Clé d'API

Pour accéder à la cloud function de la salle d'écho, une clé d'API est nécessaire pour créer une salle. Cette clé est un jeton (JWT) fourni par l'enseignant.

* La clé **ne doit pas** être dans le code source de l'application ni dans votre dépôt Github.
* La clé est entrée dans une **page d'administration** de l'application et sauvegardée localement dans l'appareil pour des raisons de sécurités.
* Un joueur qui ne fait que rejoindre une salle n'a pas besoin de la clé.
* Si une clef est configuré, l'application doit permettre à l'utilisateur de créer une partie et ainsi l'application agit comme le maitre du jeu pour la partie crée.

## Autres

Il est possible d'ajouter d'autres éléments de données selon les besoins de votre application.

# Fonctionnalités

Voici une liste des fonctionnalités à mettre dans votre application. Ici les fonctionnalités peuvent ou non représenter une page dans votre application. Vous devez penser votre application pour permettre ces fonctionnalités avec une interface conviviale pour vos utilisateurs.

## Connexion automatique

Lors de la première ouverture, un compte est créé sans intervention de l'utilisateur. Lors des ouvertures suivantes, l'utilisateur est reconnecté automatiquement et retrouve son profil. Cependant il est requis pour l'utilisateur d'avoir une photo et nom.

## Profil

* Si l'utilisateur n'a pas de profil, il doit être dirigé vers une page de création de profil (pseudo et photo).
* L'utilisateur peut modifier son pseudo et sa photo à partir d'une page de profil.

## Page d'administration

Il doit exister une page permettant de saisir, afficher (masquée) et modifier la clé d'API. La clé est sauvegardée localement dans l'appareil. Lorsque cette clef est définit il doit être possible pour l'utilisateur de l'application de crée une partie et donc l'application agit comment application maitre.

## Créer une salle (application maître)

* L'application maître crée une salle à l'aide de la cloud function (voir [Salle d'écho](#salle-décho)).
* Une fois la salle créée, l'application affiche l'identifiant de la salle **et un QR code** contenant cet identifiant.
* Le maître voit en temps réel les joueurs qui rejoignent la salle (roster), et offre une option pour démarrer la partie.

## Rejoindre une salle

Un joueur peut rejoindre une salle de deux façons :
* En entrant manuellement l'identifiant de la salle
* En **scannant le QR code** affiché par l'application maître avec la caméra de l'appareil

Si l'identifiant est invalide ou si la salle n'existe plus, l'application doit afficher un message clair à l'utilisateur.

## Le jeu

* Le jeu utilise le temps réel : plusieurs personnes jouent en même temps, chacun sur son appareil.
* L'application maître gère les règles et l'état officiel de la partie.
* Les actions des joueurs sont envoyées dans la salle d'écho et l'interface de chaque participant se met à jour sans action de sa part. (Sauf pour ses choix ou action dans la partie :))

## Pointage et résultats

* Le pointage est affiché en temps réel pour tous les participants de la salle.
* **Seul l'application maître peut modifier les points.** Un joueur ne doit pas pouvoir modifier un pointage, même en modifiant son application (les règles de sécurité Firebase doivent l'empêcher).
* **Seul l'application maître peut terminer le jeu** et afficher les résultats finaux à tous les participants.

# Salle d'écho

La salle d'écho est une cloud function déployée sur GCP. Elle agit comme une salle de discussion où les applications peuvent se connecter et envoyer des messages qui sont retransmis à **tous les participants de cette salle** (et uniquement de cette salle). La fonction ne connait pas votre jeu : elle ne fait que retransmettre les messages. C'est à vous de définir le format de vos messages et de gérer la logique de jeu dans l'application.

## API

>[!important] Le swagger vue dans le cours fut augmenté avec l'API de Echoroom : http://cegep.fdtt.space:8888/docs/


>[!important] Il y a un attribut optionnel qui n'apparait pas dans le Swagger car il fut ajouté à la dernière minute. L'attribut est `data` et permet de transmettre un objet dans le message. NOTE: L'objet doit être sérialisable



| Opération | Requête | Description |
| --------- | ------- | ----------- |
| Créer une salle | `GET /` avec l'en-tête `Authorization: Bearer <clé d'API>` | Retourne `{ "token": "..." }`. Ce token est l'**identifiant de la salle**. |
| Écouter une salle | `GET /{token}` | Ouvre un flux d'événements (Server-Sent Events). Le serveur envoie `data: {...}` à chaque message. Un premier message `{ "type": "connected" }` confirme la connexion. Retourne 404 si la salle n'existe pas. |
| Envoyer un message | `POST /{token}` avec le corps JSON `{ "user": "...", "text": "..." }` | Retransmet le message à tous les participants connectés à la salle. Le champ `text` est obligatoire (400 sinon). |

Chaque message reçu dans le flux a la forme suivante :

```json
{ "user": "pseudo", "text": "contenu", "timestamp": "2026-12-01T14:03:22.123Z" }
```

>[!important] Il y a un attribut optionnel qui n'apparait pas dans le Swagger car il fut ajouté à la dernière minute. L'attribut est `data` et permet de transmettre un objet dans le message. NOTE: L'objet doit être sérialisable

## Application de test

* Une application de démonstration et test est fourni par l'enseignant à : https://cegep.fdtt.space/echotest/

## Connection et stabilité

>[!warning] Ici il est possible que les sessions de streaming expire et votre code doit valider ce scénario pour ré-établir les connections et gérer les messages manqués. Vous devez indiquer dans votre rapport comment vous procédez.

## Hints

>[!hint] Ici la salle utilise une connexion http persistance donc ici vous utiliserez un `Stream` pour écouter les messages échangés entre les participants. 

>[!hint] Les patterns matching de Dart facilitent la gestion des messages entrants et sortants. Par exemple, définir une `sealed class` pour vos messages de jeu et utiliser un `switch` avec des patterns pour traiter chaque type de message (`switch (message) { case JoueurPret(:final pseudo) => ... }`). Vous pouvez aussi utiliser le destructuring de `Map` : `if (json case {'type': 'score', 'points': int points}) { ... }`.

>[!warning] La salle d'écho ne conserve **aucun historique**. Un joueur qui rejoint en retard ne reçoit pas les anciens messages. Utilisez Firebase pour l'état durable de la partie (roster, pointage, journal) et la salle d'écho pour les événements en temps réel.

# Sécurité Firebase

Il doit y avoir des règles de sécurité dans Firebase pour assurer les bonnes pratiques de sécurité et d'accès aux données. Les règles doivent permettre uniquement aux utilisateurs autorisés d'accéder aux données de l'application et des salles. Entre autres :

* Un utilisateur peut modifier uniquement son propre profil (et peut lire les profils des joueurs de sa salle).
* Par soucis de sécurité la clé d'API d'un utilisateur ne DOIT PAS être sauvegardé dans Firebase utiliser `shared_preferences` pour sauvegarder localement dans l'appareil.
* Seul le maître d'une salle peut modifier le pointage, l'état de la partie (dont la fin du jeu) et la salle pour la partie ou il est maitre. Il ne doit pas être possible de modifier les autres parties.
* Un joueur peut s'ajouter lui-même dans le roster de la salle, mais ne peut pas modifier les entrées des autres joueurs.
* Les règles de **Firebase Storage** doivent protéger les photos de profil (un utilisateur ne peut modifier que sa propre photo, la taille et le type de fichier sont limités).
* Un utilisateur non authentifié n'a accès à aucune donnée.

# Requis à implémenter

Pour ce travail, vous devrez implémenter l'application demandée. Vous devez aussi :
- Créer un test unitaire, un test de Widget et un test d'intégration
- Utiliser principalement la librairie Providers pour faire la gestion d'état
- Faire le déploiement en mode test internes de votre application dans le Google Play Console, avec au moins l'enseignants comme testeurs :
	- tremblaydidier@gmail.com

## Déploiement en tests internes

Vous devez déployer votre application sur Google Play en mode tests internes, et mettre le lien pour installer votre application déployée dans le fichier "readme.md". Pour cette application, assurez-vous que votre projet soit créé avec votre numéro de matricule tel que "gamenight25252525" (où 252525 représente votre matricule étudiant).

>[!hint] Ici pour vous faciliter la vie, créer votre projet dès le début avec le bon nom et ne pas oublier d'utiliser une organisation pour permettre votre déploiement.

# Mini test 3

Pour le minitest qui est à remettre le 20 nombre. Vous devez fournir un document PDF par Teams à votre enseignant (Un PDF par équipe)

- Liste des étudiants dans votre équipe (ou votre nom si vous faites cavalier seul)
- Un nom d'équipe qui sera utiliser pour la création du projet GitHub
- Concept de jeu (ou application si vous décidez de proposer un projet alternatif)
- Sommaire expliquant comment vous prévoyez utiliser la salle d'Echo pour permettre le fonctionnement de l'application. 
    - Il est a noté que vous pourrez changer votre vu en cours de route ici c'est pour permettre de voir si vous avez une vision qui est réalisable ou problématique.

# Matériel à remettre

* Code de l'application (en utilisant Github dans le répertoire TP-final)
* Fichier readme.md pour contenir les informations suivantes (à mettre dans le même répertoire):
    * Description de votre jeu et des règles
    * Explication du fonctionnement de la salle d'écho dans votre application (messages échangés, rôle du maître et des joueurs)
    * Description des collections et documents Firebase utilisés (structure de vos bases de données)
    * Règles de sécurité implémentées pour protéger Firebase : Firestore et Storage (contenu du tab « Règles »)
    * Lien d'installation de votre application
    * Lien vers la vidéo
* Vidéo de 15 minutes où vous répondrez à l'entrevue de la grille de correction
	* Mettre le lien vers la vidéo dans le fichier readme.md
	* Recommandation : utilisez [Microsoft Stream](https://www.microsoft.com/en-ca/microsoft-365/microsoft-stream) pour facilement créer une vidéo partageable 

>[!danger] Ne mettez jamais la clé d'API dans votre dépôt Github (code, readme ou captures d'écran). Une clé exposée sera révoquée et entraînera une pénalité.


## Grille d'évaluation:

| Pondération | Fonctionnalité/Aspect                                                                                                                                                                                                                                                                                                             |
| ----------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 10          | Le déploiement est fait et l'application fonctionne avec un icône bien implémenté                                                                                                                                                                                                                                                 |
| 10          | Les règles de sécurité Firebase (Firestore et Storage) limitent l'accès aux utilisateurs autorisés                                                                                                                                                                                                                                |
| 10          | L'aspect responsive est géré incluant un mode portrait et paysage.                                                                                                                                                                                                                                                                |
| 10          | L'utilisateur peut modifier son profil                                                                                                                                                                                                                                                                                            |
| 4           | Les joueurs voient les pseudos et photos des autres joueurs de la salle sans pouvoir les modifier                                                                                                                                                                                                                                 |
| 4           | L'application maître peut créer une salle avec la cloud function                                                                                                                                                                                                                                                                  |
| 4           | Un joueur peut rejoindre une salle avec l'identifiant                                                                                                                                                                                                                                                                             |
| 4           | Un joueur peut rejoindre une salle en scannant le QR code affiché par le maître                                                                                                                                                                                                                                                   |
| 4           | Page d'administration : la clé d'API est saisie, sauvegardée dans Firebase, protégée, et accessible seulement à l'application maître                                                                                                                                                                                              |
| 4           | Le jeu est fonctionnel, en temps réel, avec plusieurs joueurs simultanés et d'une complexité suffisante                                                                                                                                                                                                                           |
| 4           | Le pointage est affiché en temps réel et seul le maître peut le modifier                                                                                                                                                                                                                                                          |
| 4           | Le journal et le roster de la partie sont enregistrés dans Firebase                                                                                                                                                                                                                                                               |
| 4           | Seul le maître peut terminer le jeu et les résultats finaux sont affichés à tous                                                                                                                                                                                                                                                  |
| 4           | Le jeu est robuste vs les communications dans la salle                                                                                                                                                                                                                                                                            |
|             |                                                                                                                                                                                                                                                                                                                                   |
| 20          | Qualité de l'interface : <br>- l'interface est bien adaptée pour un utilisateur d'application mobile<br>- l'application est attrayante visuellement<br>- l'application fonctionne en mode portrait et paysage<br>(Il n'est pas possible d'avoir tous les points pour cet élément si des fonctionnalités majeures sont manquantes) |

# Librairies

Les librairies suivantes peuvent être utilisées pour vous permettre de réaliser le travail. Bien entendu d'autres librairies pourront et devront être utilisées. Il vous revient de valider leur compatibilité avec votre version de Flutter et de l'émulateur/appareil.

| Besoin                        | Librairie                                   |
| ----------------------------- | ------------------------------------------- |
| Authentification              | https://pub.dev/packages/firebase_auth      |
| Base de données               | https://pub.dev/packages/cloud_firestore    |
| Stockage des photos de profil | https://pub.dev/packages/firebase_storage   |
| Photo (caméra / galerie)      | https://pub.dev/packages/image_picker       |
| Affichage d'un QR code        | https://pub.dev/packages/qr_flutter         |
| Scan d'un QR code             | https://pub.dev/packages/mobile_scanner     |
| Appels HTTP et flux (SSE)     | https://pub.dev/packages/http               |
| Gestion d'état                | https://pub.dev/packages/provider           |
| Configuration local           | https://pub.dev/packages/shared_preferences |
