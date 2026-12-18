extends Node
# Simulation de beaucoup de parties avec des joueurs automatiques, pour juger l'équilibrage.
#
# Ici aucun assert : on ne vérifie rien, on lit les chiffres affichés et on décide si le jeu est
# bien réglé (constantes de la classe Equilibrage). Chaque stratégie joue NB_PARTIES parties
# complètes avec les vraies classes du jeu (Partie, GenerateurCartes).
#
# Ce que chaque ligne affichée veut dire :
#   followers            : le total de followers à la fin de la partie (médiane, moyenne,
#                          valeur sous laquelle sont 90 % des parties, maximum)
#   backlashs par partie : nombre moyen de backlashs, et part des parties sans aucun backlash
#   followers perdus     : followers perdus à cause des backlashs, par partie en moyenne
#   boutiques ouvertes   : tour moyen d'ouverture, et part des parties où elles ne s'ouvrent jamais
#   après ouverture      : part des cartes jouées qui viennent du deck (et pas des boutiques)
#   boutique fermée      : part des parties où un backlash a fermé une boutique
#
# Lancement : voir Tests/README.md

const NB_PARTIES := 2000

# Les stratégies des joueurs automatiques (l'ordre doit être le même que dans NOMS)
enum Strategie {
	HASARD,
	RENTABLE_DECK,
	NEUTRE,
	EXTREME_GAUCHE,
	RENTABLE_BOUTIQUES,
	COHERENT_GAUCHE,
	ZIGZAG,
}

const NOMS := [
	"Au hasard",
	"Le plus rentable (cartes du deck seules)",
	"Que du neutre",
	"Ligne extrême gauche",
	"Le plus rentable (avec boutiques)",
	"Cohérent : meilleure carte de gauche ou neutre",
	"Zigzag : un tour à gauche, un tour à droite",
]

var generateur := GenerateurCartes.new()

# Statistiques d'une stratégie, remplies pendant ses NB_PARTIES parties
var totaux: Array[int] = []              # followers à la fin de chaque partie
var nbBacklashs := 0
var totalPerdu := 0
var partiesSansBacklash := 0
var sommeTourOuverture := 0
var nbOuvertures := 0
var cartesApresOuverture := 0
var cartesDuDeckApresOuverture := 0
var partiesAvecBoutiqueFermee := 0


func _ready() -> void:
	for strategie in Strategie.values():
		simuler(strategie)
	print("=== Simulation terminée ===")


# Joue NB_PARTIES parties avec une stratégie, puis affiche les statistiques
func simuler(strategie: int) -> void:
	generateur = GenerateurCartes.new()
	reinitialiserStatistiques()
	for i in range(NB_PARTIES):
		jouerUnePartie(strategie)
	afficherStatistiques(strategie)


func reinitialiserStatistiques() -> void:
	totaux = []
	nbBacklashs = 0
	totalPerdu = 0
	partiesSansBacklash = 0
	sommeTourOuverture = 0
	nbOuvertures = 0
	cartesApresOuverture = 0
	cartesDuDeckApresOuverture = 0
	partiesAvecBoutiqueFermee = 0


# Les deux stratégies "cartes du deck seules" et "que du neutre" n'utilisent jamais les boutiques
func utiliseLesBoutiques(strategie: int) -> bool:
	return strategie != Strategie.RENTABLE_DECK and strategie != Strategie.NEUTRE


# Joue une partie entière (un tour = une carte jouée, ou le tour passé) et met à jour les statistiques
func jouerUnePartie(strategie: int) -> void:
	var partie := Partie.new()
	var backlashsDeLaPartie := 0
	var ouvertureNotee := false

	while not partie.estTerminee():
		var tour := partie.numeroTour()

		# Les cartes parmi lesquelles le joueur choisit : la main du deck...
		var candidats: Array = generateur.piocherCartes(Equilibrage.TAILLE_MAIN)
		var duDeck: Array[bool] = []   # pour chaque candidate : vient-elle du deck ?
		for i in range(candidats.size()):
			duDeck.append(true)

		var ouvert := partie.storesDebloques()
		if ouvert and not ouvertureNotee:
			sommeTourOuverture += tour
			nbOuvertures += 1
			ouvertureNotee = true

		# ... plus les offres de chaque boutique ouverte, si la stratégie les utilise
		if ouvert and utiliseLesBoutiques(strategie):
			for organisme in [StructureCarte.Organisme.CNC, StructureCarte.Organisme.SPONSORS]:
				if partie.storeDisponible(organisme):
					for carteStore in generateur.creerCartesStore(organisme, Equilibrage.NB_OFFRES_STORE):
						candidats.append(carteStore)
						duDeck.append(false)

		var choix := choisirCarte(strategie, candidats, tour)
		if choix >= 0:
			var carteChoisie: StructureCarte = candidats[choix]
			var tirage := randf()
			if tirage < partie.risqueBacklash(carteChoisie):
				backlashsDeLaPartie += 1
			totalPerdu += partie.jouerCarte(carteChoisie, tirage)
			if ouvert and utiliseLesBoutiques(strategie):
				cartesApresOuverture += 1
				if duDeck[choix]:
					cartesDuDeckApresOuverture += 1
		partie.finirTour()

	totaux.append(partie.totalFollowers())
	nbBacklashs += backlashsDeLaPartie
	if backlashsDeLaPartie == 0:
		partiesSansBacklash += 1
	if partie.storesFermes[StructureCarte.Organisme.CNC] or partie.storesFermes[StructureCarte.Organisme.SPONSORS]:
		partiesAvecBoutiqueFermee += 1


# Choisit une carte parmi les candidates. Renvoie son indice, ou -1 pour passer le tour.
func choisirCarte(strategie: int, candidats: Array, tour: int) -> int:
	if candidats.is_empty():
		return -1
	match strategie:
		Strategie.HASARD:
			return randi() % candidats.size()
		Strategie.RENTABLE_DECK, Strategie.RENTABLE_BOUTIQUES:
			# la carte qui rapporte le plus
			return meilleurAvecOrientation(candidats, -2, 2)
		Strategie.NEUTRE:
			# uniquement des cartes neutres (on passe le tour s'il n'y en a pas)
			return meilleurAvecOrientation(candidats, 0, 0)
		Strategie.EXTREME_GAUCHE:
			# la carte la plus à gauche, puis la plus rare
			return carteLaPlusAGauche(candidats)
		Strategie.COHERENT_GAUCHE:
			# la plus rentable parmi les cartes de gauche ou neutres
			return meilleurAvecOrientation(candidats, -2, 0)
		Strategie.ZIGZAG:
			# tours impairs à gauche, tours pairs à droite
			var choix := -1
			if tour % 2 == 1:
				choix = meilleurAvecOrientation(candidats, -2, -1)
			else:
				choix = meilleurAvecOrientation(candidats, 1, 2)
			# s'il n'y a rien de ce côté-là, on prend la plus rentable
			if choix == -1:
				choix = meilleurAvecOrientation(candidats, -2, 2)
			return choix
	return -1


# Followers que rapporte une carte (sans backlash)
func gainDe(uneCarte: StructureCarte) -> int:
	return Equilibrage.calculerFollowers(uneCarte.orientation, uneCarte.rarete)


# Indice de la carte la plus rentable dont l'orientation est entre min et max, ou -1 s'il n'y en a pas
func meilleurAvecOrientation(candidats: Array, orientationMin: int, orientationMax: int) -> int:
	var meilleur := -1
	for i in range(candidats.size()):
		var uneCarte: StructureCarte = candidats[i]
		if uneCarte.orientation >= orientationMin and uneCarte.orientation <= orientationMax:
			if meilleur == -1 or gainDe(uneCarte) > gainDe(candidats[meilleur]):
				meilleur = i
	return meilleur


# Indice de la carte la plus à gauche, puis la plus rare
func carteLaPlusAGauche(candidats: Array) -> int:
	var meilleur := -1
	for i in range(candidats.size()):
		var uneCarte: StructureCarte = candidats[i]
		if meilleur == -1 or uneCarte.orientation < candidats[meilleur].orientation \
				or (uneCarte.orientation == candidats[meilleur].orientation and uneCarte.rarete > candidats[meilleur].rarete):
			meilleur = i
	return meilleur


# Les divisions entières sont voulues ici : on affiche des nombres arrondis vers le bas
@warning_ignore("integer_division")
func afficherStatistiques(strategie: int) -> void:
	totaux.sort()
	var n := totaux.size()
	var somme := 0
	for total in totaux:
		somme += total

	print("--- ", NOMS[strategie], " (", n, " parties) ---")
	print("  followers : médiane %d, moyenne %d, 90 %% sous %d, maximum %d" % [totaux[int(n * 0.5)], somme / n, totaux[int(n * 0.9)], totaux[n - 1]])
	print("  backlashs par partie : %.2f, parties sans aucun backlash : %d %%" % [float(nbBacklashs) / n, 100 * partiesSansBacklash / n])
	print("  followers perdus par backlash : %d par partie en moyenne" % (totalPerdu / n))
	if nbOuvertures > 0:
		print("  boutiques ouvertes au tour %.1f en moyenne, jamais ouvertes dans %d %% des parties" % [float(sommeTourOuverture) / nbOuvertures, 100 * (n - nbOuvertures) / n])
	else:
		print("  boutiques : jamais ouvertes")
	if cartesApresOuverture > 0:
		print("  après ouverture : %d %% des cartes jouées viennent du deck" % (100 * cartesDuDeckApresOuverture / cartesApresOuverture))
	print("  parties avec une boutique fermée par backlash : %d %%" % (100 * partiesAvecBoutiqueFermee / n))
