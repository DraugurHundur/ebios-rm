"
I test the knowledge base of a new study: the one of the application, one read from a file, the wrong files.
"
Class {
	#name : 'EbiosRMBaseConnaissancesTest',
	#superclass : 'TestCase',
	#instVars : [
		'fichier'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'private' }
EbiosRMBaseConnaissancesTest >> ecrire: aString [

	fichier ensureDelete.
	fichier writeStreamDo: [ :flux | flux nextPutAll: aString ]
]

{ #category : 'private' }
EbiosRMBaseConnaissancesTest >> refus: aString [
	"Answer the message for a file whose sections are aString."

	self ecrire: '{"format":"base-ebios-rm","version":1,' , aString , '}'.
	^ [
	  EbiosRMBaseConnaissances lire: fichier.
	  'accepté' ]
		  on: EbiosRMFichierIllisible
		  do: [ :e | e messageText ]
]

{ #category : 'running' }
EbiosRMBaseConnaissancesTest >> setUp [

	super setUp.
	fichier := (FileLocator temp / ('ebiosrm-base-' , UUID new asString36 , '.json')) asFileReference
]

{ #category : 'running' }
EbiosRMBaseConnaissancesTest >> tearDown [

	fichier ensureDelete.
	super tearDown
]

{ #category : 'tests' }
EbiosRMBaseConnaissancesTest >> testBaseFournie [
	"Complete, and written as a file must be."

	| base etude |
	base := EbiosRMBaseConnaissances fournie.
	self assert: base probleme isNil.
	etude := EbiosRMEtude nouvelle.
	self assert: (etude categoriesActions allSatisfy: [ :c | c phase notNil and: [ (etude actionsDe: c) notEmpty ] ]).
	self assert: (etude actionsElementaires allSatisfy: [ :a | a categorie notNil and: [ a description notEmpty ] ]).
	self assert: (etude elementsCotation allSatisfy: [ :e | e categories notEmpty and: [ e theme notEmpty ] ]).
	self assert: ((etude criteresDangerosite , etude grillesCotation) allSatisfy: [ :g | g niveaux size = 4 ]).
	self assert: (etude ajouterBase: base) equals: 0
]

{ #category : 'tests' }
EbiosRMBaseConnaissancesTest >> testFichier [
	"The sections of the file; those that it has not are those of the application, and so is a missing criterion."

	| base etude |
	self ecrire: '{"format":"base-ebios-rm","version":1,"nom":"Métier","source":"Essai",
"phases":[{"libelle":"Préparer"},{"libelle":"Agir","description":"é"}],
"categoriesActions":[{"libelle":"Repérage","phase":"PREPARER"},{"libelle":"Perdue","phase":"Absente"}],
"actions":[{"libelle":"Visite","categorie":"reperage","description":"Sur place"}],
"criteres":[{"code":"confiance","nom":"Loyauté","prefixe":"L","niveaux":[{"libelle":"1"},{"libelle":"2","description":"Bonne"}]}],
"elementsCotation":[]}'.
	base := EbiosRMBaseConnaissances lire: fichier.
	self assert: base nom equals: 'Métier'.
	etude := EbiosRMEtude nouvelleAvec: base.
	self assert: (etude phasesAttaque collect: [ :p | p libelle ]) asArray equals: #( 'Préparer' 'Agir' ).
	self assert: etude categoriesActions first phase identicalTo: etude phasesAttaque first.
	self assert: etude categoriesActions second phase isNil.
	self assert: etude actionsElementaires first categorie identicalTo: etude categoriesActions first.
	self assert: etude actionsElementaires first reference equals: 'AE1'.
	self assert: etude elementsCotation isEmpty.
	self assert: etude categoriesSources size equals: 7.
	self assert: (etude criteresDangerosite collect: [ :c | c nom ]) asArray equals: #( 'Dépendance' 'Pénétration' 'Maturité cyber' 'Loyauté' ).
	self assert: (etude critereDangerosite: 'confiance') niveaux size equals: 2.
	self assert: (EbiosRMControleLiens de: etude) estCorrect
]

{ #category : 'tests' }
EbiosRMBaseConnaissancesTest >> testFichiersRefuses [

	self assert: (self refus: '"phases":[]') equals: 'accepté'.
	self assert: ((self refus: '"phases":3') includesSubstring: '« phases », liste attendue').
	self assert: ((self refus: '"phases":[{"libelle":"A"},{"description":"B"}]') includesSubstring: '« phases », élément 2 : « libelle » manque').
	self assert: ((self refus: '"actions":[{"libelle":"A","categorie":4}]') includesSubstring: '« categorie » est un texte').
	self assert: ((self refus: '"actions":["A"]') includesSubstring: 'objet attendu').
	self assert: ((self refus: '"grilles":[{"code":"probabilite","nom":"P","prefixe":"Pr","niveaux":[]}]') includesSubstring: 'deux niveaux ou plus').
	self assert: ((self refus: '"grilles":[{"code":"probabilite","nom":"P","prefixe":"Pr","niveaux":[{"libelle":"a","seuil":"b"},{"libelle":"c"}]}]') includesSubstring: 'seuil').
	self assert: ((self refus: '"elementsCotation":[{"libelle":"A","categories":"B"}]') includesSubstring: 'liste de noms').
	self assert: ((self refus: '"categoriesPartiesPrenantes":[{"libelle":"A","nature":"Autre"}]') includesSubstring: 'Externe ou Interne').
	self assert: ((self refus: '"nom":4') includesSubstring: 'sont des textes').
	self assert: ((self refus: '"phases":[') includesSubstring: 'JSON').
	self ecrire: '{"format":"etude-ebios-rm","version":1}'.
	self should: [ EbiosRMBaseConnaissances lire: fichier ] raise: EbiosRMFichierIllisible.
	fichier ensureDelete.
	self should: [ EbiosRMBaseConnaissances lire: fichier ] raise: EbiosRMFichierIllisible
]

{ #category : 'tests' }
EbiosRMBaseConnaissancesTest >> testFusion [
	"By name, without the criteria nor the grids: the ratings already made keep their meaning."

	| etude niveau |
	etude := EbiosRMExempleBiotech atelier4b.
	niveau := (etude critereDangerosite: 'confiance') niveau: 1.
	self ecrire: '{"format":"base-ebios-rm","version":1,"nom":"Métier",
"categoriesSources":[{"libelle":"ACTIVISTE"},{"libelle":"Saboteur"}],"categoriesObjectifs":[],"categoriesPartiesPrenantes":[],
"phases":[],"categoriesActions":[],"actions":[{"libelle":"Visite","categorie":"Intrusion sur place"}],"elementsCotation":[{"libelle":"Gardien","categories":["Intrusion sur place"]}],
"criteres":[{"code":"confiance","nom":"Loyauté","prefixe":"L","niveaux":[{"libelle":"1"},{"libelle":"2"}]}]}'.
	etude journal executer: 'Fusion' pendant: [ self assert: (etude ajouterBase: (EbiosRMBaseConnaissances lire: fichier)) equals: 3 ].
	self assert: etude categoriesSources last libelle equals: 'Saboteur'.
	self assert: etude elementsCotation last categories size equals: 1.
	self assert: ((etude critereDangerosite: 'confiance') niveau: 1) identicalTo: niveau.
	self assert: (EbiosRMControleLiens de: etude) estCorrect.
	etude journal annuler.
	self assert: etude categoriesSources size equals: 7
]

{ #category : 'tests' }
EbiosRMBaseConnaissancesTest >> testEcrireDepuisUneEtude [
	"A new study made with the base written has the same lists, criteria and grids (J72)."

	| etude autre base |
	etude := EbiosRMExempleBiotech atelier4b.
	etude executer: 'Adapter' pendant: [
		etude phasesAttaque: etude phasesAttaque reversed.
		etude categoriesSources first libelle: 'Guillemets " et \ é'; description: 'Deux' , String lf , 'lignes'.
		etude actionsElementaires first phase: etude phasesAttaque first.
		etude categoriesActions last phase: nil.
		etude ajouter: (EbiosRMActionElementaire libelle: 'Sans catégorie' categorie: nil) dans: #actionsElementaires.
		(etude critereDangerosite: 'confiance') nom: 'Loyauté'.
		(etude grilleCotation: 'probabilite') ajouterNiveau: 'Certaine'.
		((etude grilleCotation: 'probabilite') niveau: 2) seuil: 12.5 ].
	base := EbiosRMBaseConnaissances deEtude: etude nom: 'Santé'.
	base ecrireDans: fichier.
	self deny: (fichier contents includesSubstring: etude nom).
	autre := EbiosRMEtude nouvelleAvec: (EbiosRMBaseConnaissances lire: fichier).
	self assert: (EbiosRMBaseConnaissances deEtude: autre nom: 'Santé') texteJson equals: base texteJson.
	self assert: autre actionsElementaires first phasePropre identicalTo: autre phasesAttaque first.
	self assert: autre categoriesSources first description equals: 'Deux' , String lf , 'lignes'.
	self assert: (autre grilleCotation: 'probabilite') niveaux size equals: 5.
	self assert: ((autre grilleCotation: 'probabilite') niveau: 2) seuil equals: 12.5.
	self assert: (EbiosRMControleLiens de: autre) estCorrect.
	"A study may have no list at all: its base has none either."
	etude executer: 'Vider' pendant: [ etude elementsCotation copy do: [ :e | etude retirer: e de: #elementsCotation ] ].
	self assert: ((EbiosRMBaseConnaissances deEtude: etude nom: 'Santé') section: 'elementsCotation') isEmpty
]
