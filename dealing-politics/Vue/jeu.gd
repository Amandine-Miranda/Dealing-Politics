extends Control

var estCache: bool = false

var carteSelectionnee: Node3D = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if(carteSelectionnee != null):
		$fenetreJeu/jeuPrincipal/btnValiderMargeBox/btnValiderJournee.disabled = false
	else:
		$fenetreJeu/jeuPrincipal/btnValiderMargeBox/btnValiderJournee.disabled = true
	

func _on_btn_carte_1_button_up() -> void:
	onSelectedCard("1")

func _on_btn_carte_2_button_up() -> void:
	onSelectedCard("2")


func _on_btn_carte_3_button_up() -> void:
	onSelectedCard("3")


func _on_btn_carte_4_button_up() -> void:
	onSelectedCard("4");

func onSelectedCard(numCarte: String) -> void:
	var carte = get_node_or_null("fenetreJeu/jeuPrincipal/cartesMargeBox/cartesBox/3DViewerCartes/fenetre3DCartes/Carte" + str(numCarte))
	
	if carte == null:	#juste au cas-où
		return

	if carteSelectionnee == null: #si aucune carte actuellement selectionnée, on sélectionne celle qui a été cliquée
		carteSelectionnee = carte
		carte.scale = Vector3(1.1, 1.1, 1.1)
		carte.position.y -= 0.01
	elif carteSelectionnee != carte: #si une autre carte était sélectionnée, on la déselectionne et on sélectionne la nouvelle qui a été cliquée 
		var old_index = carteSelectionnee.name.right(1)
		onSelectedCard(old_index)
		onSelectedCard(numCarte)
	else: #sinon, c'est que la carte selectionnée était déjà celle sur laquelle on a cliqué, on la déselectionne alors
		carte.scale = Vector3.ONE
		carte.position.y += 0.01
		carteSelectionnee = null
		

func _on_btn_menu_button_up() -> void:
	get_tree().change_scene_to_file("res://Vue/menu.scn")


func _on_btn_store_button_up() -> void:
	get_node("fenetreBoutique").slide()
			
