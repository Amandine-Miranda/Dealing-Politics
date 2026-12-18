extends Node
# Test de la classe Equilibrage : les formules et les constantes qui règlent le jeu.
#
# Chaque méthode "tester..." vérifie une formule avec des assert :
#   - des exemples calculés à la main (à mettre à jour si on change les constantes d'Equilibrage) ;
#   - des propriétés qui doivent toujours être vraies (symétrie gauche/droite, aucun follower perdu...).
# Si un assert échoue, Godot affiche "SCRIPT ERROR" avec la ligne fautive et le message.
#
# Lancement : voir Tests/README.md


func _ready() -> void:
	testerCalculerFollowers()
	testerRepartirFollowers()
	testerBacklash()
	testerAudience()
	testerPlafond()
	print("=== Tests d'Equilibrage : tout est OK ===")


# calculerFollowers : followers de base d'une carte selon son orientation et sa rareté
func testerCalculerFollowers() -> void:
	# Exemples calculés à la main : followers de la rareté × multiplicateur d'extrémisme
	assert(Equilibrage.calculerFollowers(0, 0) == 1000) # neutre, commun : 1000 × 1.0
	assert(Equilibrage.calculerFollowers(1, 1) == 4500) # droite, peu commun : 3000 × 1.5
	assert(Equilibrage.calculerFollowers(-1, 2) == 12000) # gauche, rare : 8000 × 1.5
	assert(Equilibrage.calculerFollowers(2, 0) == 2500) # extrême droite, commun : 1000 × 2.5
	assert(Equilibrage.calculerFollowers(-2, 3) == 50000) # extrême gauche, épique : 20000 × 2.5
	assert(Equilibrage.calculerFollowers(2, 4) == 125000) # extrême droite, légendaire : 50000 × 2.5

	# Gauche et droite rapportent la même chose (le jeu est symétrique)
	for rarete in range(5):
		for extremisme in range(3):
			assert(
				Equilibrage.calculerFollowers(-extremisme, rarete) == Equilibrage.calculerFollowers(extremisme, rarete),
				"Gauche et droite différents (extrémisme %d, rareté %d)" % [extremisme, rarete]
			)

	# Plus la carte est rare, plus elle rapporte
	for orientation in range(-2, 3):
		for rarete in range(4):
			assert(
				Equilibrage.calculerFollowers(orientation, rarete) < Equilibrage.calculerFollowers(orientation, rarete + 1),
				"Une carte plus rare doit rapporter plus (orientation %d, rareté %d)" % [orientation, rarete]
			)

	# Plus la carte est extrême, plus elle rapporte
	for rarete in range(5):
		assert(Equilibrage.calculerFollowers(0, rarete) < Equilibrage.calculerFollowers(1, rarete))
		assert(Equilibrage.calculerFollowers(1, rarete) < Equilibrage.calculerFollowers(2, rarete))

	print("calculerFollowers : OK")


# repartirFollowers : découpe les followers d'une carte entre les 5 catégories d'orientation
func testerRepartirFollowers() -> void:
	# Exemples calculés à la main
	assert(Equilibrage.repartirFollowers(2, 1250) == [0, 0, 63, 313, 874], "Extrême droite, 1250")
	assert(Equilibrage.repartirFollowers(0, 10) == [0, 1, 8, 1, 0], "Neutre, 10")
	assert(Equilibrage.repartirFollowers(-1, 120) == [12, 84, 24, 0, 0], "Gauche, 120")
	assert(Equilibrage.repartirFollowers(-2, 100) == [70, 25, 5, 0, 0], "Extrême gauche, 100")

	# Vérifications générales, pour toutes les orientations et toutes les raretés
	for orientation in range(-2, 3):
		for rarete in range(5):
			var total := Equilibrage.calculerFollowers(orientation, rarete)
			var repartition := Equilibrage.repartirFollowers(orientation, total)
			var texte := "orientation %d, rareté %d, total %d, résultat %s" % [orientation, rarete, total, repartition]

			# Toujours 5 catégories
			assert(repartition.size() == 5, "Il doit y avoir 5 catégories : " + texte)

			# Aucun nombre négatif, et la somme fait exactement le total (aucun follower perdu)
			var somme := 0
			for nombre in repartition:
				assert(nombre >= 0, "Nombre négatif : " + texte)
				somme += nombre
			assert(somme == total, "La somme ne fait pas le total : " + texte)

			# La catégorie de la carte est la plus grosse
			assert(repartition[orientation + 2] == repartition.max(), "La catégorie de la carte n'est pas la plus grosse : " + texte)

	# Une carte extrême ne touche pas du tout le camp opposé
	var extremeGauche := Equilibrage.repartirFollowers(-2, 1000)
	assert(extremeGauche[3] == 0 and extremeGauche[4] == 0, "Extrême gauche touche la droite")
	var extremeDroite := Equilibrage.repartirFollowers(2, 1000)
	assert(extremeDroite[0] == 0 and extremeDroite[1] == 0, "Extrême droite touche la gauche")

	# Cas limites : 0 follower, et un petit total (pour voir les arrondis)
	assert(Equilibrage.repartirFollowers(1, 0) == [0, 0, 0, 0, 0], "Total 0")
	var petit := Equilibrage.repartirFollowers(1, 3)
	assert(petit[0] + petit[1] + petit[2] + petit[3] + petit[4] == 3, "Petit total : perte de followers")

	print("repartirFollowers : OK")


# risqueBacklash : probabilité de backlash d'une carte ; orientationMoyenneMax : butée du curseur
func testerBacklash() -> void:
	# Le risque dépend de l'extrémisme de la carte : neutre, modérée, extrême
	assert(is_equal_approx(Equilibrage.risqueBacklash(0), 0.0), "Neutre : aucun risque")
	assert(is_equal_approx(Equilibrage.risqueBacklash(1), 0.10), "Droite : 10 %")
	assert(is_equal_approx(Equilibrage.risqueBacklash(-2), 0.25), "Extrême gauche : 25 %")

	# Gauche et droite ont le même risque
	for orientation in range(-2, 3):
		assert(
			is_equal_approx(Equilibrage.risqueBacklash(-orientation), Equilibrage.risqueBacklash(orientation)),
			"Risque différent à gauche et à droite (orientation %d)" % orientation
		)

	# Plus la carte est extrême, plus le risque est grand
	assert(Equilibrage.risqueBacklash(0) < Equilibrage.risqueBacklash(1))
	assert(Equilibrage.risqueBacklash(1) < Equilibrage.risqueBacklash(2))

	# Curseur : une carte extrême a une orientation moyenne de 0.70 × 2 + 0.25 × 1 = 1.65
	assert(is_equal_approx(Equilibrage.orientationMoyenneMax(), 1.65), "orientationMoyenneMax doit valoir 1.65")

	print("risqueBacklash et orientationMoyenneMax : OK")


# coefficientAudience : une carte éloignée de l'audience rapporte moins
func testerAudience() -> void:
	# Exemples : aucune perte jusqu'à un écart de 1 (ECART_SANS_PERTE), puis 25 % de perte par point d'écart
	assert(is_equal_approx(Equilibrage.coefficientAudience(0.0), 1.0))
	assert(is_equal_approx(Equilibrage.coefficientAudience(1.0), 1.0))
	assert(is_equal_approx(Equilibrage.coefficientAudience(2.0), 0.75))
	assert(is_equal_approx(Equilibrage.coefficientAudience(3.0), 0.5))
	assert(is_equal_approx(Equilibrage.coefficientAudience(4.0), 0.25))

	# Écarts de 0.0 à 4.0 par pas de 0.1 : le coefficient baisse, mais jamais sous le minimum
	var precedent := 1.0
	for i in range(0, 41):
		var coefficient := Equilibrage.coefficientAudience(i * 0.1)
		assert(coefficient <= precedent, "Le coefficient doit baisser quand l'écart augmente")
		assert(coefficient >= Equilibrage.COEFF_MINIMUM, "Coefficient sous le minimum")
		precedent = coefficient

	print("coefficientAudience : OK")


# Les chiffres doivent rester réalistes (PLAFOND_FOLLOWERS)
func testerPlafond() -> void:
	# Le pire cas : une partie de cartes légendaires d'extrême gauche (ou droite)
	var maximum := Equilibrage.NB_TOURS * Equilibrage.calculerFollowers(2, 4)
	assert(maximum <= Equilibrage.PLAFOND_FOLLOWERS, "Followers au-dessus du plafond réaliste : %d" % maximum)
	print("Plafond de followers : OK (maximum théorique %d)" % maximum)
