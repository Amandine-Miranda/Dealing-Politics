extends Control

const TEXTURES_CARTES = [
	[preload("res://assets/CartesVariantes/CommuneGauche.png"), preload("res://assets/CartesVariantes/CommuneNeutre.png"), preload("res://assets/CartesVariantes/CommuneDroite.png")],
	[preload("res://assets/CartesVariantes/PeuCommuneGauche.png"), preload("res://assets/CartesVariantes/PeuCommuneNeutre.png"), preload("res://assets/CartesVariantes/PeuCommuneDroite.png")],
	[preload("res://assets/CartesVariantes/RareGauche.png"), preload("res://assets/CartesVariantes/RareNeutre.png"), preload("res://assets/CartesVariantes/RareDroite.png")],
	[preload("res://assets/CartesVariantes/EpiqueGauche.png"), preload("res://assets/CartesVariantes/EpiqueNeutre.png"), preload("res://assets/CartesVariantes/EpiqueDroite.png")],
	[preload("res://assets/CartesVariantes/LegendaireGauche.png"), preload("res://assets/CartesVariantes/LegendaireNeutre.png"), preload("res://assets/CartesVariantes/LegendaireDroite.png")],
]

func _ready() -> void:
	var generateur = GenerateurCartes.new()
	var carte = generateur.piocherCarteLegendaireMenu()

	if carte != null:
		var lblTitre: Label3D = get_node_or_null("SubViewportContainer/fenetre3DCartes/Carte1/CorpsCarte/TitreCarte")
		var lblDescription: Label3D = get_node_or_null("SubViewportContainer/fenetre3DCartes/Carte1/CorpsCarte/ArrierePlanDescription/DescriptionCarte")
		var lblBacklash: Label3D = get_node_or_null("SubViewportContainer/fenetre3DCartes/Carte1/CorpsCarte/BacklashCarte")
		var corpsCarte: MeshInstance3D = get_node_or_null("SubViewportContainer/fenetre3DCartes/Carte1/CorpsCarte")

		if lblTitre: lblTitre.text = carte.nom if carte else ""
		if lblDescription: lblDescription.text = carte.description if carte else ""
		if lblBacklash: lblBacklash.text = ""
		if corpsCarte:
			var materiau := corpsCarte.get_surface_override_material(0)
			if materiau is BaseMaterial3D:
				materiau.albedo_texture = TEXTURES_CARTES[carte.rarete][signi(carte.orientation) + 1] if carte else null
		

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://Vue/jeu.tscn") # Replace with function body.


func _on_options_pressed() -> void:
	get_tree().change_scene_to_file("res://Vue/options.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit() # Replace with function body.
