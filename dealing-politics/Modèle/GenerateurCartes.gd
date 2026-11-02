extends RefCounted
# pour pouvoir utiliser la classe où l'on souhaite, avec : GenerateurCartes.new()
class_name GenerateurCartes

# Nommage: tab_cartes[x][y]
# x => orientation politique (0 : gauche, 1 : droite)
# y => rareté (0 : commun, 1 : peu commun, 2 : rare, 3 : épique, 4 : légendaire)
# tableau à 2ble entrée contenant un tableau de dictionnaires (plusieurs dico pour les actions communes)

# il faudrait mettre autant de cartes dans légendaire que dans commun et autres...
var tab_cartes = [
	[ # GAUCHE (x=0)
		# COMMUN
		StructureCarte.new("Stream vulgarisation écolo", "Tu expliques la transition écologique en direct, tchat ouvert."),       # y=0
		StructureCarte.new("Débat avec le tchat", "Tu passes la soirée à débattre d'un sujet de société avec ta communauté."),   # y=1
		StructureCarte.new("Pétition citoyenne", "Tu relaies une pétition et invites tes viewers à la signer."),                 # y=2
		# PEU COMMUN
		StructureCarte.new("Invité chez Quotidien", "Tu passes dans un média plutôt associé à la gauche et tu touches un nouveau public."), # y=3
		StructureCarte.new("Interview d'une association", "Tu donnes la parole à une association de terrain pendant ton live."), # y=4
		# RARE
		StructureCarte.new("Série de lives thématiques", "Tu enchaînes plusieurs soirées de vulgarisation sur un même sujet."),  # y=5
		# EPIQUE
		StructureCarte.new("Documentaire d'investigation", "Tu produis un long format sur un sujet social."),                    # y=6
		# LEGENDAIRE
		StructureCarte.new("Clash en direct", "Tu attaques frontalement un adversaire politique devant tout le monde. Audience énorme, backlash possible."), # y=7
	],
	[ # DROITE (x=1)
		# COMMUN
		StructureCarte.new("Vidéo sur la sécurité", "Tu publies une vidéo soigneusement montée sur l'ordre public."),            # y=0
		StructureCarte.new("Thread économie", "Tu détailles l'effet des taxes sur les entreprises, graphiques à l'appui."),     # y=1
		StructureCarte.new("Vidéo identité locale", "Tu mets en avant les traditions et le patrimoine de ta région."),           # y=2
		# PEU COMMUN
		StructureCarte.new("Plateau CNews", "Tu es invité dans un média plutôt associé à la droite, face à un public acquis."), # y=3
		StructureCarte.new("Mini-documentaire entrepreneuriat", "Tu produis un court documentaire très travaillé sur de jeunes patrons."), # y=4
		# RARE
		StructureCarte.new("Série de vidéos pédagogiques", "Tu expliques un sujet économique en plusieurs épisodes très soignés."), # y=5
		# EPIQUE
		StructureCarte.new("Grand format produit", "Tu sors une vidéo cinématographique sur un sujet de société."),              # y=6
		# LEGENDAIRE
		StructureCarte.new("Charge virale contre les médias", "Tu lances une sortie outrancière qui fait le buzz. Audience énorme, démonétisation possible."), # y=7
	],
]

	
func creer_carte(x: int, y: int) -> StructureCarte:
	assert(x >= 0 and x < tab_cartes.size() and y >= 0 and y < tab_cartes[x].size(), "Coordonnées invalides : (%d, %d)" % [x, y])
	return tab_cartes[x][y]
	
