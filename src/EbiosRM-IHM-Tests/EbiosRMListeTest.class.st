"
I test the table with its filters (J21), on its real widgets but without opening a window.
"
Class {
	#name : 'EbiosRMListeTest',
	#superclass : 'TestCase',
	#instVars : [
		'liste',
		'lignes',
		'intitule',
		'valeur',
		'gravite',
		'acceptes',
		'supprimes',
		'widget'
	],
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'private' }
EbiosRMListeTest >> appuyerSur: uneTouche [

	| evenement |
	evenement := KeyboardEvent new
		             setType: #keyDown
		             buttons: 0
		             position: 0 @ 0
		             keyValue: 127
		             charCode: 127
		             hand: self currentHand
		             stamp: Time millisecondClockValue.
	evenement key: uneTouche.
	KMBuffer uniqueInstance clearBuffer.
	^ widget keyDown: evenement
]

{ #category : 'private' }
EbiosRMListeTest >> celluleDe: uneColonne ligne: unIndex [

	^ widget dataSource cellColumn: (widget columns detect: [ :c | c id = uneColonne title ]) row: unIndex
]

{ #category : 'running' }
EbiosRMListeTest >> setUp [

	super setUp.
	acceptes := OrderedCollection new.
	lignes := (1 to: 1000) collect: [ :i |
		          OrderedCollection withAll: {
				          ((#( 'Fuite des informations' 'Perte de la traçabilité' 'Interruption de la production' ) atWrap: i) , ' ' , i printString).
				          (#( 'Recherche' 'Études cliniques' 'Fabrication' 'Traçabilité' ) atWrap: i).
				          (i \\ 4 + 1) } ].
	liste := EbiosRMListe new.
	intitule := (EbiosRMColonne title: 'Événement redouté' evaluated: #first)
		            beEditable;
		            regle: EbiosRMRegleSaisie texte obligatoire;
		            onAcceptEdition: [ :ligne :texte |
			            acceptes add: texte.
			            ligne at: 1 put: texte ];
		            yourself.
	valeur := EbiosRMColonne title: 'Valeur métier' evaluated: #second.
	gravite := (EbiosRMColonne title: 'Gravité' evaluated: #third)
		           formatted: #printString;
		           beEditable;
		           regle: (EbiosRMRegleSaisie entierDe: 1 a: 4) obligatoire;
		           onAcceptEdition: [ :ligne :g |
			           acceptes add: g.
			           ligne at: 3 put: g ];
		           yourself.
	liste ajouterColonne: intitule.
	liste ajouterColonne: valeur filtrable: true.
	liste ajouterColonne: gravite filtrable: true.
	liste elements: lignes.
	liste whenSupprimerDo: [ :desLignes | supprimes := desLignes ].
	widget := liste tableau build.
	widget bounds: (0 @ 0 extent: 800 @ 400)
]

{ #category : 'tests' }
EbiosRMListeTest >> testColonneMasquee [
	"A hidden column leaves the table and the search; the last visible one stays."

	liste recherche text: 'recherche'.
	self assert: liste tableau items size equals: 250.
	liste basculer: valeur.
	self assert: liste tableau columns size equals: 2.
	self assert: liste tableau items isEmpty.
	liste basculer: intitule.
	liste basculer: gravite.
	self assert: liste tableau columns size equals: 1.
	liste basculer: valeur.
	self assert: liste tableau columns size equals: 2
]

{ #category : 'tests' }
EbiosRMListeTest >> testCompteurEtEffacer [

	self assert: liste compteur label equals: '1' , (String with: (Character value: 16r202F)) , '000 lignes'.
	self deny: liste effacer isEnabled.
	liste recherche text: 'fuite 1'.
	self assert: liste compteur label equals: (liste tableau items size printString , ' sur 1' , (String with: (Character value: 16r202F)) , '000 lignes').
	self assert: liste effacer isEnabled.
	liste effacerFiltres.
	self assert: liste tableau items size equals: 1000.
	self assert: liste recherche text isEmpty.
	self deny: liste effacer isEnabled
]

{ #category : 'tests' }
EbiosRMListeTest >> testFiltreCombine [
	"The search and the criteria add up: every word, and the chosen value of each criterion."

	liste recherche text: 'FUITE'.
	self assert: liste tableau items size equals: 334.
	(liste critereDe: valeur) choisirLibelle: 'etudes'.
	self assert: (liste tableau items allSatisfy: [ :l | (l first beginsWith: 'Fuite') and: [ l second = 'Études cliniques' ] ]).
	(liste critereDe: gravite) choisirLibelle: '3'.
	self assert: (liste tableau items allSatisfy: [ :l | l third = 3 and: [ l second = 'Études cliniques' ] ]).
	self assert: liste tableau items size equals: (lignes count: [ :l | (l first beginsWith: 'Fuite') and: [ l second = 'Études cliniques' and: [ l third = 3 ] ] ]).
	(liste critereDe: valeur) choisirLibelle: ''.
	self assert: (liste critereDe: valeur) choix isNil.
	self assert: (liste tableau items allSatisfy: [ :l | l third = 3 and: [ l first beginsWith: 'Fuite' ] ]).
	self assert: liste tableau items size equals: (lignes count: [ :l | (l first beginsWith: 'Fuite') and: [ l third = 3 ] ])
]

{ #category : 'tests' }
EbiosRMListeTest >> testRafraichirGardeFiltreEtSelection [

	| choisie |
	liste recherche text: 'perte'.
	choisie := liste tableau items third.
	liste tableau selectItem: choisie.
	choisie at: 3 put: 4.
	lignes := lignes copyWithout: liste tableau items first.
	liste elements: lignes.
	self assert: liste tableau items size equals: 332.
	self assert: liste tableau selectedItem identicalTo: choisie.
	self assert: liste compteur label equals: '332 sur 999 lignes'
]

{ #category : 'tests' }
EbiosRMListeTest >> testSaisieRefuseeGardee [
	"A refused input stays in its cell, framed in red with the message, even when the cells are built again; a valid input or Escape removes it."

	| ligne cellule |
	ligne := liste tableau items first.
	gravite accepter: '7' pour: ligne dans: liste tableau.
	self assert: acceptes isEmpty.
	self assert: ligne third equals: 2.
	self assert: liste tableau aDesRefus.
	widget refresh.
	cellule := self celluleDe: gravite ligne: 1.
	self assert: (self texteDe: cellule) equals: '7'.
	self assert: cellule borderColor equals: EbiosRMChampTexte couleurErreur.
	self assert: (cellule balloonText asString copyReplaceAll: String cr with: ' ') equals: 'La valeur doit être comprise entre 1 et 4.'.
	gravite accepter: ' 3 ' pour: ligne dans: liste tableau.
	self assert: acceptes asArray equals: #( 3 ).
	self assert: ligne third equals: 3.
	self deny: liste tableau aDesRefus.
	intitule accepter: '' pour: ligne dans: liste tableau.
	self assert: (liste tableau refusDe: ligne colonne: intitule) equals: { ''. 'Ce champ est obligatoire.' }.
	liste tableau oublierRefusDe: ligne colonne: intitule.
	self deny: liste tableau aDesRefus
]

{ #category : 'tests' }
EbiosRMListeTest >> testEditionALaDemande [
	"Only the cell edited is a field; an empty editable cell shows the indication in grey; leaving the field keeps the input."

	| ligne |
	ligne := liste tableau items first.
	self assert: (self champDe: (self celluleDe: intitule ligne: 1)) isNil.
	self assert: (liste tableau editer: ligne colonne: intitule).
	self deny: (liste tableau editer: ligne colonne: valeur).
	self assert: (liste tableau estEnEdition: ligne colonne: intitule).
	self assert: (self champDe: (self celluleDe: intitule ligne: 1)) notNil.
	self assert: (self champDe: (self celluleDe: gravite ligne: 1)) isNil.
	self assert: (self champDe: (self celluleDe: intitule ligne: 2)) isNil.
	liste tableau quitter: '' pour: ligne colonne: intitule.
	self deny: (liste tableau estEnEdition: ligne colonne: intitule).
	self assert: (self texteDe: (self celluleDe: intitule ligne: 1)) equals: ''.
	self assert: (liste tableau refusDe: ligne colonne: intitule) notNil.
	liste tableau editer: ligne colonne: intitule.
	liste tableau annulerEditionDe: ligne colonne: intitule.
	self deny: liste tableau aDesRefus.
	ligne at: 1 put: ''.
	intitule indication: 'Événement à décrire'.
	widget refresh.
	self assert: (self texteDe: (self celluleDe: intitule ligne: 1)) equals: 'Événement à décrire'.
	liste tableau selectItem: ligne.
	self assert: liste tableau editerSelection.
	self assert: (liste tableau estEnEdition: ligne colonne: intitule).
	liste tableau quitter: 'Nouveau' pour: ligne colonne: intitule.
	self assert: ligne first equals: 'Nouveau'.
	self assert: acceptes asArray equals: #( 'Nouveau' )
]

{ #category : 'private' }
EbiosRMListeTest >> champDe: uneCellule [

	^ uneCellule allMorphs detect: [ :m | m isKindOf: RubAbstractTextArea ] ifNone: [ nil ]
]

{ #category : 'private' }
EbiosRMListeTest >> texteDe: uneCellule [

	^ String cr join: ((uneCellule allMorphs select: [ :m | m isKindOf: StringMorph ]) collect: [ :m | m contents asString ])
]

{ #category : 'tests' }
EbiosRMListeTest >> testSuppr [
	"Suppr asks to delete the selected rows; without selection, the key goes on."

	self deny: (self appuyerSur: KeyboardKey delete).
	self assert: supprimes isNil.
	liste tableau selectItems: (liste tableau items first: 2).
	self assert: (self appuyerSur: KeyboardKey delete).
	self assert: supprimes equals: (lignes first: 2)
]

{ #category : 'tests' }
EbiosRMListeTest >> testTriGardeApresFiltre [
	"Sorted by a click on a header, the table stays sorted when the filter changes."

	| sens |
	widget dataSource sortByColumn: (widget columns detect: [ :c | c id = 'Gravité' ]).
	liste recherche text: 'perte'.
	sens := liste tableau adapter widget dataSource elements collect: #third.
	self assert: sens equals: (sens asSortedCollection: [ :a :b | a <= b ]) asArray.
	self assert: sens size equals: 333.
	self assert: sens first equals: 1
]

{ #category : 'tests' }
EbiosRMListeTest >> testColonnesMasqueesParDefaut [
	"J33: columns hidden by default while the user has chosen nothing for the list; once shown again, they stay shown."

	| dossier autre |
	dossier := (FileLocator temp / ('ebiosrm-liste-' , UUID new asString36)) asFileReference.
	EbiosRMSysteme dossierDonnees: dossier.
	EbiosRMPreferences oublier.
	[
	liste cle: 'essai' masqueesParDefaut: #( 'Valeur métier' ).
	self deny: (liste colonnesVisibles includes: valeur).
	liste basculer: valeur.
	self assert: (liste colonnesVisibles includes: valeur).
	EbiosRMPreferences oublier.
	autre := EbiosRMListe new.
	autre ajouterColonne: (EbiosRMColonne title: 'Événement redouté' evaluated: #first).
	autre ajouterColonne: (EbiosRMColonne title: 'Valeur métier' evaluated: #second).
	autre cle: 'essai' masqueesParDefaut: #( 'Valeur métier' ).
	self assert: autre colonnesVisibles size equals: 2 ] ensure: [
		EbiosRMSysteme dossierDonnees: nil.
		EbiosRMPreferences oublier.
		dossier ensureDeleteAll ]
]

{ #category : 'tests' }
EbiosRMListeTest >> testColonnesMasqueesGardees [
	"J26: with a name, the hidden columns go to the preferences, and a new list of the same name hides them again."

	| dossier autre |
	dossier := (FileLocator temp / ('ebiosrm-liste-' , UUID new asString36)) asFileReference.
	EbiosRMSysteme dossierDonnees: dossier.
	EbiosRMPreferences oublier.
	[
	liste cle: 'essai'.
	liste basculer: valeur.
	self assert: (EbiosRMPreferences courantes colonnesMasqueesDe: 'essai') equals: #( 'Valeur métier' ).
	EbiosRMPreferences oublier.
	autre := EbiosRMListe new.
	autre ajouterColonne: (EbiosRMColonne title: 'Événement redouté' evaluated: #first).
	autre ajouterColonne: (EbiosRMColonne title: 'Valeur métier' evaluated: #second).
	autre cle: 'essai'.
	self assert: (autre colonnesVisibles collect: [ :each | each title ]) asArray equals: #( 'Événement redouté' ).
	autre basculer: autre colonnesVisibles first.
	self assert: autre colonnesVisibles size equals: 1.
	liste basculer: valeur.
	self assert: (EbiosRMPreferences courantes colonnesMasqueesDe: 'essai') isEmpty ] ensure: [
		EbiosRMSysteme dossierDonnees: nil.
		EbiosRMPreferences oublier.
		dossier ensureDeleteAll ]
]

{ #category : 'tests' }
EbiosRMListeTest >> testCritereAPlusieursValeurs [
	"J26: a row with several values for a criterion (the business assets of a supporting asset) is kept when one of them is chosen."

	| autre colonne selecteur |
	autre := EbiosRMListe new.
	autre ajouterColonne: (EbiosRMColonne title: 'Bien support' evaluated: #first).
	colonne := (EbiosRMColonne title: 'Valeurs métier' evaluated: [ :ligne | ', ' join: ligne second ])
		           valeursFiltre: [ :ligne | ligne second ];
		           yourself.
	autre ajouterColonne: colonne filtrable: true.
	autre elements: {
			{ 'Serveurs'. #( 'VM1' 'VM2' ) }.
			{ 'Production'. #( 'VM1' ) }.
			{ 'Laboratoire'. #(  ) } }.
	selecteur := autre critereDe: colonne.
	self assert: selecteur libelles asArray equals: #( 'VM1' 'VM2' ).
	selecteur choisirLibelle: 'VM2'.
	self assert: (autre tableau items collect: [ :each | each first ]) asArray equals: #( 'Serveurs' ).
	selecteur choisirLibelle: 'VM1'.
	self assert: autre tableau items size equals: 2
]

{ #category : 'tests' }
EbiosRMListeTest >> testListeDeChoix [
	"Decision 3 of the review of phase 3: the cell of a rule among values proposes them as the user types; with several values, the last one only is completed."

	| ligne champ completion |
	ligne := lignes first.
	intitule regle: (EbiosRMRegleSaisie listeParmi: #( 'Impacts financiers' 'Impacts juridiques' 'Impacts sur l''image' )).
	liste tableau editer: ligne colonne: intitule.
	champ := (self celluleDe: intitule ligne: 1) allMorphs detect: [ :m | m isKindOf: RubTextFieldMorph ].
	completion := champ entryCompletion.
	self assert: (completion isKindOf: EbiosRMCompletionCellule).
	self assert: (completion filteredValuesWith: '') size equals: 3.
	self assert: (completion filteredValuesWith: 'Impacts financiers; JURID') asArray equals: #( 'Impacts juridiques' ).
	self assert: (completion filteredValuesWith: 'image') asArray equals: #( 'Impacts sur l''image' ).
	completion champ text: 'Impacts financiers; jur'.
	self assert: (completion filteredValuesWith: completion champ text) asArray equals: #( 'Impacts juridiques' ).
	completion choose: 'Impacts juridiques'.
	self assert: completion champ text asString equals: 'Impacts financiers; Impacts juridiques'.
	self assert: (liste tableau estEnEdition: ligne colonne: intitule).
	self assert: acceptes isEmpty.
	liste tableau annulerEditionDe: ligne colonne: intitule.
	"A free text proposes nothing."
	liste tableau editer: ligne colonne: gravite.
	champ := (self celluleDe: gravite ligne: 1) allMorphs detect: [ :m | m isKindOf: RubTextFieldMorph ].
	self assert: champ entryCompletion isNil
]

{ #category : 'tests' }
EbiosRMListeTest >> testPropositionsLisibles [
	"J50: in a narrow column, the list of proposals is wide enough for the longest one."

	| champ completion longue |
	longue := 'Résilience : continuité, sauvegarde, reprise, gestion de crise'.
	intitule regle: ((EbiosRMRegleSaisie parmi: #( 'Résilience' )) propositions: [ { longue -> 'Résilience' } ]; yourself).
	liste tableau editer: lignes first colonne: intitule.
	champ := (self celluleDe: intitule ligne: 1) allMorphs detect: [ :m | m isKindOf: RubTextFieldMorph ].
	champ extent: 80 @ 20.
	completion := champ entryCompletion.
	[
	completion openChooserWith: '' from: champ.
	self assert: (completion ebiosRMLargeurSous: champ) > (champ theme listFont widthOfString: longue) ] ensure: [ completion closeChooser ]
]

{ #category : 'tests' }
EbiosRMListeTest >> testLignesMaximum [
	"A long text shows its first lines; the cell gives it whole as help, and when it is edited."

	| longue cellule |
	longue := String space join: ((1 to: 60) collect: [ :i | 'mot' , i printString ]).
	lignes first at: 1 put: longue.
	intitule lignesMaximum: 2.
	liste rafraichir.
	cellule := self celluleDe: intitule ligne: 1.
	self assert: cellule submorphs size equals: 2.
	self assert: (cellule submorphs last contents asString endsWith: '…').
	self assert: cellule balloonText asString substrings equals: longue substrings "The balloon wraps the text."
]
