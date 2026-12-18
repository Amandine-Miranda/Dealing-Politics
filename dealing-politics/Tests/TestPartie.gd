extends Node
# Test de la classe Partie : l'état d'une partie (followers, tours, backlash, curseur, boutiques).
#
# Chaque méthode "tester..." joue des cartes créées à la main et compare l'état de la partie
# avec des valeurs calculées à la main (à mettre à jour si on change les constantes d'Equilibrage).
# Sans tirage donné, jouerCarte ne fait jamais de backlash : les tests sont donc toujours
# reproductibles. Pour tester le backlash, on donne le tirage nous-mêmes (0.0 = backlash sûr,
# 0.5 = pas de backlash).
# Si un assert échoue, Godot affiche "SCRIPT ERROR" avec la ligne fautive et le message.
#
# Lancement : voir Tests/README.md


func _ready() -> void:
	testerEnums()
	testerPlusieursCartes()
	testerAucunFollowerPerdu()
	testerLectureDesFollowers()
	testerOuvertureDesBoutiques()
	testerTours()
	testerBacklash()
	testerCompteurBacklashs()
	testerFermetureDesBoutiques()
	testerCurseur()
	testerAudience()
	testerCoherenceEtVoix()
	testerBilan()
	print("=== Tests de Partie : tout est OK ===")


# Crée une carte pour les tests (seuls l'orientation et la rareté comptent ici)
func creerCarte(orientation: StructureCarte.Orientation, rarete: int) -> StructureCarte:
	return StructureCarte.new("Carte de test", "Description de test", orientation, rarete)


# Les noms des enums correspondent bien aux nombres utilisés dans les JSON et dans Partie
func testerEnums() -> void:
	assert(StructureCarte.Orientation.values() == [-2, -1, 0, 1, 2])
	assert(StructureCarte.Rarete.values() == [0, 1, 2, 3, 4])
	print("Enums Orientation et Rarete : OK")


# Quatre cartes d'affilée : les followers gagnés dépendent de l'audience du moment
func testerPlusieursCartes() -> void:
	var partie := Partie.new()
	assert(partie.toursRestants == Equilibrage.NB_TOURS)
	assert(partie.followersParOrientation == [0, 0, 0, 0, 0])

	# Carte 1 : gauche, rare (2) : 12 000 followers, répartis [1200, 8400, 2400, 0, 0]
	# (première carte : l'audience est vide, elle rapporte tout)
	partie.jouerCarte(creerCarte(StructureCarte.Orientation.GAUCHE, 2))
	assert(partie.followersParOrientation == [1200, 8400, 2400, 0, 0])

	partie.finirTour()
	assert(partie.toursRestants == Equilibrage.NB_TOURS - 1)

	# Carte 2 : droite, peu commune (1) : 4500 de base, mais l'audience est à gauche (moyenne -0.9).
	# Écart de 1.9, coefficient 0.775 : 3487 followers, répartis [0, 0, 697, 2441, 349]
	partie.jouerCarte(creerCarte(StructureCarte.Orientation.DROITE, 1))
	assert(partie.followersParOrientation == [1200, 8400, 3097, 2441, 349])

	# Carte 3 : extrême droite, commune (0) : 2500 de base, l'audience est encore à gauche (-0.49).
	# Écart de 2.49, coefficient 0.626 : 1565 followers, répartis [0, 0, 78, 391, 1096]
	partie.jouerCarte(creerCarte(StructureCarte.Orientation.EXTREME_DROITE, 0))
	assert(partie.followersParOrientation == [1200, 8400, 3175, 2832, 1445])

	# Carte 4 : neutre, légendaire (4) : l'audience est presque au centre (-0.30), écart sous 1 :
	# elle rapporte ses 50 000 followers en entier
	partie.jouerCarte(creerCarte(StructureCarte.Orientation.NEUTRE, 4))
	assert(partie.followersParOrientation == [1200, 13400, 43175, 7832, 1445])
	print("Plusieurs cartes d'affilée : OK")


# 200 cartes tirées au hasard : la somme des followers doit être exactement la somme des gains
func testerAucunFollowerPerdu() -> void:
	var generateur := GenerateurCartes.new()
	var partie := Partie.new()
	var attendu := 0
	for i in range(200):
		var uneCarte := generateur.piocherCartes(1)[0]
		attendu += partie.followersRapportes(uneCarte)   # à calculer avant jouerCarte : dépend de l'audience du moment
		partie.jouerCarte(uneCarte)

	var somme := 0
	for nombre in partie.followersParOrientation:
		assert(nombre >= 0, "Nombre de followers négatif")
		somme += nombre
	assert(somme == attendu, "Des followers ont été perdus : %d au lieu de %d" % [somme, attendu])
	print("200 cartes au hasard : OK")


# Lecture des followers : totalFollowers, followersDe et pourcentageDe
func testerLectureDesFollowers() -> void:
	var partie := Partie.new()
	assert(partie.totalFollowers() == 0)
	assert(partie.pourcentageDe(StructureCarte.Orientation.NEUTRE) == 0.0)   # partie vide : pas de division par 0

	# Carte de gauche, rare (2) : 8000 followers de base × 1.5 = 12 000
	partie.jouerCarte(creerCarte(StructureCarte.Orientation.GAUCHE, 2))
	assert(partie.totalFollowers() == 12000)
	assert(partie.followersDe(StructureCarte.Orientation.EXTREME_GAUCHE) == 1200)
	assert(partie.followersDe(StructureCarte.Orientation.GAUCHE) == 8400)
	assert(partie.followersDe(StructureCarte.Orientation.NEUTRE) == 2400)
	assert(is_equal_approx(partie.pourcentageDe(StructureCarte.Orientation.EXTREME_GAUCHE), 10.0))
	assert(is_equal_approx(partie.pourcentageDe(StructureCarte.Orientation.GAUCHE), 70.0))
	assert(is_equal_approx(partie.pourcentageDe(StructureCarte.Orientation.NEUTRE), 20.0))

	# Les 5 pourcentages font toujours 100
	var sommePourcentages := 0.0
	for orientation in StructureCarte.Orientation.values():
		sommePourcentages += partie.pourcentageDe(orientation)
	assert(is_equal_approx(sommePourcentages, 100.0))
	print("Lecture des followers : OK")


# Les boutiques sont fermées sous le seuil d'followers (Equilibrage.SEUIL_STORES, 15 000), ouvertes au-dessus
func testerOuvertureDesBoutiques() -> void:
	var partie := Partie.new()
	assert(not partie.storesDebloques())
	partie.jouerCarte(creerCarte(StructureCarte.Orientation.GAUCHE, 2))   # 12 000 followers : pas encore assez
	assert(not partie.storesDebloques())
	partie.jouerCarte(creerCarte(StructureCarte.Orientation.NEUTRE, 2))   # +8000 = 20 000 followers
	assert(partie.storesDebloques())
	print("Ouverture des boutiques : OK")


# Les tours vont de 1 à NB_TOURS, puis la partie est terminée
func testerTours() -> void:
	var partie := Partie.new()
	assert(partie.numeroTour() == 1)
	for i in range(Equilibrage.NB_TOURS - 1):
		assert(partie.numeroTour() == i + 1)
		assert(not partie.estTerminee())
		partie.finirTour()

	# Tous les tours sauf le dernier sont finis : on est au dernier tour
	assert(partie.numeroTour() == Equilibrage.NB_TOURS)
	assert(not partie.estTerminee())
	partie.finirTour()
	assert(partie.estTerminee())
	print("Tours et fin de partie : OK")


# Backlash : le risque affiché, puis le tirage (0.5 = pas de backlash, 0.0 = backlash)
func testerBacklash() -> void:
	var gaucheRare := creerCarte(StructureCarte.Orientation.GAUCHE, 2)       # [1200, 8400, 2400, 0, 0]
	var droiteCommune := creerCarte(StructureCarte.Orientation.DROITE, 0)    # 1500 de base, 1162 devant une audience de gauche

	# Le risque affiché pour la vue
	var partie := Partie.new()
	assert(is_equal_approx(partie.risqueBacklash(droiteCommune), 0.10))
	assert(is_equal_approx(partie.risqueBacklash(creerCarte(StructureCarte.Orientation.NEUTRE, 0)), 0.0))

	# Tirage trop haut : pas de backlash. droiteCommune rapporte 1162 followers : [0, 0, 232, 814, 116]
	partie = Partie.new()
	partie.jouerCarte(gaucheRare)
	assert(partie.jouerCarte(droiteCommune, 0.5) == 0)
	assert(partie.followersParOrientation == [1200, 8400, 2632, 814, 116])

	# Tirage 0.0 : backlash, l'extrême gauche et la gauche (éloignées de la droite) perdent 30 %
	# La méthode renvoie le nombre de followers perdus : 360 + 2520 = 2880
	partie = Partie.new()
	partie.jouerCarte(gaucheRare)
	assert(partie.jouerCarte(droiteCommune, 0.0) == 2880)
	assert(partie.followersParOrientation == [840, 5880, 2632, 814, 116])
	assert(partie.totalFollowers() == 10282)

	# Une carte neutre ne provoque jamais de backlash, même avec le plus petit tirage
	partie = Partie.new()
	assert(partie.jouerCarte(creerCarte(StructureCarte.Orientation.NEUTRE, 2), 0.0) == 0)
	print("Backlash : OK")


# nbBacklashs compte seulement les vrais backlashs
func testerCompteurBacklashs() -> void:
	var partie := Partie.new()
	assert(partie.nbBacklashs == 0)
	partie.jouerCarte(creerCarte(StructureCarte.Orientation.GAUCHE, 2))
	partie.jouerCarte(creerCarte(StructureCarte.Orientation.DROITE, 0), 0.5)   # pas de backlash
	assert(partie.nbBacklashs == 0)
	partie.jouerCarte(creerCarte(StructureCarte.Orientation.DROITE, 0), 0.0)   # backlash
	assert(partie.nbBacklashs == 1)
	print("Compteur de backlashs : OK")


# Au 3e backlash, l'organisation opposée au joueur ferme sa boutique
func testerFermetureDesBoutiques() -> void:
	# Joueur à gauche : ce sont les sponsors qui ferment
	var extremeGaucheRare := creerCarte(StructureCarte.Orientation.EXTREME_GAUCHE, 2)
	var partie := Partie.new()
	partie.jouerCarte(extremeGaucheRare)   # 20 000 followers : les boutiques s'ouvrent
	assert(partie.storeDisponible(StructureCarte.Organisme.CNC))

	# 1er et 2e backlash : aucune boutique ne ferme encore
	partie.jouerCarte(extremeGaucheRare, 0.0)
	partie.jouerCarte(extremeGaucheRare, 0.0)
	assert(partie.nbBacklashs == 2)
	assert(partie.storeDisponible(StructureCarte.Organisme.SPONSORS))

	# 3e backlash : les sponsors ferment, le CNC reste ouvert
	partie.jouerCarte(extremeGaucheRare, 0.0)
	assert(partie.nbBacklashs == 3)
	assert(not partie.storeDisponible(StructureCarte.Organisme.SPONSORS))
	assert(partie.storeDisponible(StructureCarte.Organisme.CNC))

	# Joueur à droite : c'est le CNC qui ferme
	var extremeDroiteRare := creerCarte(StructureCarte.Orientation.EXTREME_DROITE, 2)
	partie = Partie.new()
	partie.jouerCarte(extremeDroiteRare)
	for i in range(3):
		partie.jouerCarte(extremeDroiteRare, 0.0)
	assert(not partie.storeDisponible(StructureCarte.Organisme.CNC))
	assert(partie.storeDisponible(StructureCarte.Organisme.SPONSORS))
	print("Fermeture des boutiques : OK")


# Curseur : positionCurseur va de -1 (tout à gauche) à +1 (tout à droite)
func testerCurseur() -> void:
	# Aucun follower : le curseur est au milieu
	var partie := Partie.new()
	assert(partie.positionCurseur() == 0.0)

	# Une carte de gauche : orientation moyenne -0.9, divisée par la butée orientationMoyenneMax (1.65)
	partie.jouerCarte(creerCarte(StructureCarte.Orientation.GAUCHE, 2))   # [1200, 8400, 2400, 0, 0]
	assert(is_equal_approx(partie.orientationMoyenne(), -0.9))
	assert(is_equal_approx(partie.positionCurseur(), -0.9 / 1.65))

	# Que des cartes d'extrême droite : le curseur est presque en butée
	partie = Partie.new()
	for i in range(5):
		partie.jouerCarte(creerCarte(StructureCarte.Orientation.EXTREME_DROITE, 2))
	assert(partie.positionCurseur() > 0.95 and partie.positionCurseur() <= 1.0)

	# Que des cartes d'extrême gauche : en butée de l'autre côté
	partie = Partie.new()
	for i in range(5):
		partie.jouerCarte(creerCarte(StructureCarte.Orientation.EXTREME_GAUCHE, 2))
	assert(partie.positionCurseur() < -0.95 and partie.positionCurseur() >= -1.0)
	print("Curseur : OK")


# Audience : une carte du même camp rapporte tout, une carte de l'autre camp rapporte moins
func testerAudience() -> void:
	var extremeGaucheCommune := creerCarte(StructureCarte.Orientation.EXTREME_GAUCHE, 0)
	var extremeDroiteCommune := creerCarte(StructureCarte.Orientation.EXTREME_DROITE, 0)

	var partie := Partie.new()
	assert(partie.followersRapportes(extremeDroiteCommune) == 2500)   # audience vide : tout
	partie.jouerCarte(extremeGaucheCommune)   # [1750, 625, 125, 0, 0], orientation moyenne -1.65
	assert(partie.followersRapportes(extremeGaucheCommune) == 2500)   # même camp : tout
	assert(partie.followersRapportes(extremeDroiteCommune) == 843)    # camp opposé : 2500 × 0.3375
	partie.jouerCarte(extremeDroiteCommune)
	assert(partie.followersParOrientation == [1750, 625, 167, 211, 590])

	# Audience de gauche : une carte de droite rapporte moins qu'une carte de gauche de même rareté
	var gaucheRare := creerCarte(StructureCarte.Orientation.GAUCHE, 2)
	var droiteCommune := creerCarte(StructureCarte.Orientation.DROITE, 0)
	partie = Partie.new()
	partie.jouerCarte(gaucheRare)
	assert(partie.followersRapportes(gaucheRare) == 12000)    # même camp : tout
	assert(partie.followersRapportes(droiteCommune) == 1162)  # camp opposé : 1500 × 0.775
	print("Audience : OK")


# Cohérence (cartes proches de l'audience du moment), part d'extrêmes et voix estimées pour le bilan
func testerCoherenceEtVoix() -> void:
	# Partie vide : pas de division par 0
	var partie := Partie.new()
	assert(partie.coherence() == 0.0)

	# La première carte est cohérente par définition (l'audience est vide)
	partie.jouerCarte(creerCarte(StructureCarte.Orientation.GAUCHE, 2))   # 12 000 followers, audience à -0.9
	assert(is_equal_approx(partie.coherence(), 1.0))
	assert(partie.estCoherente())

	# Partie cohérente, peu de backlashs : 2 % des followers deviennent des voix (12 000 × 0.02 = 240)
	assert(partie.voixEstimees() == 240)

	# Une carte d'extrême droite devant une audience de gauche (écart 2.9) n'est pas cohérente : 1 carte sur 2
	partie.jouerCarte(creerCarte(StructureCarte.Orientation.EXTREME_DROITE, 0))
	assert(is_equal_approx(partie.coherence(), 0.5))
	assert(not partie.estCoherente())

	# Partie incohérente : seulement 0.5 % des followers deviennent des voix
	assert(partie.voixEstimees() == roundi(partie.totalFollowers() * Equilibrage.TAUX_INFLUENCE))

	# Une seule carte extrême commune de gauche : [1750, 625, 125, 0, 0], donc 70 % aux extrêmes
	partie = Partie.new()
	partie.jouerCarte(creerCarte(StructureCarte.Orientation.EXTREME_GAUCHE, 0))
	assert(is_equal_approx(partie.partExtreme(), 70.0))

	# Cohérent, mais 3 backlashs : le bonus de cohérence est perdu (taux de base, 0.5 %)
	var extremeGaucheRare := creerCarte(StructureCarte.Orientation.EXTREME_GAUCHE, 2)
	partie = Partie.new()
	partie.jouerCarte(extremeGaucheRare)
	for i in range(Equilibrage.SEUIL_BACKLASH_FERMETURE):
		partie.jouerCarte(extremeGaucheRare, 0.0)
	assert(partie.estCoherente())
	assert(partie.voixEstimees() == roundi(partie.totalFollowers() * Equilibrage.TAUX_INFLUENCE))
	print("Cohérence et voix : OK")


# Bilan de fin : followers perdus, boutiques fermées et les quatre verdicts
func testerBilan() -> void:
	var gaucheRare := creerCarte(StructureCarte.Orientation.GAUCHE, 2)
	var droiteCommune := creerCarte(StructureCarte.Orientation.DROITE, 0)

	# Un backlash : les followers perdus sont comptés (2880, comme dans testerBacklash)
	var partie := Partie.new()
	partie.jouerCarte(gaucheRare)
	partie.jouerCarte(droiteCommune, 0.0)
	assert(partie.followersPerdus == 2880)
	assert(partie.nbStoresFermes() == 0)

	# Trois backlashs d'un joueur de gauche : une boutique fermée (les sponsors)
	var extremeGaucheRare := creerCarte(StructureCarte.Orientation.EXTREME_GAUCHE, 2)
	partie = Partie.new()
	partie.jouerCarte(extremeGaucheRare)
	for i in range(Equilibrage.SEUIL_BACKLASH_FERMETURE):
		partie.jouerCarte(extremeGaucheRare, 0.0)
	assert(partie.nbStoresFermes() == 1)

	# Les quatre verdicts : (extrême ou modéré) × (cohérent ou non).
	# On ne compare pas les phrases mot à mot (on peut les reformuler) : chaque cas doit avoir son propre verdict.
	var extremeCoherent := Partie.new()
	extremeCoherent.jouerCarte(creerCarte(StructureCarte.Orientation.EXTREME_GAUCHE, 0))

	var extremeIncoherent := Partie.new()
	extremeIncoherent.jouerCarte(creerCarte(StructureCarte.Orientation.EXTREME_GAUCHE, 0))
	extremeIncoherent.jouerCarte(creerCarte(StructureCarte.Orientation.EXTREME_DROITE, 0))

	var modereCoherent := Partie.new()
	modereCoherent.jouerCarte(gaucheRare)

	var modereIncoherent := Partie.new()
	modereIncoherent.jouerCarte(gaucheRare)
	modereIncoherent.jouerCarte(droiteCommune)

	# Les parties sont bien celles qu'on croit
	assert(extremeCoherent.partExtreme() >= Equilibrage.SEUIL_PART_EXTREME and extremeCoherent.estCoherente())
	assert(extremeIncoherent.partExtreme() >= Equilibrage.SEUIL_PART_EXTREME and not extremeIncoherent.estCoherente())
	assert(modereCoherent.partExtreme() < Equilibrage.SEUIL_PART_EXTREME and modereCoherent.estCoherente())
	assert(modereIncoherent.partExtreme() < Equilibrage.SEUIL_PART_EXTREME and not modereIncoherent.estCoherente())

	var verdicts := [extremeCoherent.verdict(), extremeIncoherent.verdict(), modereCoherent.verdict(), modereIncoherent.verdict()]
	for i in range(verdicts.size()):
		assert(verdicts[i] != "", "Verdict vide (cas %d)" % i)
		for j in range(i + 1, verdicts.size()):
			assert(verdicts[i] != verdicts[j], "Deux cas différents ont le même verdict (cas %d et %d)" % [i, j])
	print("Bilan de fin : OK")
