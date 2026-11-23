class_name ControleurPartie
extends RefCounted

# Contrôleur gérant le cycle de jeu et orchestrant le modèle et le générateur de cartes.

# Instances uniques du modèle et du générateur
var partie: Partie
var generateur: GenerateurCartes

# Main de cartes actuelle du joueur pour le tour en cours
var mainCartes: Array[StructureCarte] = []

# Événements / Signaux pour notifier les changements vers la vue
signal mainChangee(nouvelleMain: Array[StructureCarte])
signal tourTermine()
signal partieTerminee()


func _init() -> void:
	# Initialisation unique du modèle et du générateur au démarrage
	generateur = GenerateurCartes.new()
	partie = Partie.new()
	commencerNouveauTour()


# Débute un nouveau tour en tirant une nouvelle main de cartes
func commencerNouveauTour() -> void:
	if partie.estTerminee():
		return
	mainCartes = generateur.piocherCartes(Equilibrage.TAILLE_MAIN)
	mainChangee.emit(mainCartes)


# Joue une carte choisie par le joueur, puis termine le tour
func jouerCarte(uneCarte: StructureCarte) -> void:
	if partie.estTerminee():
		return
	partie.jouerCarte(uneCarte)
	finirTour()


# Le joueur choisit de passer son tour sans jouer de carte
func passerTour() -> void:
	if partie.estTerminee():
		return
	finirTour()


# Clôture le tour actuel et prépare le suivant ou termine la partie
func finirTour() -> void:
	if partie.estTerminee():
		return

	partie.finirTour()
	tourTermine.emit()

	if partie.estTerminee():
		mainCartes.clear()
		partieTerminee.emit()
	else:
		commencerNouveauTour()
