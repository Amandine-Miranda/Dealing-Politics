extends RefCounted
# Classe représentant la pioche
class_name Pioche

# Référence vers le générateur / modèle de cartes
var generateurCartes: GenerateurCartes

func _init(p_generateur: GenerateurCartes = null) -> void:
	if p_generateur != null:
		generateurCartes = p_generateur
	else:
		generateurCartes = GenerateurCartes.new()

# Pioche un nombre x de cartes selon le type de pioche et les retourne dans un tableau
func piocherCartes(nombreCartes: int, typePioche: int = GenerateurCartes.TypePioche.CLASSIQUE) -> Array[StructureCarte]:
	var cartesPiochees: Array[StructureCarte] = []
	for i in range(nombreCartes):
		var orientation = generateurCartes.choixOrientation()
		var rarete = generateurCartes.choixRarete(typePioche)
		var nouvelleCarte = generateurCartes.creerCarte(orientation, rarete)
		cartesPiochees.append(nouvelleCarte)
	return cartesPiochees
