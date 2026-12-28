"
I am the J11 prototype: a test deliverable written in the three formats of decision D7. The HTML report holds a formatted text, the three kinds of maps as PNG images and two tables; two CSV files hold the tables.

`EbiosRMRapportEssai ecrireDans: aDirectory` writes `rapport.html`, `actions.csv` and `mesures.csv`.
"
Class {
	#name : 'EbiosRMRapportEssai',
	#superclass : 'Object',
	#category : 'EbiosRM-Prototypes',
	#package : 'EbiosRM-Prototypes'
}

{ #category : 'examples' }
EbiosRMRapportEssai class >> actions [
	"Answer the rows of the actions of the example of method sheet 8, indices computed."

	| graphe |
	graphe := EbiosRMExemplesGraphe fiche8.
	graphe cumuler.
	^ (graphe ordreTopologique select: [ :n | n estAction ]) collect: [ :n |
		  {
			  n libelle.
			  (graphe phases at: n phase).
			  n probabilite.
			  n difficulte.
			  n probabiliteCumulee.
			  n difficulteCumulee } ]
]

{ #category : 'examples' }
EbiosRMRapportEssai class >> entetesActions [

	^ #( 'Action élémentaire' 'Phase' 'Pr' 'Diff' 'Pr cumulée' 'Diff cumulée' )
]

{ #category : 'examples' }
EbiosRMRapportEssai class >> entetesMesures [

	^ #( 'Mesure' 'Description' 'Coût (k€)' 'Échéance (mois)' 'Réalisée' )
]

{ #category : 'writing' }
EbiosRMRapportEssai class >> ecrireDans: aDirectory [
	"Write the report and the two tables in aDirectory, created if needed."

	aDirectory ensureCreateDirectory.
	(self rapport) ecrireDans: aDirectory / 'rapport.html'.
	EbiosRMExportCsv ecrire: { self entetesActions } , self actions dans: aDirectory / 'actions.csv'.
	EbiosRMExportCsv
		ecrire: { self entetesMesures } , (self mesures collect: [ :ligne | ligne collect: [ :v | (v isKindOf: Association) ifTrue: [ EbiosRMTexteEnrichi texteBrutDe: v value ] ifFalse: [ v ] ] ])
		dans: aDirectory / 'mesures.csv'
]

{ #category : 'examples' }
EbiosRMRapportEssai class >> mesures [
	"Rows whose texts try the CSV: semicolons, quotes, line breaks, a leading equal sign, a list, decimals."

	^ {
		  { 'M1 – Chiffrement des postes nomades'. (#texte -> 'Chiffrer les disques ; **clé** sous séquestre'). 12.5. 3. true }.
		  { 'M2 – Sensibilisation'. (#texte -> (String lf join: #( '- hameçonnage' '- « fraude au président »' ))). 4. 6. false }.
		  { '=1+1 (texte, pas une formule)'. (#texte -> 'Un texte entre "guillemets"'). 0.75. nil. false }.
		  { 'M4 – Cloisonnement R&D'. (#texte -> '_Réseau_ dédié, voir [guide](https://cyber.gouv.fr/)'). 30. 12. false } }
]

{ #category : 'examples' }
EbiosRMRapportEssai class >> rapport [

	| export |
	export := EbiosRMExportHtml titre: 'Rapport d''essai des exports' mention: 'Diffusion restreinte' version: '1.0'.
	export ajouterTitre: '1. Périmètre'.
	export ajouterTexte: EbiosRMEcranTexte exemple.
	export ajouterTitre: '2. Cartographie de la menace'.
	export
		ajouterImage: ((EbiosRMRadarDessin radar: EbiosRMExemplesRadar dangerositeInitiale) pngLargeur: 1360)
		largeur: 680
		legende: 'Radar de dangerosité des parties prenantes (exemple du guide, atelier 3)'.
	export ajouterTitre: '3. Scénario opérationnel'.
	export
		ajouterImagePaysage: ((EbiosRMGrapheDessin graphe: EbiosRMExemplesGraphe fiche8) pngLargeur: 3000)
		legende: 'Graphe d''attaque de la fiche méthode 8'.
	export ajouterTableau: self entetesActions lignes: self actions.
	export ajouterTitre: '4. Cartographie du risque'.
	export
		ajouterImage: ((EbiosRMMatriceDessin matrice: EbiosRMMatriceDessinTest guide) pngLargeur: 1200)
		largeur: 600
		legende: 'Matrice des risques initiaux (exemple du guide, atelier 5)'.
	export ajouterTitre: '5. Mesures'.
	export ajouterTableau: self entetesMesures lignes: self mesures.
	^ export
]
