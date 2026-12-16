# T3

# To-Do List de base

## Architecture MVC
- [ ] Modèle
    - [ ] Tableau 2D de génération de carte (x: orientation politique, y: rareté, (x,y): action (string) et descritption de l'action de la carte) 
    - [ ] Cartes (objet générique, placeholder avec deux emplacements textes et changer les couleurs) **(WIP)**
    - [ ] Pioche (objet juste cliquable qui demande au modèle x cartes et les donne à la vue)
    - [ ] Personnage 
- [ ] Vue (Affichage/UI)
    - [ ] Scene de financements
    - [ ] Statistiques 
        - [ ] Followers
        - [ ] Argent
        - [ ] Nombre je jours restant sur la run
        - [ ] Nombre carte restante à jouer
    - [ ] Curseur reflétant le bord politique du joueur
- [ ] Controleur
    - Il gère les deux boucles de gameplay


# To-Do list Controleur - modèle 

- [x] Créer une classe Partie avec pour attribut: 
    - [x] Argent 
    - [x] Nombre de Followers
    - [x] Cohérence
    - [x] Orientation politique (int entre 0 et 100), initialisé à 50

CE DONT LE MODÈLE A BESOIN QUE LE CONTRÔLEUR FASSE : 

1. Créer UNE seule fois GenerateurCartes.new() et Partie.new() au début de la partie, et les garder.

2. Au début de chaque tour : tirer la main avec generateur.piocherCartes(Equilibrage.TAILLE_MAIN)
   et la garder (le modele ne la mémorise pas).

3. Quand le joueur joue une carte : appeler partie.jouerCarte(carte) PUIS partie.finirTour(), dans cet ordre.
   quand il passe :appeler seulement partie.finirTour().
   La carte passée à jouerCarte doit être une carte créée par le générateur (celle de la main ou de la boutique).

4. boutiques :
   - vérifier partie.storesDebloques() avant de les ouvrir ;
   - tirer les offres avec generateur.creerCartesStore(StructureCarte.Organisme.CNC, Equilibrage.NB_OFFRES_STORE),
     UNE seule fois par boutique et par tour, et garder les offres (si le joueur rouvre la boutique, mêmes offres) ;
   -si le joueur choisit une offre : partie.jouerCarte(offre) puis partie.finirTour() ;
   - si le joueur clique sur Retour : ne rien appeler.

5.  Après chaque tour : vérifier partie.estTerminee().
   Si oui : écran de fin. Sinon : nouveau tour.
   Ne plus appeler finirTour() ni numeroTour() une fois la partie terminée.

6. Pour mettre la vue à jour, lire l'état avec les méthodes de Partie : totalFollowers(), followersDe(orientation),
   orientationMoyenne() (le curseur) , numeroTour(), followersDeLaCarte(carte) (le « +X followers » d'une carte).

7. Ne jamais modifier les variables de Partie directement, et ne jamais recalculer les folloewrs soi-même :
   tout passe par jouerCarte() et finirTour().

8. ne pas écrire à la main les nbres 4, 3, 10 ou 150 : utiliser les constantes d'Equilibrage
   (TAILLE_MAIN, NB_OFFRES_STORE, NB_TOURS, SEUIL_STORES).

## Licence

Ce projet est sous licence MIT, voir le fichier [LICENSE](LICENSE).

