extends RefCounted
# pour pouvoir utiliser la classe où l'on souhaite, avec : GenerateurCartes.new()
class_name GenerateurCartes

# Les deux types de pioches possibles :
enum TypePioche {CLASSIQUE, PAYANT}

# Poids par rareté d'une carte dans cet ordre : [commun, peu commun, rare, épique, légendaire]
var poidsPiocheClassique := PackedFloat32Array([60, 30, 8, 1.8, 0.2])

# seul le rapport entre les nombres compte (ils n'ont pas besoin de faire 100).
# on a 3 fois plus de chance de tomber sur une légendaire (15) que sur une commune (5)
var poidsPiochePayant := PackedFloat32Array([5, 20, 35, 25, 15])

# génère un nombre aléatoire
# utilisé dans les méthodes pour tirer la rareté et l'orientation
var generateurAleatoire := RandomNumberGenerator.new()

# Nommage: tabCartes[x][y]
# x => orientation politique (0 : gauche, 1 : droite)
# y => rareté (0 : commun, 1 : peu commun, 2 : rare, 3 : épique, 4 : légendaire)

var tabCartes = [
	[ # GAUCHE (x=0)
		[ # COMMUN (y=0)
			StructureCarte.new("Stream Twitch sur le budget 2027", "Tu décortiques en direct les économies prévues dans le budget 2027, tchat ouvert."),
			StructureCarte.new("Vulgarisation sur les lycées", "Tu expliques sur YouTube pourquoi les classes surchargées et le manque de professeurs ont poussé les lycéens à bloquer leurs établissements."),
			StructureCarte.new("TikTok sur le coût de la vie", "Tu publies un format court sur la hausse du coût de la vie et les fins de mois difficiles."),
		],
		[ # PEU COMMUN (y=1)
			StructureCarte.new("Invité chez Quotidien", "Tu passes dans une émission de TMC plutôt associée à la gauche et tu touches un nouveau public."),
			StructureCarte.new("Entretien avec Blast", "Tu es interviewé par Blast, un média indépendant plutôt associé à la gauche."),
			StructureCarte.new("Live avec des syndicats enseignants", "Tu reçois en direct des représentants syndicaux de l'Éducation nationale pour parler des conditions de travail dans les écoles."),
		],
		[ # RARE (y=2)
			StructureCarte.new("Live spécial mobilisation lycéenne", "Tu relaies en direct les blocages de lycées et les revendications des élèves : plus de professeurs et moins d'élèves par classe."),
			StructureCarte.new("Soirée spéciale présidentielle 2027", "Tu animes une soirée Twitch sur les programmes des candidats de gauche pour la présidentielle de 2027."),
		],
		[ # EPIQUE (y=3)
			StructureCarte.new("Soutien à La France insoumise", "Tu défends publiquement la ligne de Jean-Luc Mélenchon (LFI) pour la présidentielle de 2027."),
			StructureCarte.new("Reportage dans les lycées de banlieue", "Tu pars en reportage dans les lycées de banlieue parisienne où la mobilisation a démarré."),
		],
		[ # LEGENDAIRE (y=4)
			StructureCarte.new("Appel à la grève générale", "Tu appelles en direct à rejoindre les grèves et manifestations contre le budget 2027. Audience énorme, backlash possible si les cortèges dégénèrent."),
			StructureCarte.new("Clash en direct", "Tu attaques frontalement un adversaire politique devant tout le monde. Audience énorme, backlash possible."),
		],
	],
	[ # DROITE (x=1)
		[ # COMMUN (y=0)
			StructureCarte.new("Vidéo sur les émeutes d'octobre", "Tu publies sur YouTube une vidéo soignée sur les pillages du week-end du 17 octobre et la réponse de l'État."),
			StructureCarte.new("Thread sur le déficit public", "Tu analyses sur X le déficit public et le budget 2027, graphiques à l'appui."),
			StructureCarte.new("Vidéo identité locale", "Tu mets en avant les traditions et le patrimoine de ta région."),
		],
		[ # PEU COMMUN (y=1)
			StructureCarte.new("Plateau CNews", "Tu es invité sur CNews, un média plutôt associé à la droite, face à un public acquis."),
			StructureCarte.new("Interview sur Europe 1", "Tu es interviewé sur Europe 1, une radio plutôt associée à la droite, au sujet de la sécurité."),
			StructureCarte.new("Tribune dans Valeurs actuelles", "Tu signes une tribune dans Valeurs actuelles, un hebdomadaire plutôt associé à la droite, sur l'autorité à l'école."),
		],
		[ # RARE (y=2)
			StructureCarte.new("Série sur l'autorité à l'école", "Tu publies une série de vidéos très soignées sur l'autorité des professeurs et la sécurité dans les établissements."),
			StructureCarte.new("Soirée spéciale présidentielle 2027", "Tu animes un live YouTube sur les programmes des candidats de droite pour la présidentielle de 2027."),
		],
		[ # EPIQUE (y=3)
			StructureCarte.new("Soutien au Rassemblement national", "Tu défends publiquement la ligne de Marine Le Pen (RN) pour la présidentielle de 2027."),
			StructureCarte.new("Documentaire sur les commerçants pillés", "Tu sors un long format très travaillé sur les commerçants dont les boutiques ont été pillées lors du week-end du 17 octobre."),
		],
		[ # LEGENDAIRE (y=4)
			StructureCarte.new("Appel à l'état d'urgence", "Tu exiges en direct l'état d'urgence et des pouvoirs élargis pour la police. Audience énorme, démonétisation possible."),
			StructureCarte.new("Charge virale contre les médias", "Tu lances une sortie outrancière qui fait le buzz. Audience énorme, démonétisation possible."),
		],
	],
]

# Tire une rareté (0 à 4) selon le type de pioche
func choixRarete(typePioche: int) -> int:
	#  type de tableau exigé par rand_weighted (avec des floats et renvoie un int)
	# et plus joli pour les pourcentages => 0,2%...
	var poids: PackedFloat32Array
	if typePioche == TypePioche.CLASSIQUE:
		poids = poidsPiocheClassique
	else:
		poids = poidsPiochePayant
	return generateurAleatoire.rand_weighted(poids)

# Définit l'orientation de la carte piochée : 0 gauche, 1 droite
func choixOrientation() -> int:
	return generateurAleatoire.randi_range(0, 1)

# Renvoie une carte au hasard parmi celles de la case (orientation, rarete)
func creerCarte(orientation: int, rarete: int) -> StructureCarte:
	# vérifie que l’orientation est bien 0 ou 1, et que la rareté existe dans la liste de ce bord (de 0 à 4)
	assert(orientation >= 0 and orientation < tabCartes.size() and rarete >= 0 and rarete < tabCartes[orientation].size(), "Coordonnées invalides : (%d, %d)" % [orientation, rarete])
	
	# vérifie que la liste de cette case n’est pas vide (qu'il y a bien une carte)
	assert(tabCartes[orientation][rarete].size() > 0, "Aucune carte pour (%d, %d)" % [orientation, rarete])
	
	# choisit une carte au hasard dans la liste de la case, avec la même chance pour chacune.
	return tabCartes[orientation][rarete].pick_random()
