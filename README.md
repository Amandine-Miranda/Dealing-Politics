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

- [ ] Créer une classe Partie avec pour attribut: 
    - [ ] Argent 
    - [ ] Nombre de Followers
    - [ ] Cohérence
    - [ ] Orientation politique (int entre 0 et 100)
