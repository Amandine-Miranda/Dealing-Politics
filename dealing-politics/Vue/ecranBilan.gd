extends Control

@onready var lblVerdict = $fondGrpBilanTitre/contourGrpBilanTitre/grpBilanTitre/grpBilan/lblVerdict

@onready var lblFollowersEG = $fondGrpBilanTitre/contourGrpBilanTitre/grpBilanTitre/grpBilan/grpFollowersStats/grpFollowers/lblFollowersExtremeGauche
@onready var lblFollowersG = $fondGrpBilanTitre/contourGrpBilanTitre/grpBilanTitre/grpBilan/grpFollowersStats/grpFollowers/lblFollowersGauche
@onready var lblFollowersC = $fondGrpBilanTitre/contourGrpBilanTitre/grpBilanTitre/grpBilan/grpFollowersStats/grpFollowers/lblFollowersCentre
@onready var lblFollowersD = $fondGrpBilanTitre/contourGrpBilanTitre/grpBilanTitre/grpBilan/grpFollowersStats/grpFollowers/lblFollowersDroite
@onready var lblFollowersED = $fondGrpBilanTitre/contourGrpBilanTitre/grpBilanTitre/grpBilan/grpFollowersStats/grpFollowers/lblFollowersExtremeDroite

@onready var lblVisibilite = $"fondGrpBilanTitre/contourGrpBilanTitre/grpBilanTitre/grpBilan/grpFollowersStats/grpStats/lblVisibilité"
@onready var lblVoixEstimees = $"fondGrpBilanTitre/contourGrpBilanTitre/grpBilanTitre/grpBilan/grpFollowersStats/grpStats/lblVoixEstimées"
@onready var lblCoherence = $"fondGrpBilanTitre/contourGrpBilanTitre/grpBilanTitre/grpBilan/grpFollowersStats/grpStats/lblCohérence"
@onready var lblPublicExtremes = $fondGrpBilanTitre/contourGrpBilanTitre/grpBilanTitre/grpBilan/grpFollowersStats/grpStats/lblPublicExtremes
@onready var lblBacklash = $fondGrpBilanTitre/contourGrpBilanTitre/grpBilanTitre/grpBilan/grpFollowersStats/grpStats/lblBacklash
@onready var lblFollowersPerdus = $fondGrpBilanTitre/contourGrpBilanTitre/grpBilanTitre/grpBilan/grpFollowersStats/grpStats/lblFollowersPerdus
@onready var lblBoutiquesFermees = $fondGrpBilanTitre/contourGrpBilanTitre/grpBilanTitre/grpBilan/grpFollowersStats/grpStats/lblBoutiquesFermees

# Called when the node enters the scene tree for the first time.
func _ready() -> void:

	var c := Jeu.controleur
	if c == null:  # scène lancée seule avec F6 : pas de partie
		return
		
	lblVerdict.text = c.obtenirVerdict()
	
	lblFollowersEG.text = "Followers d'extrême gauche : " + str(roundi(c.obtenirPourcentageDe(-2))) + "% (" + str(c.obtenirFollowersDe(-2)) + ")"
	lblFollowersG.text = "Followers de gauche : " + str(roundi(c.obtenirPourcentageDe(-1))) + "% (" + str(c.obtenirFollowersDe(-1)) + ")"
	lblFollowersC.text = "Followers du centre : " + str(roundi(c.obtenirPourcentageDe(0))) + "% (" + str(c.obtenirFollowersDe(0)) + ")"
	lblFollowersD.text = "Followers de droite : " + str(roundi(c.obtenirPourcentageDe(1))) + "% (" + str(c.obtenirFollowersDe(1)) + ")"
	lblFollowersED.text = "Followers d'extrême droite : " + str(roundi(c.obtenirPourcentageDe(2))) + "% (" + str(c.obtenirFollowersDe(2)) + ")"
	
	lblVisibilite.text = "Visibilité : " + str(c.obtenirTotalFollowers()) + " Followers"
	lblVoixEstimees.text = "Votes influencés : " + str(c.obtenirVoixEstimees())
	lblCoherence.text = "Cohérence : " + str(roundi(c.obtenirCoherence()*100)) + "%"
	lblPublicExtremes.text = "Public aux extrêmes : " + str(roundi(c.obtenirPartExtreme())) + "%"
	lblBacklash.text = "Backlash : " + str(c.obtenirNbBacklashs())
	lblFollowersPerdus.text = "Followers perdus : " + str(c.obtenirFollowersPerdus())
	lblBoutiquesFermees.text = "Boutiques fermées : " + str(c.obtenirNbStoresFermes())


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_btn_menu_button_up() -> void:
	get_tree().change_scene_to_file("res://Vue/menu.scn")
