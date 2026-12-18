extends Control
class_name Jeu

const Controleur = preload("res://Controleur/Controleur.gd")

const TEXTURE_CONTOUR = preload("res://assets/ScalableBorder.png")
const TEXTURE_CONTOUR_OPACITE_BASSE = preload("res://assets/ScalableBorderLowerOpacity.png")
const THEME = preload("res://assets/new_theme.res")

const CHEMIN_CARTES_3D = "fenetreJeu/jeuPrincipal/cartesMargeBox/cartesBox/3DViewerCartes/fenetre3DCartes/Carte"
const CHEMIN_BOUTONS_CARTES = "fenetreJeu/jeuPrincipal/cartesMargeBox/cartesBox/3DViewerCartes/grpBtnsCartes/btnCarte"
const CHEMIN_CONTOUR_CACHE = "fenetreJeu/sideBarStatsBoutique/contourSideBar/fondSideBar/cacheCarteMargeBox/contourCacheCarte"

const TAILLE_CARTE = Vector2(310, 485)
const ECHELLE_CARTE_RESERVEE = Vector2(0.79, 0.79)
const POSITION_CARTE_RESERVEE = Vector2(80, 455)  # à remplacer par un calcul si le layout change
const DECALAGE_DEPART = Vector2(35, 20)
const DECALAGE_SELECTION_CACHE = Vector2(0, -50)  # de combien la carte du cache monte quand elle est sélectionnée
const DECALAGE_SLIDE_CACHE = Vector2(0, -400)  # position de départ du glissement, au-dessus du cache (carte entièrement hors du cache)

# Texture du corps de carte : ligne = rareté (commune -> légendaire), colonne = camp (gauche, neutre, droite)
const TEXTURES_CARTES = [
	[preload("res://assets/CartesVariantes/CommuneGauche.png"), preload("res://assets/CartesVariantes/CommuneNeutre.png"), preload("res://assets/CartesVariantes/CommuneDroite.png")],
	[preload("res://assets/CartesVariantes/PeuCommuneGauche.png"), preload("res://assets/CartesVariantes/PeuCommuneNeutre.png"), preload("res://assets/CartesVariantes/PeuCommuneDroite.png")],
	[preload("res://assets/CartesVariantes/RareGauche.png"), preload("res://assets/CartesVariantes/RareNeutre.png"), preload("res://assets/CartesVariantes/RareDroite.png")],
	[preload("res://assets/CartesVariantes/EpiqueGauche.png"), preload("res://assets/CartesVariantes/EpiqueNeutre.png"), preload("res://assets/CartesVariantes/EpiqueDroite.png")],
	[preload("res://assets/CartesVariantes/LegendaireGauche.png"), preload("res://assets/CartesVariantes/LegendaireNeutre.png"), preload("res://assets/CartesVariantes/LegendaireDroite.png")],
]

# Libellés des 5 orientations, dans l'ordre de -2 (extrême gauche) à +2 (extrême droite)
const NOMS_ORIENTATIONS = ["Extrême gauche", "Gauche", "Neutre", "Droite", "Extrême Droite"]

# Boutiques de la scène : organisme -> [dossier des offres dans fenetreBoutique, suffixe des noms de nœuds]
const BOUTIQUES = {
	StructureCarte.Organisme.CNC: ["contourBoutiqueCNC/grpTitreChoixCartesCNC/cartesBoutiqueCNC", "CNC", "fenetreBoutique/fondFenetreBoutique/contourBoutiqueCNC/boutiqueFerme"],
	StructureCarte.Organisme.SPONSORS: ["contourBoutiqueSponso/grpTitreChoixCartesSponso/cartesBoutiqueSponso", "Sponso", "fenetreBoutique/fondFenetreBoutique/contourBoutiqueSponso/boutiqueFerme"],
}

var numCarteReservee : int = -1 #-1 si pas de carte réservée, numéro de carte si carte réservée

# Le contrôleur (créé dans _ready) : la vue ne parle qu'à lui, jamais directement au modèle
static var controleur: ControleurPartie

# Carte du modèle (StructureCarte) qui est dans le cache : la main change à chaque tour, on la retient ici
var carteModeleReservee: StructureCarte = null

# Offres affichées dans la boutique ouverte (organisme -> Array[StructureCarte]), vidée à la fermeture
var offresBoutiques: Dictionary = {}

@onready var btn_valider = $fenetreJeu/jeuPrincipal/btnValiderReserverMargeBox/btnValiderJournee
@onready var contour_valider = $fenetreJeu/jeuPrincipal/btnValiderReserverMargeBox/btnValiderJournee/contourBoutonValiderJournee
@onready var btn_reserver = $fenetreJeu/jeuPrincipal/btnValiderReserverMargeBox/btnReserverCarte
@onready var contour_reserver = $fenetreJeu/jeuPrincipal/btnValiderReserverMargeBox/btnReserverCarte/contourBoutonReserverCarte

@onready var btn_store = $fenetreJeu/sideBarStatsBoutique/contourSideBar/fondSideBar/contourStore/btnStore
@onready var btn_cache_carte = $fenetreJeu/sideBarStatsBoutique/contourSideBar/fondSideBar/cacheCarteMargeBox/contourCacheCarte/btnCarteCache

@onready var lbl_followers = $fenetreJeu/sideBarStatsBoutique/contourSideBar/fondSideBar/contourStats/statsMargeBox/statistiquesBox/followersBox/nbFollowers
@onready var lbl_pourcentages = $fenetreJeu/sideBarStatsBoutique/contourSideBar/fondSideBar/contourStats/statsMargeBox/statistiquesBox/followersBox/pourcentageFollowers

@onready var box_jauge = $fenetreJeu/jeuPrincipal/jaugePolitiqueMargeBox/jaugePolitiqueBox
@onready var img_jauge = $fenetreJeu/jeuPrincipal/jaugePolitiqueMargeBox/jaugePolitiqueBox/imgJaugePolitique
@onready var img_curseur = $fenetreJeu/jeuPrincipal/jaugePolitiqueMargeBox/jaugePolitiqueBox/imgCurseurJauge

@onready var lbl_nb_tours = $fenetreJeu/jeuPrincipal/nbToursMargeBox/lblNbTours

@onready var popup_backlash = $popupBacklash
@onready var lbl_description_backlash = $popupBacklash/fondPopupBacklash/contourPopupBacklash/grpLblBacklash/lblDescriptionBacklash


var numCarte: String = ""
var carteSelectionnee: Node3D = null
var positionOriginale: Vector3 = Vector3.ZERO

var carteReservee: Node3D = null
var boutonCarte: Button = null
var newCardSprite: TextureRect = null

# true quand la carte du cache est "sélectionnée" (elle est montée, seul le bouton valider reste actif)
var carteCacheSelectionnee: bool = false

# true quand la carte du cache vient d'être jouée (elle sera remplacée dans reinitialiserCartes)
var carteCacheJouee: bool = false

var positionsCartes: PackedVector3Array = ([Vector3(-0.85, 0, 0), Vector3(-0.285, 0, 0), Vector3(0.285, 0, 0), Vector3(0.85, 0, 0)])

func _ready() -> void:
	# Le contrôleur crée la partie et tire la première main dès sa construction
	controleur = Controleur.new()

	# Le conteneur de la jauge recentre le curseur à chaque tri : on le décale juste après
	box_jauge.sort_children.connect(_placer_curseur)

	for i in range(1, 5):
		_afficher_carte(i)

	# Les boutons des offres n'ont pas de signal dans la scène : on les connecte ici
	for organisme in BOUTIQUES:
		for n in range(1, Equilibrage.NB_OFFRES_STORE + 1):
			var btn: TextureButton = get_node_or_null(_chemin_offre(organisme, n))
			if btn:
				btn.button_up.connect(_on_offre_boutique.bind(organisme, n - 1))

	_mettre_a_jour_stats()
	_mettre_a_jour_boutons()



func _mettre_a_jour_boutons() -> void:
	var est_selectionnee = (carteSelectionnee != null)
	var peut_reserver = est_selectionnee and carteReservee == null and !carteCacheSelectionnee

	# Valider reste actif si une carte de la main OU la carte du cache est sélectionnée
	var peut_valider = est_selectionnee or carteCacheSelectionnee
	btn_valider.disabled = !peut_valider
	contour_valider.texture = TEXTURE_CONTOUR if peut_valider else TEXTURE_CONTOUR_OPACITE_BASSE

	btn_reserver.disabled = !peut_reserver
	contour_reserver.texture = TEXTURE_CONTOUR if peut_reserver else TEXTURE_CONTOUR_OPACITE_BASSE

	# Pendant que la carte du cache est sélectionnée, on ne peut rien faire d'autre
	btn_store.disabled = carteCacheSelectionnee or not controleur.storesDebloques()
	for i in range(1, 5):
		var btn: Button = get_node_or_null(CHEMIN_BOUTONS_CARTES + str(i))
		if btn:
			btn.disabled = carteCacheSelectionnee or i == numCarteReservee


func _on_btn_carte_1_button_up() -> void:
	onSelectedCard("1")


func _on_btn_carte_2_button_up() -> void:
	onSelectedCard("2")


func _on_btn_carte_3_button_up() -> void:
	onSelectedCard("3")


func _on_btn_carte_4_button_up() -> void:
	onSelectedCard("4")


func onSelectedCard(numCarteIn: String) -> void:
	numCarte = numCarteIn
	var carte: Node3D = get_node_or_null(CHEMIN_CARTES_3D + numCarte)
	if not carte:
		return

	# Cas 1 : on désélectionne la carte actuelle (re-clic dessus ou changement de carte)
	if carteSelectionnee != null:
		_animer_carte(carteSelectionnee, Vector3.ONE, positionOriginale, 0.1)

		# Re-clic sur la même carte : on s'arrête là
		if carteSelectionnee == carte:
			carteSelectionnee = null
			_mettre_a_jour_boutons()
			return

	# Cas 2 : on sélectionne la nouvelle carte
	carteSelectionnee = carte
	positionOriginale = carte.position  # position exacte avant de la bouger
	var nouvelle_pos = Vector3(positionOriginale.x, positionOriginale.y - 0.005, positionOriginale.z)

	_animer_carte(carteSelectionnee, Vector3(1.05, 1.05, 1.05), nouvelle_pos, 0.1)
	_mettre_a_jour_boutons()


func _animer_carte(cible: Node, echelle, pos, dur: float) -> Tween:
	# Un tween local par appel évite qu'ils ne s'annulent entre eux
	var t = create_tween().set_parallel(true)
	t.tween_property(cible, "scale", echelle, dur)
	t.tween_property(cible, "position", pos, dur)
	return t


func _on_btn_menu_button_up() -> void:
	get_tree().change_scene_to_file("res://Vue/menu.scn")


func _on_btn_store_button_up() -> void:
	# estCache = true : la fenêtre est affichée, ce clic la ferme. Sinon elle va s'ouvrir.
	if not get_node("fenetreBoutique").estCache:
		_remplir_boutique()
	get_node("fenetreBoutique").slide()


func _texte_label3d(chemin: String) -> String:
	var n: Label3D = get_node_or_null(chemin)
	return n.text if n else ""


func _creer_label(texte: String, taille_police: int, autowrap: bool = true) -> Label:
	var label := Label.new()
	label.text = texte
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	
	if autowrap:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", taille_police)
	return label


func _on_btn_reserver_carte_button_up() -> void:
	# Garde : il faut une carte sélectionnée et aucune carte déjà réservée
	if carteSelectionnee == null or carteReservee != null:
		return

	var carte: Node3D = carteSelectionnee
	var corpsCarte := carte.get_child(0) as MeshInstance3D
	var contourCacheCarte = get_node_or_null(CHEMIN_CONTOUR_CACHE)
	boutonCarte = get_node_or_null(CHEMIN_BOUTONS_CARTES + numCarte)
	if corpsCarte == null or contourCacheCarte == null or boutonCarte == null:
		push_error("Réservation impossible : un des nœuds de la carte est introuvable.")
		return

	var materiau := corpsCarte.get_surface_override_material(0)
	if materiau == null:
		materiau = corpsCarte.get_active_material(0)
	var textureCarte: Texture2D = null
	if materiau is BaseMaterial3D:
		textureCarte = materiau.albedo_texture

	# Nouveau sprite à chaque réservation
	newCardSprite = TextureRect.new()
	newCardSprite.texture = textureCarte
	newCardSprite.size = TAILLE_CARTE
	#newCardSprite.patch_margin_right = 2
	#newCardSprite.patch_margin_bottom = 2
	newCardSprite.top_level = true

	var margesBox := MarginContainer.new()
	margesBox.theme = THEME
	margesBox.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	margesBox.add_theme_constant_override("margin_top", 45)
	margesBox.add_theme_constant_override("margin_bottom", 45)
	margesBox.add_theme_constant_override("margin_left", 20)
	margesBox.add_theme_constant_override("margin_right", 20)

	var boxLabels := VBoxContainer.new()
	boxLabels.add_theme_constant_override("separation", 10)

	var labelTitre := _creer_label(_texte_label3d(CHEMIN_CARTES_3D + numCarte + "/CorpsCarte/TitreCarte"), 38)
	var labelDescription := _creer_label(_texte_label3d(CHEMIN_CARTES_3D + numCarte + "/CorpsCarte/ArrierePlanDescription/DescriptionCarte"), 26)
	var labelBacklash := _creer_label(_texte_label3d(CHEMIN_CARTES_3D + numCarte + "/CorpsCarte/BacklashCarte"), 28)

	var arrierePlanDescription: TextureRect = TextureRect.new()
	
	arrierePlanDescription.custom_minimum_size = Vector2(TAILLE_CARTE.x - 60, 250)
	arrierePlanDescription.custom_maximum_size = Vector2(TAILLE_CARTE.x - 60, 250)
	arrierePlanDescription.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	
	arrierePlanDescription.texture = make_transparent_white_texture()

	arrierePlanDescription.add_child(labelDescription)
	labelDescription.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 10) 

	newCardSprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margesBox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boxLabels.mouse_filter = Control.MOUSE_FILTER_IGNORE

	boxLabels.add_child(labelTitre)
	boxLabels.add_child(arrierePlanDescription)
	boxLabels.add_child(labelBacklash)
	margesBox.add_child(boxLabels)
	newCardSprite.add_child(margesBox)

	# Les ancres ne se calculent qu'une fois dans l'arbre, et avec la taille du parent
	contourCacheCarte.add_child(newCardSprite)
	contourCacheCarte.move_child(contourCacheCarte.get_node("btnCarteCache"), -1)
	margesBox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	newCardSprite.position = boutonCarte.get_screen_position() + DECALAGE_DEPART

	# 1) la carte vole jusqu'au-dessus du cache, 2) elle glisse vers le bas dans la pochette
	var t := create_tween()
	t.tween_property(newCardSprite, "position", POSITION_CARTE_RESERVEE + DECALAGE_SLIDE_CACHE, 0.5)
	t.parallel().tween_property(newCardSprite, "scale", ECHELLE_CARTE_RESERVEE, 0.5)
	t.tween_property(newCardSprite, "position", POSITION_CARTE_RESERVEE, 0.5)

	# Le bouton du cache reste bloqué le temps de l'animation (évite des tweens qui se battent)
	btn_cache_carte.disabled = true
	t.finished.connect(func(): btn_cache_carte.disabled = false)

	numCarteReservee = int(numCarte)
	carteModeleReservee = controleur.obtenirMain()[numCarteReservee - 1]

	# On remet la carte 3D dans son état d'origine avant de la cacher
	carteReservee = carte
	carte.scale = Vector3.ONE
	carte.position = positionOriginale
	carte.visible = false
	boutonCarte.disabled = true
	carteSelectionnee = null
	_mettre_a_jour_boutons()


func _on_btn_carte_cache_button_up() -> void:
	# Garde : rien dans le cache
	if carteReservee == null or newCardSprite == null:
		return

	if carteCacheSelectionnee:
		# Re-clic : la carte redescend et on peut refaire autre chose
		carteCacheSelectionnee = false
		_animer_carte(newCardSprite, ECHELLE_CARTE_RESERVEE, POSITION_CARTE_RESERVEE, 0.1)
	else:
		# Si une carte de la main est sélectionnée, on la désélectionne d'abord
		if carteSelectionnee != null:
			_animer_carte(carteSelectionnee, Vector3.ONE, positionOriginale, 0.1)
			carteSelectionnee = null

		# La carte du cache est sélectionnée : elle monte un peu
		carteCacheSelectionnee = true
		_animer_carte(newCardSprite, ECHELLE_CARTE_RESERVEE, POSITION_CARTE_RESERVEE + DECALAGE_SELECTION_CACHE, 0.1)

	_mettre_a_jour_boutons()


func _on_btn_valider_journee_button_up() -> void:
	_fermer_boutique()

	# Le contrôleur joue la carte (cache ou main), termine le tour et tire la nouvelle main
	if carteCacheSelectionnee:

		_jouer_et_alerter(carteModeleReservee)

	else:

		_jouer_et_alerter(controleur.obtenirMain()[int(numCarte) - 1])
	
		
	carteSelectionnee = null  # sinon la carte jouée resterait "sélectionnée" pour le tour suivant
	_mettre_a_jour_stats()

	# Si la carte du cache est sélectionnée, c'est elle qu'on joue : elle sort du cache
	if carteCacheSelectionnee:
		carteCacheSelectionnee = false
		carteCacheJouee = true
		_jouer_carte_cache()

	reinitialiserCartes()
	
	lbl_nb_tours.text = "Nombre de tours restants avant la présidentielle : %d" % (11 - controleur.obtenirNumeroTour())


func _jouer_carte_cache() -> void:
	if newCardSprite == null:
		return

	var sprite := newCardSprite
	newCardSprite = null

	# 1) la carte monte, 2) elle glisse vers la gauche en grossissant un peu
	var haut := POSITION_CARTE_RESERVEE + DECALAGE_SELECTION_CACHE + Vector2(0, -350)
	var t := create_tween()
	t.tween_property(sprite, "position", haut, 0.25)
	t.tween_property(sprite, "position:x", -400.0, 0.4)
	await t.finished
	sprite.queue_free()

func initialiserCartes() -> void:
	pass

func reinitialiserCartes() -> void:
	
	btn_valider.disabled = true
	contour_valider.texture = TEXTURE_CONTOUR_OPACITE_BASSE
	
	btn_reserver.disabled = true
	contour_reserver.texture = TEXTURE_CONTOUR_OPACITE_BASSE
	
	btn_cache_carte.disabled = true
	btn_store.disabled = true
	
	# Pas de clic sur une carte pendant les animations (_mettre_a_jour_boutons les réactive à la fin)
	for i in range(1, 5):
		var btn: Button = get_node_or_null(CHEMIN_BOUTONS_CARTES + str(i))
		if btn:
			btn.disabled = true
	
	for i in range(1, 5):
		var chemin = CHEMIN_CARTES_3D + str(i)
		var carte: Node3D = get_node_or_null(chemin)
		if carte == null:
			continue

		# La carte sort de l'écran, et on attend vraiment la fin de l'animation
		var t = _animer_carte(carte, Vector3.ONE, Vector3(2, 0, 0), 0.3)
		await t.finished

		# Ensuite seulement, on vide la carte
		var lblTitre: Label3D = get_node_or_null(chemin + "/CorpsCarte/TitreCarte")
		var lblDescription: Label3D = get_node_or_null(chemin + "/CorpsCarte/ArrierePlanDescription/DescriptionCarte")
		var lblBacklash: Label3D = get_node_or_null(chemin + "/CorpsCarte/BacklashCarte")
		var corpsCarte: MeshInstance3D = get_node_or_null(chemin + "/CorpsCarte")

		if lblTitre: lblTitre.text = ""
		if lblDescription: lblDescription.text = ""
		if lblBacklash: lblBacklash.text = ""
		if corpsCarte:
			var materiau := corpsCarte.get_surface_override_material(0)
			if materiau is BaseMaterial3D:
				materiau.albedo_texture = null
	
	# Dernier tour joué : le contrôleur n'a plus de main à donner
	if controleur.partieEstTerminee():
		# Si une alerte de backlash est ouverte, on attend que le joueur la ferme
		while popup_backlash.visible:
			await popup_backlash.visibility_changed
		_on_partie_terminee()
		return
	
	#piocher nouvelles cartes
	
	for i in range(1, 5):
		var chemin = CHEMIN_CARTES_3D + str(i)
		var carte: Node3D = get_node_or_null(chemin)
		if carte == null:
			continue

		if(i == numCarteReservee and carteCacheJouee):
			var carteARepiocher: Node3D = get_node_or_null(CHEMIN_CARTES_3D + str(i))
			carteARepiocher.visible = true

		# On reremplit la carte avec la nouvelle main du contrôleur
		_afficher_carte(i)
		
		# Ensuite la carte revient dans l'écran, et on attend vraiment la fin de l'animation
		
		var t = _animer_carte(carte, Vector3.ONE, positionsCartes[i - 1], 0.3)
		await t.finished
				
	# La carte du cache a été jouée : le cache est vide et son emplacement dans la main est repioché
	if carteCacheJouee:
		carteCacheJouee = false
		numCarteReservee = -1
		carteReservee = null
				
	_mettre_a_jour_boutons()
	
	btn_cache_carte.disabled = false
	btn_store.disabled = not controleur.storesDebloques()


# =====================
# Liaison avec le Contrôleur
# =====================

# Affiche dans la carte 3D n° i (1 à 4) la carte de la main du contrôleur (vide s'il n'y en a pas)
func _afficher_carte(i: int) -> void:
	var chemin = CHEMIN_CARTES_3D + str(i)
	var main := controleur.obtenirMain()
	var carteModele: StructureCarte = main[i - 1] if i - 1 < main.size() else null

	var lblTitre: Label3D = get_node_or_null(chemin + "/CorpsCarte/TitreCarte")
	var lblDescription: Label3D = get_node_or_null(chemin + "/CorpsCarte/ArrierePlanDescription/DescriptionCarte")
	var lblBacklash: Label3D = get_node_or_null(chemin + "/CorpsCarte/BacklashCarte")
	var corpsCarte: MeshInstance3D = get_node_or_null(chemin + "/CorpsCarte")

	if lblTitre: lblTitre.text = carteModele.nom if carteModele else ""
	var descriptionBacklashCarte = carteModele.description.split(";")
	if lblDescription: lblDescription.text = descriptionBacklashCarte.get(0) if carteModele else ""
	if(descriptionBacklashCarte.size() == 2):
		if lblBacklash: lblBacklash.text = descriptionBacklashCarte.get(1) if carteModele else ""
	if corpsCarte:
		var materiau := corpsCarte.get_surface_override_material(0)
		if materiau is BaseMaterial3D:
			materiau.albedo_texture = _texture_carte(carteModele) if carteModele else null

func _texture_carte(carte: StructureCarte) -> Texture2D:
	# signi(orientation) + 1 : -2 et -1 -> 0 (gauche), 0 -> 1 (neutre), 1 et 2 -> 2 (droite)
	return TEXTURES_CARTES[carte.rarete][signi(carte.orientation) + 1]


# Followers (total et répartition en %) et curseur de la jauge politique
func _mettre_a_jour_stats() -> void:
	var total := controleur.obtenirTotalFollowers()
	lbl_followers.text = "Followers : %d" % total

	var lignes: Array[String] = []
	for orientation in range(StructureCarte.Orientation.EXTREME_GAUCHE, StructureCarte.Orientation.EXTREME_DROITE + 1):
		var pourcentage := 0.0 if total == 0 else 100.0 * controleur.obtenirFollowersDe(orientation) / total
		lignes.append("\t- %s : %d%%" % [NOMS_ORIENTATIONS[orientation + 2], roundi(pourcentage)])
	lbl_pourcentages.text = "\n".join(lignes)

	_placer_curseur()


# Place le curseur sur la jauge : 0 = tout à gauche, 50 = neutre, 100 = tout à droite
func _placer_curseur() -> void:
	var ratio := controleur.obtenirOrientationMoyenne() / 100.0
	img_curseur.position.x = img_jauge.position.x + lerpf(0.0, img_jauge.size.x - img_curseur.size.x, ratio)


func _on_partie_terminee() -> void:
	# TODO : écran de fin (il n'existe pas encore dans le projet). Pour l'instant la partie est simplement bloquée.
	# print("Partie terminée : %d followers" % controleur.obtenirTotalFollowers())
	get_tree().change_scene_to_file("res://Vue/ecranBilan.tscn")

# Chemin du bouton de l'offre n (1 à 3) d'une boutique
func _chemin_offre(organisme: int, n: int) -> String:
	var infos: Array = BOUTIQUES[organisme]
	return "fenetreBoutique/fondFenetreBoutique/%s/choixCarte%s%d" % [infos[0], infos[1], n]


# Demande les offres au contrôleur (les mêmes si on rouvre la boutique dans le tour) et les affiche
func _remplir_boutique() -> void:
	for organisme in BOUTIQUES:
		# Les offres restent visibles même si cette boutique a été fermée.
		var offres: Array[StructureCarte] = controleur.ouvrirBoutique(organisme)
		offresBoutiques[organisme] = offres

		# Le panneau boutiqueFerme se superpose aux offres de l'organisation concernée.
		var panelFerme: Control = get_node_or_null(BOUTIQUES[organisme][2])
		if panelFerme:
			panelFerme.visible = not controleur.storeDisponible(organisme)

		for n in range(1, Equilibrage.NB_OFFRES_STORE + 1):
			_afficher_offre(organisme, n, offres[n - 1] if n - 1 < offres.size() else null)


func _afficher_offre(organisme: int, n: int, offre: StructureCarte) -> void:
	var chemin := _chemin_offre(organisme, n)
	var chemin_labels := chemin + "/grpChoixCarte%s%d/" % [BOUTIQUES[organisme][1], n]
	var chemin_lbl_description := chemin  + "/grpChoixCarte%s%d/" % [BOUTIQUES[organisme][1], n] + "arrierePlanDescription/"
	var btn: TextureButton = get_node_or_null(chemin)
	var lblTitre: Label = get_node_or_null(chemin_labels + "lblTitre")
	var lblDescription: Label = get_node_or_null(chemin_lbl_description + "lblDescription")
	var lblBacklash: Label = get_node_or_null(chemin_labels + "lblBacklash")

	if btn:
		# Les cartes restent affichées, mais une boutique fermée ne permet plus d'achat.
		btn.disabled = offre == null or not controleur.storeDisponible(organisme)
		btn.texture_normal = _texture_carte(offre) if offre else null
	if lblTitre: lblTitre.text = offre.nom if offre else ""
	var descriptionBacklashCarte = offre.description.split(";")
	if lblDescription: lblDescription.text = descriptionBacklashCarte.get(0) if offre else ""
	if(descriptionBacklashCarte.size() == 2):
		if lblBacklash: lblBacklash.text = descriptionBacklashCarte.get(1) if offre else ""


# Le joueur choisit une offre : le contrôleur la joue et termine le tour, comme pour une carte de la main
func _on_offre_boutique(organisme: int, indice: int) -> void:
	# Sécurité supplémentaire : impossible d'acheter dans une boutique fermée.
	if not controleur.storeDisponible(organisme):
		return

	var offres: Array = offresBoutiques.get(organisme, [])
	if indice >= offres.size():
		return
	var offre: StructureCarte = offres[indice]

	_fermer_boutique()  # vide aussi offresBoutiques : un 2e clic pendant la fermeture ne fait rien
	
	_jouer_et_alerter(offre)
	
	carteSelectionnee = null
	_mettre_a_jour_stats()
	reinitialiserCartes()
	
	lbl_nb_tours.text = "Nombre de tours restants avant la présidentielle : %d" % (11 - controleur.obtenirNumeroTour())


# Ferme la fenêtre si elle est ouverte et oublie les offres affichées
func _fermer_boutique() -> void:
	offresBoutiques.clear()
	if get_node("fenetreBoutique").estCache:
		get_node("fenetreBoutique").slide()
		
		
		
func make_transparent_white_texture(alpha: float = 0.25) -> ImageTexture:
	var img := Image.create(1, 1, false, Image.FORMAT_RGBA8)
	img.set_pixel(0, 0, Color(1.0, 1.0, 1.0, alpha))
	return ImageTexture.create_from_image(img)


func _on_btn_fermer_popup_backlash_button_up() -> void:
	popup_backlash.visible = false
	
	
func _jouer_et_alerter(carte: StructureCarte) -> void:
	var backlashsAvant := controleur.obtenirNbBacklashs()
	var perdusAvant := controleur.obtenirFollowersPerdus()
	controleur.jouerCarte(carte)
	if controleur.obtenirNbBacklashs() > backlashsAvant:
		var perdus := controleur.obtenirFollowersPerdus() - perdusAvant
		var texte := "La carte que tu viens de jouer a causé un sérieux backlash..."
		if perdus > 0:
			texte += "\nTu perds %d followers." % perdus
		else:
			texte += "\nTu n'as perdu aucun follower, mais ce backlash compte quand même..."
		lbl_description_backlash.text = texte
		popup_backlash.visible = true
