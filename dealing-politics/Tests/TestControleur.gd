extends Node
# Test du contrôleur (ControleurPartie) : c'est lui que la Vue utilise pour jouer.
#
# On vérifie ce que la Vue attend : la main, le tour qui avance, les signaux, l'orientation
# moyenne pour la jauge, la fin de partie et l'accès aux boutiques.
# Si un assert échoue, Godot affiche "SCRIPT ERROR" avec la ligne fautive et le message.
#
# Lancement : voir Tests/README.md


func _ready() -> void:
	testerDemarrage()
	testerJouerUneCarte()
	testerPasserTour()
	testerOrientationPourLaVue()
	testerPartieComplete()
	testerBoutique()
	testerBacklash()
	print("=== Tests du contrôleur : tout est OK ===")


# Au début : une main complète, aucun follower, boutiques fermées
func testerDemarrage() -> void:
	var controleur := ControleurPartie.new()
	assert(controleur.obtenirMain().size() == Equilibrage.TAILLE_MAIN, "La main doit avoir TAILLE_MAIN cartes")
	assert(controleur.obtenirTotalFollowers() == 0, "Aucun follower au départ")
	assert(not controleur.storesDebloques(), "Les boutiques sont fermées au départ")
	print("Démarrage : OK")


# jouerCarte : le tour avance, des followers sont gagnés, la Vue est prévenue par deux signaux
func testerJouerUneCarte() -> void:
	var controleur := ControleurPartie.new()

	# Une fonction anonyme ne peut pas modifier une variable locale : on compte les signaux
	# dans un dictionnaire, qui lui est bien partagé.
	var compteurs := {"main": 0, "tour": 0}
	controleur.mainChangee.connect(func(_main): compteurs["main"] += 1)
	controleur.tourTermine.connect(func(): compteurs["tour"] += 1)

	var tourAvant := controleur.obtenirNumeroTour()
	controleur.jouerCarte(controleur.obtenirMain()[0])

	assert(controleur.obtenirNumeroTour() == tourAvant + 1, "Le tour doit avancer")
	assert(controleur.obtenirTotalFollowers() > 0, "Des followers doivent être gagnés")
	assert(compteurs["tour"] == 1, "Le signal tourTermine doit être envoyé une fois")
	assert(compteurs["main"] == 1, "Le signal mainChangee doit être envoyé une fois")
	assert(controleur.obtenirMain().size() == Equilibrage.TAILLE_MAIN, "La nouvelle main doit être complète")
	print("jouerCarte : OK")


# passerTour : le tour avance sans gagner de followers
func testerPasserTour() -> void:
	var controleur := ControleurPartie.new()
	var tourAvant := controleur.obtenirNumeroTour()
	controleur.passerTour()
	assert(controleur.obtenirNumeroTour() == tourAvant + 1, "Le tour doit avancer")
	assert(controleur.obtenirTotalFollowers() == 0, "Aucun follower gagné en passant le tour")
	print("passerTour : OK")


# La Vue attend l'orientation moyenne sur une échelle de 0 (extrême gauche) à 100 (extrême droite)
func testerOrientationPourLaVue() -> void:
	var controleur := ControleurPartie.new()
	controleur.jouerCarte(StructureCarte.new("Test", "Carte de test", 2, 0))   # extrême droite, commune
	var valeur := controleur.obtenirOrientationMoyenne()
	assert(valeur >= 0.0 and valeur <= 100.0, "Orientation hors de 0 à 100 : " + str(valeur))
	assert(valeur > 90.0, "Extrême droite : l'orientation devrait être proche de 100, reçu " + str(valeur))
	print("Orientation moyenne pour la Vue : OK")


# Une partie entière : elle se termine après NB_TOURS cartes jouées, avec un seul signal de fin
func testerPartieComplete() -> void:
	var controleur := ControleurPartie.new()
	var compteurs := {"fin": 0}
	controleur.partieTerminee.connect(func(): compteurs["fin"] += 1)

	for i in range(Equilibrage.NB_TOURS):
		assert(not controleur.partieEstTerminee(), "La partie ne doit pas finir avant le tour %d" % Equilibrage.NB_TOURS)
		controleur.jouerCarte(controleur.obtenirMain()[0])

	assert(controleur.partieEstTerminee(), "La partie doit être terminée après NB_TOURS tours")
	assert(compteurs["fin"] == 1, "Le signal partieTerminee doit être envoyé une seule fois")
	assert(controleur.obtenirMain().is_empty(), "La main doit être vide à la fin")
	print("Partie complète : OK")


# Les boutiques : fermées au départ, ouvertes quand on a assez de followers
func testerBoutique() -> void:
	var controleur := ControleurPartie.new()
	assert(controleur.ouvrirBoutique(StructureCarte.Organisme.CNC).is_empty(), "Boutique fermée au départ")

	# Une carte neutre légendaire rapporte 50 000 followers : bien au-dessus du seuil
	controleur.jouerCarte(StructureCarte.new("Test", "Carte légendaire de test", 0, 4))
	assert(controleur.storesDebloques(), "Boutiques débloquées avec assez de followers")
	assert(controleur.storeDisponible(StructureCarte.Organisme.CNC), "La boutique CNC doit être disponible")
	var offres := controleur.ouvrirBoutique(StructureCarte.Organisme.CNC)
	assert(offres.size() == Equilibrage.NB_OFFRES_STORE, "La boutique doit proposer NB_OFFRES_STORE offres")
	print("Boutique : OK")


# Backlash : le nombre de backlashs subis et le risque d'une carte, que la Vue affiche
func testerBacklash() -> void:
	var controleur := ControleurPartie.new()
	assert(controleur.obtenirNbBacklashs() == 0, "Aucun backlash au départ")

	var neutre := StructureCarte.new("Test", "Carte neutre de test", 0, 0)
	var extreme := StructureCarte.new("Test", "Carte extrême de test", 2, 0)
	assert(controleur.obtenirRisqueBacklash(neutre) == 0.0, "Une carte neutre n'a aucun risque")
	assert(controleur.obtenirRisqueBacklash(extreme) > 0.0, "Une carte extrême a un risque")
	print("Backlash : OK")
