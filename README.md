# T3 - Dealing Politics

## Présentation du projet

**Dealing Politics** est un jeu de cartes stratégique et pédagogique développé avec **Godot Engine** dans le cadre du projet T3 à l'Université de Strasbourg.

Le joueur y incarne un créateur de contenu politique qui cherche à développer son audience et son influence jusqu'à l'élection présidentielle, au fil d'une partie en **10 tours**. Le jeu met en lumière les mécaniques d'attention sur les réseaux sociaux : polarisation des discours, fidélité d'une communauté et écart entre visibilité en ligne et influence électorale réelle.

Au terme des 10 tours, un verdict évalue la cohérence éditoriale, la part d'audience radicale et estime le nombre de voix obtenues à l'élection.

## Aperçu

![Menu principal](screenshots/menu.jpeg)
![Tutoriel](screenshots/tutoriel.jpeg)
![Début de la partie](screenshots/debut-partie.jpeg)
![Boutique](screenshots/boutique.jpeg)
![Fin de partie](screenshots/fin.jpeg)

## Téléchargement

Des exécutables précompilés sont disponibles directement dans le dépôt :

- **Linux (x86_64)** : [`releases/linux/dealing-politics.x86_64`](releases/linux/dealing-politics.x86_64)
- **Windows (Desktop)** : [`releases/windows/dealing-politics.exe`](releases/windows/dealing-politics.exe)

## Installation et lancement

### Linux
1. Téléchargez le fichier [`releases/linux/dealing-politics.x86_64`](releases/linux/dealing-politics.x86_64).
2. Rendez le fichier exécutable puis lancez-le :
   ```bash
   chmod u+x dealing-politics.x86_64
   ./dealing-politics.x86_64
   ```

### Windows
1. Téléchargez le fichier [`releases/windows/dealing-politics.exe`](releases/windows/dealing-politics.exe).
2. Double-cliquez sur `dealing-politics.exe` pour lancer le jeu.

## Documentation

- **Wiki du projet** : [Accéder au Wiki](https://git.unistra.fr/placeholders/t3/-/wikis/home)
- **Auteurs et contributeurs** : Voir [`AUTHORS.md`](AUTHORS.md)

## Développement

### Outils et technologies utilisés

- **Moteur de jeu** : Godot Engine (4.7)
- **Langage** : GDScript
- **Données** : JSON
- **Gestion de versions** : Git (hébergé sur GitLab Unistra)

### Tests

Les tests se trouvent sur la branche `Tests`. 

Pour les exécuter :
1. Téléchargez le code source et déplacez vous dans le dossier créé : 
    ```bash
    git clone https://git.unistra.fr/placeholders/t3.git
    cd t3
    ```
2. Ouvrez le projet avec Godot Engine et lancez la suite de tests : 
    - Ouvrez le test souhaité dans le dossier `Tests/` ayant l'extension `.gd` 
    - Appuyez sur `F6` pour le lancer

Le résultat du test et les éventuelles erreurs seront dans la *console Godot*

## Licence

Ce projet est sous licence MIT, voir le fichier [LICENSE](LICENSE).
