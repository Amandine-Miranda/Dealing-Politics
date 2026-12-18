extends Node
# Test de la classe GenerateurCartes : le chargement des deux fichiers JSON
# (CartesDeck.json et Stores.json) et le tirage des cartes.
#
# On vérifie que les données sont bien rangées, que les mains et les offres des boutiques
# ne contiennent jamais deux fois la même carte, et que les cartes des boutiques ont la bonne
# orientation (CNC à gauche, SPONSORS à droite).
# Si un assert échoue, Godot affiche "SCRIPT ERROR" avec la ligne fautive et le message.
#
# Lancement : voir Tests/README.md

var generateur := GenerateurCartes.new()


func _ready() -> void:
	testerChargement()
	testerMains()
	testerBoutiques()
	testerEnumOrganisme()
	print("=== Tests du générateur : tout est OK ===")


# Les cartes lues dans les fichiers JSON sont rangées par orientation (index = orientation + 2)
func testerChargement() -> void:
	assert(generateur.cartesParOrientation.size() == 5, "Il faut 5 orientations")
	for orientation in range(5):
		assert(not generateur.cartesParOrientation[orientation].is_empty(), "Aucune carte pour l'orientation d'index %d" % orientation)

	# Les cartes des boutiques sont rangées par organisme, puis par orientation (même index)
	assert(generateur.cartesStores.size() == 3, "3 cases : AUCUN, CNC, SPONSORS")
	for orientation in [-2, -1]:
		assert(not generateur.cartesStores[StructureCarte.Organisme.CNC][orientation + 2].is_empty(), "CNC vide pour l'orientation %d" % orientation)
	for orientation in [1, 2]:
		assert(not generateur.cartesStores[StructureCarte.Organisme.SPONSORS][orientation + 2].is_empty(), "SPONSORS vide pour l'orientation %d" % orientation)

	print("Chargement des JSON : OK")


# piocherCartes : une main de TAILLE_MAIN cartes, toutes différentes (tirage sans remise)
func testerMains() -> void:
	for i in range(100):
		var main: Array[StructureCarte] = generateur.piocherCartes(Equilibrage.TAILLE_MAIN)
		assert(main.size() == Equilibrage.TAILLE_MAIN)
		for a in range(main.size()):
			for b in range(a + 1, main.size()):
				assert(main[a].nom != main[b].nom, "Doublon dans la main : " + main[a].nom)
	print("piocherCartes : OK")


# creerCartesStore : des offres toutes différentes, du bon organisme et du bon côté
func testerBoutiques() -> void:
	for organisme in [StructureCarte.Organisme.CNC, StructureCarte.Organisme.SPONSORS]:
		for i in range(100):
			var offres: Array[StructureCarte] = generateur.creerCartesStore(organisme, Equilibrage.NB_OFFRES_STORE)
			assert(offres.size() == Equilibrage.NB_OFFRES_STORE)

			for a in range(offres.size()):
				for b in range(a + 1, offres.size()):
					assert(offres[a].nom != offres[b].nom, "Doublon dans les offres : " + offres[a].nom)

			for offre in offres:
				assert(offre.organisme == organisme)
				if organisme == StructureCarte.Organisme.CNC:
					assert(offre.orientation == -2 or offre.orientation == -1, "CNC doit être de gauche")
				else:
					assert(offre.orientation == 1 or offre.orientation == 2, "SPONSORS doit être de droite")
	print("creerCartesStore : OK")


# Chaque boutique de l'enum Organisme doit exister dans Stores.json, avec exactement le même nom
func testerEnumOrganisme() -> void:
	assert(StructureCarte.Organisme.find_key(StructureCarte.Organisme.CNC) == "CNC")
	assert(StructureCarte.Organisme.find_key(StructureCarte.Organisme.SPONSORS) == "SPONSORS")

	for nom in StructureCarte.Organisme.keys():
		if nom != "AUCUN":
			var cartes := generateur.creerCartesStore(StructureCarte.Organisme[nom], 1)
			assert(cartes.size() == 1, "Boutique vide ou absente du JSON : " + nom)
	print("Enum Organisme et JSON : OK")
