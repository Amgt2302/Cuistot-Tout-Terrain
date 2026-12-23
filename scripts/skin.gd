class_name WorldSkin
extends RefCounted
## Habillage du monde : même jeu, même style, autre décor.
## À la Plage on vend des cocktails : les textes de la campagne sont traduits ici
## (remplacement en une seule passe, les expressions les plus longues d'abord).

## Phrases entières (tutoriel, aides des zones)
const BEACH_FULL := {
	"Apporte ça au poste FRITERIE, à côté du barnum derrière le camion : la machine s'occupe du reste.": "Pose ces morceaux au BARNUM : des clients en veulent en plus avec leur smoothie.\nPour en faire un smoothie, passe sur le MIXEUR.",
	"Plante des patates au fond du potager.\nPose-les sur la PLANCHE collée à la FRITERIE, à côté du barnum : une fois coupées, elles glissent dans la machine.\n\nAchète ensuite le Menu Frites sur l'affiche MENU du camion.": "Plante des ananas au fond du verger. La PLANCHE À FRUITS coupe ananas, bananes et fraises : tout attend dans la CAGETTE.\n\nLes clients veulent un parfum précis, parfois avec des morceaux de fruit en plus ! Passe sur le MIXEUR avec tes fruits : en AUTO il prend tout, ou choisis un parfum.\n\nAchète le Menu Smoothie sur l'affiche MENU du camion.",
	"Ce qui est mûr va seul dans la CAGETTE au bord du POTAGER.\nMarche sur sa zone pour la vider, puis porte tout à la PLANCHE (ce qui vient du champ du fond va à la planche collée à la FRITERIE).\nUn livreur le fait aussi quand il a le temps.": "Ce qui est mûr va seul dans la CAGETTE au bord du VERGER.\nMarche sur sa zone pour la vider, puis porte les fruits à la PLANCHE (celle du MIXEUR dès que tu l'as).\nUn livreur le fait aussi quand il a le temps.",
	"Pose ça sur la PLANCHE collée à la FRITERIE, à côté du barnum derrière le camion.\nTape 3 fois pour couper : ça part tout seul dans la machine.": "Pose ça sur la PLANCHE À FRUITS, à côté du MIXEUR derrière le camion.\nTape 3 fois pour couper : les morceaux vont dans la CAGETTE.",
	"Tape 2 fois une vache pour obtenir un steak": "Tape 2 fois un cocotier pour faire tomber une noix de coco",
	"Pose le steak cru sur le grill": "Pose la noix de coco au bar à shakers",
	"Tape le grill pour retourner le steak": "Tape le shaker pour le secouer",
	"Ramasse le steak cuit": "Ramasse le coco frappé",
	"Récolte le blé en marchant dessus": "Récolte la canne à sucre en marchant dessus",
	"Pose le blé au moulin et tape 5 fois": "Pose la canne à la presse et tape 5 fois",
	"Ramasse la farine et mets-la au four": "Ramasse le sucre et mets-le au givreur à verres",
	"Pose pain + steak sous le barnum derrière le camion (PRÉPA)": "Pose verre + coco frappé sous le barnum derrière le camion (PRÉPA)",
	"Le potager est ouvert !": "Le verger est ouvert !",
	"Tape une parcelle pour PLANTER, tape encore pour ARROSER.\nQuand c'est mûr, marche dessus pour cueillir.\n\nCoupe salades et tomates sur la PLANCHE (en cuisine), puis apporte-les au camion.": "Tape une parcelle pour PLANTER, tape encore pour ARROSER.\nQuand c'est mûr, marche dessus pour cueillir.\n\nCoupe bananes et fraises sur la PLANCHE (en cuisine), puis apporte-les au barnum.",
	"Des frites !": "Des smoothies !",
	"La forêt est ouverte !": "La jungle est ouverte !",
	"Des champignons poussent dans la clairière.\nMarche sur les touffes brunes pour les cueillir, TAPE 3 fois les gros rouges.\nIls repoussent ! Coupe-les ensuite sur la planche : les clients veulent du Forestier !": "Du cacao pousse dans la clairière.\nMarche sur les petits cacaoyers pour cueillir les cabosses, TAPE 3 fois les gros.\nIls repoussent ! Coupe-les ensuite sur la planche : les clients veulent du Choco Banana !",
	"Le lac est ouvert !": "Le lagon est ouvert !",
	"Va au bout du ponton et tape pour lancer ta ligne.\nQuand ça mord, TAPE vite !\nMets le poisson dans la friteuse pour le Fish Burger.": "Va au bout du ponton et tape pour pêcher des coquillages.\nQuand ça mord, TAPE vite !\nLa confiserie en fait des bonbons pour la Coquillage Party.",
	"Les chèvres sont là !": "Les vaches sont là !",
	"RESTE APPUYÉ sur une chèvre pour remplir la jauge et obtenir une brique de lait.\nLa fromagerie la transforme en fromage.": "RESTE APPUYÉ sur une vache pour remplir la jauge et obtenir une brique de lait.\nLa crèmerie la transforme en chantilly.",
	"Reste appuyé sur la chèvre !": "Reste appuyé sur la vache !",
	"Campagne terminée !": "Plage terminée !",
	"Un secret se cache quelque part...": "Un secret se cache quelque part...",
}

## Mots et expressions (longues d'abord, appliqués en une passe)
const BEACH_WORDS := {
	"de les porter au grill": "de les porter au shaker", "Champignon": "Cacao", "Champi coupé": "Chocolat",
	# Phrases où le mot à mot sonnait faux (ou qui parlent d'un autre monde : gardées telles quelles)
	"La campagne où tout commence : ton premier food truck de burgers.": "La campagne où tout commence : ton premier food truck de burgers.",
	"Burgers, salades, frites, fromage et poisson pané": "Burgers, salades, frites, fromage et poisson pané",
	"la campagne de ce monde": "la campagne de ce monde",
	"Finis la campagne\npour le réveiller !": "Finis l'aventure\npour le réveiller !",
	"te prête ses vaches": "te prête ses vaches", "Les vaches": "Les vaches",
	"Champignons, récolte auto et livreur": "Cacao, récolte auto et livreur",
	"Lait, fromagerie, éleveur et frigos": "Lait, crèmerie, éleveur et frigos",
	"Légumes, patates et arrosage": "Fruits, ananas et arrosage",
	"collée à la FRITERIE": "collée au MIXEUR",
	"à côté de l'enclos des chèvres": "à côté du pré des vaches",
	"au fond du potager": "au fond du verger", "un potager": "un verger",
	"gros champignons": "gros cacaoyers",
	"Cueilleur automatique !": "Cueillette automatique !",
	"Plus de champignons !": "Plus de cacao !", "Nouvel ingrédient : champignons !": "Nouvel ingrédient : cacao !",
	"Champignons": "Cacao",
	"Il faut du blé !": "Il faut de la canne à sucre !",
	"Pose des légumes ou des champignons": "Pose des fruits ou du cacao",
	"Poisson cru": "Coquillage", "Poisson frit": "Bonbon coquillage",
	"Il tape les vaches dans l'enclos et": "Il secoue les cocotiers et",
	"Tapoter": "Secouer",
	# Recettes
	"Classique": "Coco Loco", "Burger Jardin": "Banana Coco", "Burger Tomate": "Tropical Fraise",
	"Menu Frites": "Menu Smoothie", "Le Forestier": "Choco Banana", "Cheeseburger": "Coco Chantilly",
	"Le Montagnard": "Le Volcan", "Fish Burger": "Coquillage Party", "Le Grand Chef": "Le Grand Tiki",
	# Succès
	"Main verte": "Main tropicale", "Rouge tomate": "Rouge fraise", "Patate chaude": "Ananas frappé",
	"Cueilleur": "Chocolatier", "Petit fromager": "Roi de la chantilly", "Pêcheur du dimanche": "Chasseur de coquillages",
	"Ami des vaches": "Secoueur de cocotiers", "Boum champignon": "Boum cacao", "Burger star": "Cocktail star",
	"Magnat du burger": "Magnat du cocktail", "Gnome farceur": "Bouteille à la mer", "Coin coin !": "Clac clac !",
	"Trouver le gnome caché et le tapoter 5 fois": "Trouver la bouteille cachée et la tapoter 5 fois",
	"Faire copain avec le canard du lac": "Faire copain avec le crabe du lagon",
	# Boutique
	"Vache en plus": "Cocotier en plus", "Une vache de plus dans l'enclos": "Un cocotier de plus dans la cocoteraie",
	"Chèvre en plus": "Vache en plus", "Une chèvre de plus dans l'enclos": "Une vache de plus dans le pré",
	"Passerelles du potager": "Passerelles du verger", "Coin à champignons": "Coin à cacao",
	"4 touffes de champignons en plus": "4 cacaoyers en plus",
	# Postes (majuscules)
	"GRILL 2 PLACES": "SHAKER 2 PLACES", "GRILL 3 PLACES": "SHAKER 3 PLACES", "GRILL AUTO": "SHAKER AUTO",
	"GRILL": "SHAKER", "MOULIN\nAUTO": "PRESSE\nAUTO", "MOULIN": "PRESSE", "FOUR": "GIVREUR",
	"FROMAGERIE": "CRÈMERIE", "FRITEUSE": "CONFISERIE", "FRITERIE": "MIXEUR", "POTAGER": "VERGER",
	"FORÊT": "JUNGLE", "CHÈVRES": "VACHES", "LE LAC": "LE LAGON", "\nLAC": "\nLAGON", "CHAMP DE\nPATATES": "CHAMP\nD'ANANAS",
	"ÉLEVEUR": "GRIMPEUR", "CHAMPIS": "CACAO", "CHAMPIGNONS": "CACAO", "FROMAGE": "CHANTILLY",
	"TAPE POUR\nRETOURNER !": "TAPE POUR\nSECOUER !", "LAIT ": "LAIT ",
	# Phrases courantes
	"Le grill retourne tout seul !": "Le shaker se secoue tout seul !",
	"L'éleveur remplit une cagette de steaks !": "Le grimpeur remplit une cagette de cocos !",
	"Deux fois plus de champignons !": "Deux fois plus de cacao !",
	"Fromagerie 2x plus rapide !": "Crèmerie 2x plus rapide !",
	"Champ de patates !": "Champ d'ananas !",
	"Ramasse d'abord tes steaks !": "Ramasse d'abord tes noix de coco !",
	"Ramasse d'abord tes poissons !": "Ramasse d'abord tes coquillages !",
	"Ramasse d'abord les champignons !": "Ramasse d'abord le cacao !",
	"Pose un steak cru sur le grill": "Pose une noix de coco au shaker",
	"Le chef court plus vite !": "Le chef court plus vite !",
	"Grill : ": "Shaker : ", "Moulin automatique !": "Presse automatique !",
	"Un client VIP arrive !": "Un client VIP arrive !",
	"Bon... un Classique alors !": "Bon... un Coco Loco alors !",
	"Il repousse...": "Il repousse...",
	"Farine": "Sucre", "farine": "sucre",
	# Ingrédients
	"steaks crus": "noix de coco", "steak cru": "noix de coco", "Steak": "Coco", "steaks": "cocos frappés", "steak": "coco frappé",
	"Pain": "Verre", "pains": "verres", "pain": "verre",
	"Salade": "Banane", "salades": "bananes", "salade": "banane",
	"Tomate": "Fraise", "tomates": "fraises", "tomate": "fraise",
	"Champi": "Choco", "champignons": "cabosses de cacao", "champignon": "cabosse",
	"gros champignons rouges": "gros cacaoyers", "Gros champignons": "Gros cacaoyers",
	"Fromage": "Chantilly", "fromages": "chantillys", "fromage": "chantilly",
	"Poisson": "Bonbon", "poissons": "coquillages", "poisson": "coquillage",
	"Frites": "Smoothie", "cornets de frites": "smoothies", "frites": "smoothies",
	"patates": "ananas", "patate": "ananas",
	"blé": "canne à sucre", "Blé": "Canne",
	"burgers": "cocktails", "burger": "cocktail", "Burger": "Cocktail",
	"Tapoter 100 fois les vaches": "Secouer 100 fois les cocotiers", "Tapoter %d fois les vaches": "Secouer %d fois les cocotiers",
	"Traire": "Traire", "vaches": "cocotiers",
	"Griller": "Secouer", "Cuire": "Givrer", "Frire": "Mixer", "Pêcher": "Ramasser", "Faire": "Fouetter",
	"Couper": "Couper", "Éclater": "Secouer",
	"la campagne": "la plage", "La Campagne": "La Plage",
}


## ------------------------------------------------------------ Monde 3 : LE DÉSERT (taco truck)
const DESERT_FULL := {
	"Tape 2 fois une vache pour obtenir un steak": "Tape 2 fois une poule pour obtenir du poulet",
	"Pose le steak cru sur le grill": "Pose le poulet cru sur la plancha",
	"Tape le grill pour retourner le steak": "Tape la plancha pour retourner le poulet",
	"Ramasse le steak cuit": "Ramasse le poulet grillé",
	"Ramasse la farine et mets-la au four": "Ramasse la farine et mets-la au four à tortillas",
	"Pose pain + steak sous le barnum derrière le camion (PRÉPA)": "Pose tortilla + poulet sous le barnum derrière le camion (PRÉPA)",
	"Le potager est ouvert !": "Le potager est ouvert !",
	"Tape une parcelle pour PLANTER, tape encore pour ARROSER.\nQuand c'est mûr, marche dessus pour cueillir.\n\nCoupe salades et tomates sur la PLANCHE (en cuisine), puis apporte-les au camion.": "Tape une parcelle pour PLANTER, tape encore pour ARROSER.\nQuand c'est mûr, marche dessus pour cueillir.\n\nÉcrase les avocats en guacamole et coupe les tomates en salsa sur la PLANCHE, puis apporte-les au barnum.",
	"Des frites !": "Des nachos !",
	"Plante des patates au fond du potager.\nPose-les sur la PLANCHE collée à la FRITERIE, à côté du barnum : une fois coupées, elles glissent dans la machine.\n\nAchète ensuite le Menu Frites sur l'affiche MENU du camion.": "Plante du maïs au fond du potager.\nApporte-le à la MACHINE À NACHOS, à côté du barnum derrière le camion.\n\nAchète ensuite le Menu Nachos sur l'affiche MENU du camion.",
	"La forêt est ouverte !": "Le canyon est ouvert !",
	"Des champignons poussent dans la clairière.\nMarche sur les touffes brunes pour les cueillir, TAPE 3 fois les gros rouges.\nIls repoussent ! Coupe-les ensuite sur la planche : les clients veulent du Forestier !": "Des piments poussent au fond du canyon.\nMarche sur les petits plants pour les cueillir, TAPE 3 fois les piments géants.\nIls repoussent ! Hache-les ensuite sur la planche : les clients veulent du Taco Piquant !",
	"Le lac est ouvert !": "L'oasis est ouverte !",
	"Va au bout du ponton et tape pour lancer ta ligne.\nQuand ça mord, TAPE vite !\nMets le poisson dans la friteuse pour le Fish Burger.": "Va au bout du ponton et tape pour lancer ta ligne.\nQuand ça mord, TAPE vite !\nMets le poisson dans la friteuse pour le Taco Poisson.",
	"La Plage arrive bientôt !": "Le monde 4 arrive bientôt !",
	"Campagne terminée !": "Désert terminé !",
	"Bravo chef, tu as tout débloqué dans la campagne !\n\nLe portail vers le MONDE 2 : LA PLAGE est ouvert.\nMarche dedans pour partir vendre des glaces !": "Bravo chef, tu as tout débloqué dans le désert !\n\nUn trophée de plus sur ton camion.\nLe monde 4 arrive bientôt...",
	"Campagne terminée ! Entre dans le portail !": "Désert terminé ! Le monde 4 arrive bientôt",
	"MONDE 2 :\nLA PLAGE": "MONDE 4",
	"PORTAIL :\nCAMPAGNE": "PORTAIL :\nPLAGE",
}

const DESERT_WORDS := {
	"Champignons": "Piments", "Champignon": "Piment",
	# Recettes
	"Classique": "Taco Poulet", "Burger Jardin": "Taco Guaca", "Burger Tomate": "Taco Salsa",
	"Menu Frites": "Menu Nachos", "Le Forestier": "Taco Piquant", "Cheeseburger": "Taco Fromage",
	"Le Montagnard": "El Gigante", "Fish Burger": "Taco Poisson", "Le Grand Chef": "Le Grand Festin",
	# Succès
	"Main verte": "Roi du guaca", "Rouge tomate": "Salsa maestro", "Patate chaude": "Nachos party",
	"Cueilleur": "Piment fort", "Ami des vaches": "Ami des poules", "Boum champignon": "Boum piment",
	"Burger star": "Taco star", "Magnat du burger": "Magnat du taco", "Gnome farceur": "Cactus bavard",
	"Coin coin !": "Le petit tatou",
	"Trouver le gnome caché et le tapoter 5 fois": "Trouver le cactus qui parle et le tapoter 5 fois",
	"Faire copain avec le canard du lac": "Faire copain avec le tatou de l'oasis",
	# Boutique
	"Vache en plus": "Poule en plus", "Une vache de plus dans l'enclos": "Une poule de plus dans le poulailler",
	"Coin à champignons": "Coin à piments", "4 touffes de champignons en plus": "4 piments en plus",
	# Postes
	"GRILL": "PLANCHA", "FRITERIE": "NACHOS", "LA FORÊT": "LE CANYON", "FORÊT": "CANYON", "LE LAC": "L'OASIS", "\nLAC": "\nOASIS",
	"CHAMP DE\nPATATES": "CHAMP\nDE MAÏS", "ÉLEVEUR": "FERMIER", "CHAMPIGNONS": "PIMENTS",
	"FOUR": "FOUR À\nTORTILLAS",
	# Phrases
	"Le grill retourne tout seul !": "La plancha retourne toute seule !",
	"L'éleveur remplit une cagette de steaks !": "Le fermier remplit une cagette de poulet !",
	"Deux fois plus de champignons !": "Deux fois plus de piments !",
	"Champ de patates !": "Champ de maïs !",
	"Ramasse d'abord tes steaks !": "Ramasse d'abord ton poulet !",
	"Ramasse d'abord les champignons !": "Ramasse d'abord les piments !",
	"Pose un steak cru sur le grill": "Pose du poulet cru sur la plancha",
	"Grill : ": "Plancha : ",
	"Bon... un Classique alors !": "Bon... un Taco Poulet alors !",
	"Le chef court plus vite !": "Le chef court plus vite !",
	# Ingrédients
	"steaks crus": "poulets crus", "steak cru": "poulet cru", "Steak": "Poulet", "steaks": "poulets", "steak": "poulet",
	"Pain": "Tortilla", "pains": "tortillas", "pain": "tortilla",
	"Salade": "Guaca", "salades": "avocats", "salade": "avocat",
	"Tomate": "Salsa",
	"Champi": "Piment", "champignons": "piments", "champignon": "piment",
	"gros champignons rouges": "gros piments géants", "Gros champignons": "Gros piments",
	"Frites": "Nachos", "cornets de frites": "paniers de nachos", "frites": "nachos",
	"patates": "maïs", "patate": "maïs",
	"burgers": "tacos", "burger": "taco", "Burger": "Taco",
	"Tapoter 100 fois les vaches": "Tapoter 100 fois les poules", "vaches": "poules",
	"Griller": "Griller", "Frire": "Frire", "Couper": "Couper",
	"la campagne": "le désert", "La Campagne": "Le Désert",
}



## ------------------------------------------------------------ Monde 4 : L'ARCTIQUE (glacier)
const ARCTIC_FULL := {
	"Tape 2 fois une vache pour obtenir un steak": "Tape 2 fois un renne pour obtenir un bidon de crème",
	"Pose le steak cru sur le grill": "Verse la crème dans la sorbetière",
	"Tape le grill pour retourner le steak": "Tape la sorbetière pour tourner la manivelle",
	"Ramasse le steak cuit": "Ramasse la boule de glace vanille",
	"Ramasse la farine et mets-la au four": "Ramasse la farine et mets-la au gaufrier",
	"Pose pain + steak sous le barnum derrière le camion (PRÉPA)": "Pose cornet + boule vanille sous le barnum derrière le camion (PRÉPA)",
	"Le potager est ouvert !": "La serre est ouverte !",
	"Tape une parcelle pour PLANTER, tape encore pour ARROSER.\nQuand c'est mûr, marche dessus pour cueillir.\n\nCoupe salades et tomates sur la PLANCHE (en cuisine), puis apporte-les au camion.": "Il fait chaud dans la serre ! Tape une parcelle pour PLANTER, tape encore pour ARROSER.\nQuand c'est mûr, marche dessus pour cueillir.\n\nPrépare myrtilles et framboises sur la PLANCHE, puis apporte-les au barnum.",
	"Des frites !": "Du chocolat chaud !",
	"Plante des patates au fond du potager.\nPose-les sur la PLANCHE collée à la FRITERIE, à côté du barnum : une fois coupées, elles glissent dans la machine.\n\nAchète ensuite le Menu Frites sur l'affiche MENU du camion.": "Plante des cacaoyers au fond de la serre.\nApporte les fèves au CHOCOLATIER, à côté du barnum derrière le camion.\n\nAchète ensuite le Menu Choco Chaud sur l'affiche MENU du camion.",
	"La forêt est ouverte !": "La pinède est ouverte !",
	"Des champignons poussent dans la clairière.\nMarche sur les touffes brunes pour les cueillir, TAPE 3 fois les gros rouges.\nIls repoussent ! Coupe-les ensuite sur la planche : les clients veulent du Forestier !": "Des pommes de pin tombent dans la clairière.\nMarche dessus pour les ramasser, TAPE 3 fois les gros sapins.\nElles repoussent ! Sors-en les pignons sur la planche : les clients veulent du Pignon Crunch !",
	"Le lac est ouvert !": "La banquise est ouverte !",
	"Va au bout du ponton et tape pour lancer ta ligne.\nQuand ça mord, TAPE vite !\nMets le poisson dans la friteuse pour le Fish Burger.": "Va au trou dans la glace et tape pour lancer ta ligne.\nQuand ça mord, TAPE vite !\nLa biscuiterie en fait des biscuits poissons pour la Banquise Party.",
	"Les chèvres sont là !": "Les chèvres des neiges sont là !",
	"RESTE APPUYÉ sur une chèvre pour remplir la jauge et obtenir une brique de lait.\nLa fromagerie la transforme en fromage.": "RESTE APPUYÉ sur une chèvre pour remplir la jauge et obtenir une brique de lait.\nLa crèmerie la transforme en chantilly.",
}

const ARCTIC_WORDS := {
	"Champignons": "Pignons", "Champignon": "Pignon", "Lait, fromagerie, éleveur et frigos": "Lait, crèmerie, éleveur et frigos",
	# Recettes
	"Classique": "Cornet Vanille", "Burger Jardin": "Vanille Myrtille", "Burger Tomate": "Fruits Rouges",
	"Menu Frites": "Menu Choco Chaud", "Le Forestier": "Pignon Crunch", "Cheeseburger": "Vanille Chantilly",
	"Le Montagnard": "L'Avalanche", "Fish Burger": "Banquise Party", "Le Grand Chef": "Le Grand Glacier",
	# Succès
	"Main verte": "Roi de la myrtille", "Rouge tomate": "Framboise power", "Patate chaude": "Chocolat chaud",
	"Cueilleur": "Écureuil des neiges", "Petit fromager": "Roi de la chantilly", "Pêcheur du dimanche": "Pêcheur sur glace",
	"Ami des vaches": "Ami des rennes", "Boum champignon": "Boum sapin", "Burger star": "Glace star",
	"Magnat du burger": "Magnat de la glace", "Gnome farceur": "Bonhomme de neige", "Coin coin !": "Petit pingouin",
	"Trouver le gnome caché et le tapoter 5 fois": "Trouver le bonhomme de neige caché et le tapoter 5 fois",
	"Faire copain avec le canard du lac": "Faire copain avec le bébé pingouin",
	# Boutique
	"Vache en plus": "Renne en plus", "Une vache de plus dans l'enclos": "Un renne de plus dans l'enclos",
	"Passerelles du potager": "Passerelles de la serre", "Coin à champignons": "Coin à pommes de pin",
	"4 touffes de champignons en plus": "4 tas de pommes de pin en plus",
	# Postes
	"GRILL": "SORBETIÈRE", "FOUR": "GAUFRIER", "FROMAGERIE": "CRÈMERIE", "FRITEUSE": "BISCUITERIE",
	"FRITERIE": "CHOCOLATIER", "POTAGER": "SERRE", "LA FORÊT": "LA PINÈDE", "FORÊT": "PINÈDE",
	"LE LAC": "LA BANQUISE", "\nLAC": "\nBANQUISE", "CHAMP DE\nPATATES": "CACAOYERS\nDE LA SERRE",
	"ÉLEVEUR": "BERGER", "CHAMPIS": "POMMES DE PIN", "CHAMPIGNONS": "POMMES DE PIN", "FROMAGE": "CHANTILLY",
	"TAPE POUR\nRETOURNER !": "TAPE POUR\nTOURNER !",
	# Phrases
	"Le grill retourne tout seul !": "La sorbetière tourne toute seule !",
	"L'éleveur remplit une cagette de steaks !": "Le berger remplit une cagette de crème !",
	"Deux fois plus de champignons !": "Deux fois plus de pommes de pin !",
	"Fromagerie 2x plus rapide !": "Crèmerie 2x plus rapide !",
	"Champ de patates !": "Cacaoyers dans la serre !",
	"Ramasse d'abord tes steaks !": "Ramasse d'abord tes boules de glace !",
	"Ramasse d'abord les champignons !": "Ramasse d'abord les pommes de pin !",
	"Pose un steak cru sur le grill": "Verse la crème dans la sorbetière",
	"Grill : ": "Sorbetière : ",
	"Bon... un Classique alors !": "Bon... un Cornet Vanille alors !",
	# Ingrédients
	"steaks crus": "bidons de crème", "steak cru": "bidon de crème", "Steak": "Vanille", "steaks": "boules vanille", "steak": "boule vanille",
	"Pain": "Cornet", "pains": "cornets", "pain": "cornet",
	"Salade": "Myrtille", "salades": "myrtilles", "salade": "myrtille",
	"Tomate": "Framboise", "tomates": "framboises", "tomate": "framboise",
	"Champi": "Pignons", "champignons": "pommes de pin", "champignon": "pomme de pin",
	"gros champignons rouges": "gros sapins", "Gros champignons": "Gros sapins",
	"Fromage": "Chantilly", "fromages": "chantillys", "fromage": "chantilly",
	"Poisson": "Biscuit", "poissons": "poissons", "poisson": "poisson",
	"Frites": "Choco chaud", "cornets de frites": "chocolats chauds", "frites": "chocolats chauds",
	"patates": "fèves de cacao", "patate": "fève de cacao",
	"un burger": "une glace", "burgers": "glaces", "burger": "glace", "Burger": "Glace",
	"Tapoter 100 fois les vaches": "Tapoter 100 fois les rennes", "Tapoter %d fois les vaches": "Tapoter %d fois les rennes", "vaches": "rennes",
	"Griller": "Turbiner", "Cuire": "Gaufrer", "Frire": "Cuire",
	"la campagne": "l'Arctique", "La Campagne": "L'Arctique",
}


## ------------------------------------------------------------ Monde 5 : LE JAPON (ramen truck)
const JAPAN_FULL := {
	"Tape 2 fois une vache pour obtenir un steak": "Tape 2 fois une poule pour obtenir du poulet",
	"Pose le steak cru sur le grill": "Pose le poulet cru sur le grill à yakitori",
	"Tape le grill pour retourner le steak": "Tape le grill pour retourner les brochettes",
	"Ramasse le steak cuit": "Ramasse les yakitoris",
	"Récolte le blé en marchant dessus": "Récolte le riz en marchant dessus",
	"Pose le blé au moulin et tape 5 fois": "Pose le riz au pilon et tape 5 fois",
	"Ramasse la farine et mets-la au four": "Ramasse le riz et mets-le au cuiseur",
	"Pose pain + steak sous le barnum derrière le camion (PRÉPA)": "Pose bol de riz + yakitori sous le barnum derrière le camion (PRÉPA)",
	"Tape une parcelle pour PLANTER, tape encore pour ARROSER.\nQuand c'est mûr, marche dessus pour cueillir.\n\nCoupe salades et tomates sur la PLANCHE (en cuisine), puis apporte-les au camion.": "Tape une parcelle pour PLANTER, tape encore pour ARROSER.\nQuand c'est mûr, marche dessus pour cueillir.\n\nÉmince choux et radis sur la PLANCHE (en cuisine), puis apporte-les au camion.",
	"Des frites !": "Des tempuras !",
	"Plante des patates au fond du potager.\nPose-les sur la PLANCHE collée à la FRITERIE, à côté du barnum : une fois coupées, elles glissent dans la machine.\n\nAchète ensuite le Menu Frites sur l'affiche MENU du camion.": "Plante des patates douces au fond du potager.\nApporte-les au poste TEMPURA, à côté du barnum derrière le camion.\n\nAchète ensuite le Menu Tempura sur l'affiche MENU du camion.",
	"La forêt est ouverte !": "La bambouseraie est ouverte !",
	"Des champignons poussent dans la clairière.\nMarche sur les touffes brunes pour les cueillir, TAPE 3 fois les gros rouges.\nIls repoussent ! Coupe-les ensuite sur la planche : les clients veulent du Forestier !": "Des shiitakés poussent dans la clairière.\nMarche sur les touffes brunes pour les cueillir, TAPE 3 fois les gros.\nIls repoussent ! Coupe-les ensuite sur la planche : les clients veulent du Ramen Shiitaké !",
	"Le lac est ouvert !": "L'étang aux carpes est ouvert !",
	"Va au bout du ponton et tape pour lancer ta ligne.\nQuand ça mord, TAPE vite !\nMets le poisson dans la friteuse pour le Fish Burger.": "Va au bout du ponton et tape pour lancer ta ligne.\nQuand ça mord, TAPE vite !\nLa trancheuse en fait des sashimis pour le Sushi Party.",
	"RESTE APPUYÉ sur une chèvre pour remplir la jauge et obtenir une brique de lait.\nLa fromagerie la transforme en fromage.": "RESTE APPUYÉ sur une chèvre pour remplir la jauge et obtenir une brique de lait.\nLa tofuterie la transforme en tofu.",
	"Campagne terminée !": "Japon terminé !",
}

const JAPAN_WORDS := {
	"Champignon": "Shiitaké",
	# Recettes
	"Classique": "Donburi Poulet", "Burger Jardin": "Donburi Chou", "Burger Tomate": "Bento Radis",
	"Menu Frites": "Menu Tempura", "Le Forestier": "Ramen Shiitaké", "Cheeseburger": "Donburi Tofu",
	"Le Montagnard": "Ramen du Fuji", "Fish Burger": "Sushi Party", "Le Grand Chef": "Le Grand Bento",
	# Succès
	"Rouge tomate": "Roi du radis", "Patate chaude": "Tempura croustillante", "Cueilleur": "Chasseur de shiitakés",
	"Petit fromager": "Maître tofu", "Pêcheur du dimanche": "Pêcheur de carpes", "Ami des vaches": "Ami des poules",
	"Boum champignon": "Boum shiitaké", "Burger star": "Ramen star", "Magnat du burger": "Magnat du ramen",
	"Gnome farceur": "Chat porte-bonheur",
	"Trouver le gnome caché et le tapoter 5 fois": "Trouver le chat porte-bonheur caché et le tapoter 5 fois",
	# Boutique
	"Vache en plus": "Poule en plus", "Une vache de plus dans l'enclos": "Une poule de plus dans le poulailler",
	"Coin à champignons": "Coin à shiitakés", "4 touffes de champignons en plus": "4 touffes de shiitakés en plus",
	# Postes
	"MOULIN\nAUTO": "PILON\nAUTO", "MOULIN": "PILON À RIZ", "FOUR": "CUISEUR\nÀ RIZ", "FROMAGERIE": "TOFUTERIE",
	"FRITEUSE": "TRANCHEUSE", "FRITERIE": "TEMPURA", "LA FORÊT": "LES BAMBOUS", "FORÊT": "BAMBOUS",
	"LE LAC": "L'ÉTANG", "\nLAC": "\nÉTANG", "CHAMP DE\nPATATES": "PATATES\nDOUCES", "ÉLEVEUR": "FERMIER",
	"CHAMPIS": "SHIITAKÉS", "CHAMPIGNONS": "SHIITAKÉS", "FROMAGE": "TOFU",
	# Phrases
	"L'éleveur remplit une cagette de steaks !": "Le fermier remplit une cagette de poulet !",
	"Deux fois plus de champignons !": "Deux fois plus de shiitakés !",
	"Fromagerie 2x plus rapide !": "Tofuterie 2x plus rapide !",
	"Champ de patates !": "Patates douces !",
	"Ramasse d'abord tes steaks !": "Ramasse d'abord ton poulet !",
	"Ramasse d'abord les champignons !": "Ramasse d'abord les shiitakés !",
	"Pose un steak cru sur le grill": "Pose du poulet cru sur le grill",
	"Moulin automatique !": "Pilon automatique !",
	"Bon... un Classique alors !": "Bon... un Donburi Poulet alors !",
	"Il faut du blé !": "Il faut du riz !",
	"Farine": "Riz", "farine": "riz",
	# Ingrédients
	"steaks crus": "poulets crus", "steak cru": "poulet cru", "Steak": "Poulet", "steaks": "yakitoris", "steak": "yakitori",
	"Pain": "Riz", "pains": "bols de riz", "pain": "bol de riz",
	"Salade": "Chou", "salades": "choux", "salade": "chou",
	"Tomate": "Radis", "tomates": "radis", "tomate": "radis",
	"Champignons": "Shiitakés", "Champi": "Shiitaké", "champignons": "shiitakés", "champignon": "shiitaké",
	"gros champignons rouges": "gros shiitakés", "Gros champignons": "Gros shiitakés",
	"Fromagerie": "Tofuterie", "fromagerie": "tofuterie", "Fromage": "Tofu", "fromages": "tofus", "fromage": "tofu",
	"Poisson": "Sashimi",
	"Frites": "Tempura", "cornets de frites": "assiettes de tempura", "frites": "tempuras",
	"patates": "patates douces", "patate": "patate douce",
	"un burger": "un ramen", "burgers": "ramens", "burger": "ramen", "Burger": "Ramen",
	"Tapoter 100 fois les vaches": "Tapoter 100 fois les poules", "Tapoter %d fois les vaches": "Tapoter %d fois les poules", "vaches": "poules",
	"la campagne": "le Japon", "La Campagne": "Le Japon",
}


## ------------------------------------------------------------ Monde 6 : LA VILLE (pizza truck)
const CITY_FULL := {
	"Tape 2 fois une vache pour obtenir un steak": "Tape 2 fois un cochon pour obtenir du jambon",
	"Pose le steak cru sur le grill": "Pose le jambon cru sur le grill",
	"Tape le grill pour retourner le steak": "Tape le grill pour retourner le jambon",
	"Ramasse le steak cuit": "Ramasse le jambon grillé",
	"Ramasse la farine et mets-la au four": "Ramasse la farine et mets-la au pétrin",
	"Pose pain + steak sous le barnum derrière le camion (PRÉPA)": "Pose pâte + jambon sous le barnum derrière le camion (PRÉPA)",
	"Tape une parcelle pour PLANTER, tape encore pour ARROSER.\nQuand c'est mûr, marche dessus pour cueillir.\n\nCoupe salades et tomates sur la PLANCHE (en cuisine), puis apporte-les au camion.": "Tape une parcelle pour PLANTER, tape encore pour ARROSER.\nQuand c'est mûr, marche dessus pour cueillir.\n\nCisèle le basilic et coupe les tomates sur la PLANCHE (en cuisine), puis apporte-les au camion.",
	"Des frites !": "Des potatoes !",
	"Plante des patates au fond du potager.\nPose-les sur la PLANCHE collée à la FRITERIE, à côté du barnum : une fois coupées, elles glissent dans la machine.\n\nAchète ensuite le Menu Frites sur l'affiche MENU du camion.": "Plante des patates au fond du potager.\nApporte-les au poste POTATOES, à côté du barnum derrière le camion.\n\nAchète ensuite le Menu Potatoes sur l'affiche MENU du camion.",
	"La forêt est ouverte !": "Le parc est ouvert !",
	"Des champignons poussent dans la clairière.\nMarche sur les touffes brunes pour les cueillir, TAPE 3 fois les gros rouges.\nIls repoussent ! Coupe-les ensuite sur la planche : les clients veulent du Forestier !": "Des champignons poussent sous les arbres du parc.\nMarche sur les touffes brunes pour les cueillir, TAPE 3 fois les gros rouges.\nIls repoussent ! Coupe-les ensuite sur la planche : les clients veulent de la Forestière !",
	"Le lac est ouvert !": "Le canal est ouvert !",
	"Va au bout du ponton et tape pour lancer ta ligne.\nQuand ça mord, TAPE vite !\nMets le poisson dans la friteuse pour le Fish Burger.": "Va au bout du ponton et tape pour lancer ta ligne.\nQuand ça mord, TAPE vite !\nLa saumurière en fait des anchois pour la Napolitaine.",
	"RESTE APPUYÉ sur une chèvre pour remplir la jauge et obtenir une brique de lait.\nLa fromagerie la transforme en fromage.": "RESTE APPUYÉ sur une chèvre pour remplir la jauge et obtenir une brique de lait.\nLa fromagerie la transforme en mozzarella.",
	"Campagne terminée !": "Ville terminée !",
}

const CITY_WORDS := {
	# Recettes
	"Classique": "Pizza Jambon", "Burger Jardin": "Pizza Basilic", "Burger Tomate": "Margherita",
	"Menu Frites": "Menu Potatoes", "Le Forestier": "La Forestière", "Cheeseburger": "Pizza Mozza",
	"Le Montagnard": "Quatre Saisons", "Fish Burger": "Napolitaine", "Le Grand Chef": "La Grande Pizza",
	# Succès
	"Main verte": "Main verte", "Patate chaude": "Potatoes party", "Petit fromager": "Roi de la mozza",
	"Pêcheur du dimanche": "Pêcheur du canal", "Ami des vaches": "Ami des cochons", "Burger star": "Pizza star",
	"Magnat du burger": "Magnat de la pizza", "Gnome farceur": "Gnome italien", "Coin coin !": "Rou rou !",
	"Faire copain avec le canard du lac": "Faire copain avec le pigeon du canal",
	# Boutique
	"Vache en plus": "Cochon en plus", "Une vache de plus dans l'enclos": "Un cochon de plus dans l'enclos",
	# Postes
	"FROMAGERIE": "FROMAGERIE", "FOUR": "PÉTRIN", "FRITEUSE": "SAUMURIÈRE", "FRITERIE": "POTATOES", "LA FORÊT": "LE PARC", "FORÊT": "PARC",
	"LE LAC": "LE CANAL", "\nLAC": "\nCANAL", "FROMAGE": "MOZZA",
	# Phrases
	"L'éleveur remplit une cagette de steaks !": "L'éleveur remplit une cagette de jambon !",
	"Ramasse d'abord tes steaks !": "Ramasse d'abord ton jambon !",
	"Pose un steak cru sur le grill": "Pose du jambon cru sur le grill",
	"Bon... un Classique alors !": "Bon... une Pizza Jambon alors !",
	# Ingrédients
	"steaks crus": "jambons crus", "steak cru": "jambon cru", "Steak": "Jambon", "steaks": "jambons", "steak": "jambon",
	"Pain": "Pâte", "pains": "pâtes à pizza", "pain": "pâte à pizza",
	"Salade": "Basilic", "salades": "basilics", "salade": "basilic",
	"Fromagerie": "Fromagerie", "fromagerie": "fromagerie", "Fromage": "Mozza", "fromages": "mozzarellas", "fromage": "mozzarella",
	"sur un Classique": "sur une Pizza Jambon",
	"Poisson": "Anchois", "poissons": "anchois", "poisson": "anchois",
	"Frites": "Potatoes", "cornets de frites": "barquettes de potatoes", "frites": "potatoes",
	"un burger": "une pizza", "burgers": "pizzas", "burger": "pizza", "Burger": "Pizza",
	"Tapoter 100 fois les vaches": "Tapoter 100 fois les cochons", "Tapoter %d fois les vaches": "Tapoter %d fois les cochons", "vaches": "cochons",
	"la campagne": "la ville", "La Campagne": "La Ville",
}


static var _cache := {}
static var _cache_world := ""
static var _keys := {}


static func beach() -> bool:
	return Game.world == "beach"


static func desert() -> bool:
	return Game.world == "desert"


static func arctic() -> bool:
	return Game.world == "arctic"


static func japan() -> bool:
	return Game.world == "japan"


static func city() -> bool:
	return Game.world == "city"


## Bruit quand on tape l'« animal » de départ.
static func animal_sound() -> String:
	if beach():
		return "palm"       # le cocotier qu'on secoue
	if desert():
		return "cluck"
	if arctic():
		return "jingle"
	if japan():
		return "cluck"
	if city():
		return "oink"
	return "moo"


## Bruit des animaux qu'on trait : chèvres, ou vaches à la plage.
static func milk_sound() -> String:
	return "moo" if beach() else "bleat"


## Exemple joué par la barre « Environnement » des réglages.
static func env_sound() -> String:
	return "wave" if beach() else animal_sound()


## Bruit du poste de cuisson quand on le tape (grill, shaker, sorbetière...).
## Bruit de la friteuse à poisson (confiserie, biscuiterie, trancheuse, saumurière...).
static func fryer_sound() -> String:
	if beach():
		return "candy"
	if city():
		return "bubble"
	if arctic():
		return "crackle"
	if japan():
		return ""
	return "fry"


## Bruit de la friterie (frites, mixeur, chocolatier, tempura, potatoes...).
static func friterie_sound() -> String:
	if beach():
		return "blender"
	if arctic():
		return "bubble"
	return "fry"


## Bruit de fond du grill pendant la cuisson (le shaker et la sorbetière n'en ont pas).
static func grill_loop() -> String:
	if beach() or arctic():
		return ""
	return "grillwork"


static func grill_sound() -> String:
	if beach():
		return "shake"
	if arctic():
		return "crank"
	return "flip"


## Traduit un texte pour le monde courant (la campagne garde ses textes).
## Texte affiché : version du monde + espace insécable avant « $ » (jamais « 60 » et « $ » sur 2 lignes).
static func t(s: String) -> String:
	return _t(s).replace(" $", "\u00a0$")


## Mots entiers seulement : « blé » ne doit pas être remplacé à l'intérieur de « doublés ».
static func _whole(s: String, i: int, key: String) -> bool:
	var e := i + key.length()
	return not (i > 0 and _letter(s[i - 1]) and _letter(key[0])) and not (e < s.length() and _letter(s[e]) and _letter(key[-1]))


static func _letter(c: String) -> bool:
	return c.to_lower() != c.to_upper()


static func _t(s: String) -> String:
	var w: String = Game.world
	if w == "country" or s == "":
		return s
	if _cache_world != w:
		_cache.clear()
		_cache_world = w
	if _cache.has(s):
		return _cache[s]
	var full: Dictionary = {"beach": BEACH_FULL, "desert": DESERT_FULL, "arctic": ARCTIC_FULL, "japan": JAPAN_FULL, "city": CITY_FULL}.get(w, {})
	var words: Dictionary = {"beach": BEACH_WORDS, "desert": DESERT_WORDS, "arctic": ARCTIC_WORDS, "japan": JAPAN_WORDS, "city": CITY_WORDS}.get(w, {})
	var out: String
	if full.has(s):
		out = full[s]
	else:
		if not _keys.has(w):
			var ks: Array = words.keys()
			ks.sort_custom(func(a: String, b: String) -> bool: return a.length() > b.length())
			_keys[w] = ks
		var keys: Array = _keys[w]
		out = ""
		var i := 0
		while i < s.length():
			var hit := false
			for k in keys:
				var key: String = k
				if s.substr(i, key.length()) == key and _whole(s, i, key):
					out += words[key]
					i += key.length()
					hit = true
					break
			if not hit:
				out += s[i]
				i += 1
	if _cache.size() > 2000:
		_cache.clear()
	_cache[s] = out
	return out
