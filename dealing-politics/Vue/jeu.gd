extends Control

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

var numCarteReservee : int = -1 #-1 si pas de carte réservée, numéro de carte si carte réservée

@onready var btn_valider = $fenetreJeu/jeuPrincipal/btnValiderReserverMargeBox/btnValiderJournee
@onready var contour_valider = $fenetreJeu/jeuPrincipal/btnValiderReserverMargeBox/btnValiderJournee/contourBoutonValiderJournee
@onready var btn_reserver = $fenetreJeu/jeuPrincipal/btnValiderReserverMargeBox/btnReserverCarte
@onready var contour_reserver = $fenetreJeu/jeuPrincipal/btnValiderReserverMargeBox/btnReserverCarte/contourBoutonReserverCarte

@onready var btn_store = $fenetreJeu/sideBarStatsBoutique/contourSideBar/fondSideBar/contourStore/btnStore
@onready var btn_cache_carte = $fenetreJeu/sideBarStatsBoutique/contourSideBar/fondSideBar/cacheCarteMargeBox/contourCacheCarte/btnCarteCache

var numCarte: String = ""
var carteSelectionnee: Node3D = null
var positionOriginale: Vector3 = Vector3.ZERO

var carteReservee: Node3D = null
var boutonCarte: Button = null
var newCardSprite: NinePatchRect = null

# true quand la carte du cache est "sélectionnée" (elle est montée, seul le bouton valider reste actif)
var carteCacheSelectionnee: bool = false

# true quand la carte du cache vient d'être jouée (elle sera remplacée dans reinitialiserCartes)
var carteCacheJouee: bool = false

var positionsCartes: PackedVector3Array = ([Vector3(-0.85, 0, 0), Vector3(-0.285, 0, 0), Vector3(0.285, 0, 0), Vector3(0.85, 0, 0)])

func _ready() -> void:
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
	btn_store.disabled = carteCacheSelectionnee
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
	newCardSprite = NinePatchRect.new()
	newCardSprite.texture = textureCarte
	newCardSprite.size = TAILLE_CARTE
	newCardSprite.patch_margin_right = 2
	newCardSprite.patch_margin_bottom = 2
	newCardSprite.top_level = true

	var margesBox := MarginContainer.new()
	margesBox.theme = THEME
	margesBox.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	margesBox.add_theme_constant_override("margin_top", 65)
	margesBox.add_theme_constant_override("margin_bottom", 65)
	margesBox.add_theme_constant_override("margin_left", 20)
	margesBox.add_theme_constant_override("margin_right", 20)

	var boxLabels := VBoxContainer.new()
	boxLabels.add_theme_constant_override("separation", 55)

	var labelTitre := _creer_label(_texte_label3d(CHEMIN_CARTES_3D + numCarte + "/CorpsCarte/TitreCarte"), 48)
	var labelDescription := _creer_label(_texte_label3d(CHEMIN_CARTES_3D + numCarte + "/CorpsCarte/ArrierePlanDescription/DescriptionCarte"), 28)
	labelDescription.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var labelBonus := _creer_label(_texte_label3d(CHEMIN_CARTES_3D + numCarte + "/CorpsCarte/BonusCarte"), 34)

	newCardSprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margesBox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boxLabels.mouse_filter = Control.MOUSE_FILTER_IGNORE

	boxLabels.add_child(labelTitre)
	boxLabels.add_child(labelDescription)
	boxLabels.add_child(labelBonus)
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
	#augmenter stats

	# Si la carte du cache est sélectionnée, c'est elle qu'on joue : elle sort du cache
	if carteCacheSelectionnee:
		carteCacheSelectionnee = false
		carteCacheJouee = true
		_jouer_carte_cache()

	reinitialiserCartes()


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


func reinitialiserCartes() -> void:
	
	btn_valider.disabled = true
	contour_valider.texture = TEXTURE_CONTOUR_OPACITE_BASSE
	
	btn_reserver.disabled = true
	contour_reserver.texture = TEXTURE_CONTOUR_OPACITE_BASSE
	
	btn_cache_carte.disabled = true
	btn_store.disabled = true
	
	for i in range(1, 5):
		var chemin = CHEMIN_CARTES_3D + str(i)
		var carte: Node3D = get_node_or_null(chemin)
		if carte == null:
			continue

		# La carte sort de l'écran, et on attend vraiment la fin de l'animation
		var t = _animer_carte(carte, Vector3.ONE, Vector3(2, 0, 0), 1)
		await t.finished

		# Ensuite seulement, on vide la carte
		var lblTitre: Label3D = get_node_or_null(chemin + "/CorpsCarte/TitreCarte")
		var lblDescription: Label3D = get_node_or_null(chemin + "/CorpsCarte/ArrierePlanDescription/DescriptionCarte")
		var lblBonus: Label3D = get_node_or_null(chemin + "/CorpsCarte/BonusCarte")
		var corpsCarte: MeshInstance3D = get_node_or_null(chemin + "/CorpsCarte")

		if lblTitre: lblTitre.text = ""
		if lblDescription: lblDescription.text = ""
		if lblBonus: lblBonus.text = ""
		if corpsCarte:
			var materiau := corpsCarte.get_surface_override_material(0)
			if materiau is BaseMaterial3D:
				materiau.albedo_texture = null
	
	#piocher nouvelles cartes
	
	for i in range(1, 5):
		var chemin = CHEMIN_CARTES_3D + str(i)
		var carte: Node3D = get_node_or_null(chemin)
		if carte == null:
			continue

		if(i == numCarteReservee):
			var carteARepiocher: Node3D = get_node_or_null(CHEMIN_CARTES_3D + str(i))
			carteARepiocher.visible = true

		# La carte sort de l'écran, et on attend vraiment la fin de l'animation
		
		var t = _animer_carte(carte, Vector3.ONE, positionsCartes[i - 1], 1)
		await t.finished

		# Ensuite seulement, on vide la carte
		var lblTitre: Label3D = get_node_or_null(chemin + "/CorpsCarte/TitreCarte")
		var lblDescription: Label3D = get_node_or_null(chemin + "/CorpsCarte/ArrierePlanDescription/DescriptionCarte")
		var lblBonus: Label3D = get_node_or_null(chemin + "/CorpsCarte/BonusCarte")
		var corpsCarte: MeshInstance3D = get_node_or_null(chemin + "/CorpsCarte")

		if lblTitre: lblTitre.text = "" #inserer nouveau titre
		if lblDescription: lblDescription.text = "" #inserer nouvelle description
		if lblBonus: lblBonus.text = "" #inserer nouveau bonus
		if corpsCarte:
			var materiau := corpsCarte.get_surface_override_material(0)
			if materiau is BaseMaterial3D:
				materiau.albedo_texture = null #inserer nouvelle texture
				
	# La carte du cache a été jouée : le cache est vide et son emplacement dans la main est repioché
	if carteCacheJouee:
		carteCacheJouee = false
		numCarteReservee = -1
		carteReservee = null
				
	_mettre_a_jour_boutons()
	
	btn_cache_carte.disabled = false
	btn_store.disabled = false
