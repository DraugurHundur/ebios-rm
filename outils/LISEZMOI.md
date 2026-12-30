# Outils de construction

| Commande | Effet |
| --- | --- |
| `outils/tout.sh` | Reconstruit l'image, lance les tests, fait les captures |
| `outils/preparer.sh` | Télécharge Pharo, vérifie les empreintes, charge le code de `src` |
| `outils/tester.sh` | Lance les tests ; résultats JUnit dans `build/tests` |
| `outils/tester-windows.sh` | Sous Windows, dans Git Bash : charge le code par Metacello dans une image neuve et lance tous les tests. Sert au pipeline GitHub (J59) |
| `outils/verifier-dependances.py inventaire\|versions\|failles` | Bibliothèques livrées (J59) : les paquets contiennent exactement ce que dit `dependances.json` (appelé par `paquet.sh`) ; versions en retard ; failles connues pas encore triées, d'après NVD et OSV |
| `outils/tester-bibliotheques.sh` | Teste les bibliothèques de Pharo ; à lancer quand une version change |
| `outils/essai-coupure.sh [nombre] [programme\|courant]` | Coupe pendant l'enregistrement et vérifie que l'étude se rouvre ; `courant` demande sudo |
| `outils/capturer.sh <Classe> <fichier.png> [LxH]` | Ouvre un présentateur Spec sous écran virtuel et le capture |
| `outils/paquet.sh [Classe]` | Fabrique les paquets de l'application fermée, Linux (`.tar.gz`) et Windows (`.zip`), dans `build/paquets` |
| `outils/essai-format.sh` | Ouvre les études de référence de `outils/references`, une par schéma, et vérifie que rien n'est perdu (J58) |
| `python3 -I outils/extraire-attack.py <fichier.json>` | Tire d'un fichier STIX d'ATT&CK, téléchargé à part, les numéros, noms et tactiques fournis avec l'application (J76) |
| `outils/identite-windows.py` | Appelé par `paquet.sh` : met dans le programme Windows l'icône et le nom de l'application, à la place de ceux de Pharo (J58) |
| `outils/essai-guide.sh` | Suit le chapitre 3 du guide d'utilisation dans le paquet Linux, puis compare l'étude obtenue à celle que le guide annonce (J57) ; avec `images`, renouvelle les images du guide |
| `outils/essai-metacello.sh` | Exécute les commandes du `README.md` dans une image Pharo 14 neuve : chargement par Metacello, ouverture, fermeture par la croix (J57) |
| `outils/essai-fenetre.sh` | Vérifie dans le paquet Linux que la taille et la place de la fenêtre sont reprises au lancement suivant, sans dépasser de l'écran (J56, W4) |
| `outils/essai-verrouillage.sh` | Vérifie dans le paquet Linux que la fenêtre recréée par Pharo, comme au déverrouillage de Windows, garde ses réglages et la question à la fermeture (W4) |
| `outils/verifier-conformite.sh` | Vérifie que `docs/conformite.md` (J55) cite les 91 exigences, et que chaque test ou script cité existe |
| `outils/essai-paquet.sh` | Essaie le paquet Linux sous écran virtuel : aucun outil de Pharo atteignable, rapport complet de l'exemple écrit au clavier (J54), erreurs journalisées, fermeture sans modifier l'image |
| `outils/exemple.sh [fichier]` | Écrit l'exemple biotech du guide (atelier 1) dans un fichier `.ebiosrm`, par défaut `build/exemples/biotech-atelier1.ebiosrm` : pour les essais sous Windows et les démonstrations |
| `outils/recette-atelier1.sh` | Recette de l'atelier 1 (J29) : saisit au clavier l'exemple biotech du guide dans le paquet Linux, sous écran virtuel ; exporte les quatre pages, importe des exigences, enregistre, puis compare l'étude à `EbiosRMExempleBiotech` (aucun écart admis). Environ 5 minutes ; `PAS=1` photographie chaque ligne du socle. Résultats dans `build/recette` |
| `outils/recette-atelier2.sh` | Recette de l'atelier 2 (J33) : ouvre l'atelier 1 de l'exemple biotech (écrit par le code) dans le paquet Linux, sous écran virtuel ; saisit au clavier les sources, les couples, leur évaluation, les priorités et les motifs, coche le rapprochement ; enregistre, compare les ateliers 1 et 2 à `EbiosRMExempleBiotech atelier2` (aucun écart admis), exporte les trois pages. Environ 4 minutes ; `PAS=1` photographie chaque ligne. Résultats dans `build/recette2` |
| `outils/recette-atelier3.sh` | Recette de l'atelier 3 (J40) : ouvre les ateliers 1 et 2 de l'exemple biotech (écrits par le code) dans le paquet Linux, sous écran virtuel ; saisit au clavier les parties prenantes et leur cotation, coche les critiques, saisit les scénarios, les chemins et leurs événements, les mesures et les niveaux cibles ; enregistre, compare les ateliers 1 à 3 à `EbiosRMExempleBiotech atelier3c` (aucun écart admis), exporte les trois pages. Environ 4 minutes ; `PAS=1` photographie chaque ligne, `ARRET=3a` ou `3b` arrête après l'activité. Résultats dans `build/recette3` |
| `outils/recette-atelier4.sh` | Recette de l'atelier 4 (J48) : ouvre les ateliers 1 à 3 de l'exemple biotech (écrits par le code) dans le paquet Linux, sous écran virtuel ; saisit au clavier les biens supports ajoutés, les scénarios opérationnels, les actions et leurs liens, les modes opératoires, les cotes de la méthode avancée puis les vraisemblances de la méthode expresse ; enregistre, compare les ateliers 1 à 4 à `EbiosRMExempleBiotech atelier4` (aucun écart admis), exporte les deux pages. Environ 5 minutes ; `PAS=1` photographie chaque ligne, `ARRET=1b`, `4a` ou `4b` arrête après cette partie. Résultats dans `build/recette4` |
| `outils/recette-atelier5.sh` | Recette de l'atelier 5 (J53) : ouvre les ateliers 1 à 4 de l'exemple biotech (écrits par le code) dans le paquet Linux, sous écran virtuel ; crée les risques et les renomme, saisit au clavier le plan de traitement, réévalue les risques (un par glisser sur la matrice), remplit la fiche de R3 et insère la trame du cadre de suivi ; enregistre, compare les ateliers 1 à 5 à `EbiosRMExempleBiotech atelier5` (aucun écart admis), exporte les quatre pages. Environ 5 minutes ; `PAS=1` photographie chaque ligne, `ARRET=5a`, `5b`, `5c` ou `5d` arrête après l'activité. Résultats dans `build/recette5` |
| `outils/recette-robot.sh` | Recette du robot et des imports (J73), dans le paquet Linux, à la souris : copier une demande, reprendre une réponse, écarter, annuler, valider, importer plusieurs tableaux, écrire une base. Aucun robot n'est appelé |
| `outils/recette-complements.sh` | Recette des nouveautés de la 1.2 (J78), dans le paquet Linux : événement écarté, référentiel fourni, technique ATT&CK, étapes du plan, rapport |
| `outils/essai-reprise.sh [nombre]` | Tue Pharo (kill -9) pendant qu'une étude change, puis vérifie que la dernière sauvegarde automatique est proposée et reprise à l'identique |
| `outils/mesurer-tableau.sh [LxH]` | Mesure le tableau de 1 000 lignes sous écran virtuel (défilement, recherche, critère, tri) ; `PPP=120` pour 125 %, `RAPIDE=1` pour l'affichage rapide ; rapport dans `build/mesures` |
| `outils/mcp.sh construire\|demarrer\|arreter\|etat` | Image Pharo avec le serveur MCP (Evref-BL/MCP), pour que Claude travaille dans une image vivante |

Les essais du paquet partagent `outils/ecran-paquet.sh` (écran virtuel, lancement, sonde, clics et touches). Les variables de `capturer.sh` (échelle d'écran, thème, parcours au clavier et à la souris) sont décrites en tête du script ; les parcours sont dans `outils/scenarios`.

Paquets Debian nécessaires : `curl unzip xvfb openbox xdotool imagemagick x11-utils x11-xkb-utils x11-xserver-utils pandoc`.
Tout le résultat va dans `build/`, qui peut être supprimé sans perte.

## Serveur MCP (développement)

`outils/mcp.sh construire` copie l'image de développement dans `build/mcp/` et y charge le serveur MCP, version figée dans `versions.env`. `outils/mcp.sh demarrer` le lance en tâche de fond sur `http://127.0.0.1:4000/mcp`, déclaré à Claude Code dans `.mcp.json` sous le nom `pharo`. Claude Code ne voit ses outils qu'au démarrage d'une session : démarrer le serveur avant.

- Le dépôt reste la seule référence. Le code mis au point dans l'image est recopié dans `src` puis vérifié par `outils/tout.sh` ; l'image se reconstruit à volonté.
- Le serveur n'écoute que sur la machine locale et refuse les requêtes d'une autre origine, mais tout programme local peut lui faire exécuter du code : l'arrêter (`outils/mcp.sh arreter`) en fin de travail.
