"
I am a security measure of the risk treatment plan (activity 5b, EXI_M5_05 to EXI_M5_07, J50), a row of the table of the guide (v1.5, p. 77): a name (#libelle), the risks that I treat (#risques, EbiosRMRisque) and the elements that I apply to (#elements): business assets, supporting assets or stakeholders.

- #categorie: « Gouvernance », « Protection », « Défense » or « Résilience » (fiche méthode n° 9);
- #responsable and #freins (difficulties): free texts;
- #cout: the cost or complexity, « + » to « +++ », or an amount as a free text;
- #charge: the estimated work, a number of person-days;
- #echeance: a number of months, as in the guide (« 6 mois »), or a Date;
- #priorite: « P1 » to « P4 », as for the couples;
- #statut: « À lancer », « En cours » or « Terminé », and #avancement, a percentage. They never disagree: 0 % is « À lancer », 100 % is « Terminé », and only a measure « En cours » keeps a percentage of its own, nil when it is not given.

#mesureEcosysteme is the measure of activity 3c that I was made from, if any (EbiosRMEtude>>#reprendreMesuresEcosysteme). My text is then my own: changing one does not change the other.
"
Class {
	#name : 'EbiosRMMesure',
	#superclass : 'EbiosRMObjet',
	#instVars : [
		'#categorie => EbiosRMAttribut',
		'#risques => EbiosRMAttribut',
		'#elements => EbiosRMAttribut',
		'#responsable => EbiosRMAttribut',
		'#freins => EbiosRMAttribut',
		'#cout => EbiosRMAttribut',
		'#charge => EbiosRMAttribut',
		'#echeance => EbiosRMAttribut',
		'#priorite => EbiosRMAttribut',
		'#statut => EbiosRMAttribut',
		'#avancement => EbiosRMAttribut',
		'#commentaires => EbiosRMAttribut',
		'#mesureEcosysteme => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMMesure class >> activite [

	^ '5b'
]

{ #category : 'accessing' }
EbiosRMMesure class >> categories [
	"In the order of the fiche méthode n° 9."

	^ #( 'Gouvernance' 'Protection' 'Défense' 'Résilience' )
]

{ #category : 'accessing' }
EbiosRMMesure class >> contenuDeCategorie: uneCategorie [
	"What goes in each category, in short."

	^ #( 'décider, organiser, former, contrôler'
	     'empêcher l''attaque de réussir'
	     'la voir et y réagir'
	     'continuer ou reprendre malgré elle' ) at: (self categories indexOf: uneCategorie) ifAbsent: [ '' ]
]

{ #category : 'accessing' }
EbiosRMMesure class >> couts [
	"The degrees of the guide (p. 77); an amount may be typed instead."

	^ #( '+' '++' '+++' )
]

{ #category : 'model' }
EbiosRMMesure class >> estFeminin [

	^ true
]

{ #category : 'instance creation' }
EbiosRMMesure class >> mesureEcosysteme: uneMesure risques: desRisques [
	"The measure of the plan for a measure of activity 3c: its name, its stakeholder, its description."

	^ (self libelle: uneMesure libelle)
		  setMesureEcosysteme: uneMesure;
		  elements: (uneMesure partiePrenante ifNil: [ #(  ) ] ifNotNil: [ :p | { p } ]);
		  risques: desRisques;
		  commentaires: uneMesure description;
		  yourself
]

{ #category : 'model' }
EbiosRMMesure class >> nomType [

	^ 'mesure de sécurité'
]

{ #category : 'model' }
EbiosRMMesure class >> prefixe [
	"M is the prefix of the missions."

	^ 'MS'
]

{ #category : 'accessing' }
EbiosRMMesure class >> priorites [

	^ EbiosRMCouple priorites
]

{ #category : 'accessing' }
EbiosRMMesure class >> statuts [

	^ #( 'À lancer' 'En cours' 'Terminé' )
]

{ #category : 'accessing' }
EbiosRMMesure >> avancement [
	"A percentage; nil when I am in progress without saying how far."

	self statut = 'À lancer' ifTrue: [ ^ 0 ].
	self statut = 'Terminé' ifTrue: [ ^ 100 ].
	^ avancement
]

{ #category : 'accessing' }
EbiosRMMesure >> avancement: unPourcentage [
	"0 and 100 change my status; between them, I am in progress. nil only forgets the percentage."

	unPourcentage ifNil: [ ^ avancement := nil ].
	statut := unPourcentage = 0
		          ifTrue: [ 'À lancer' ]
		          ifFalse: [ unPourcentage = 100 ifTrue: [ 'Terminé' ] ifFalse: [ 'En cours' ] ].
	avancement := statut = 'En cours' ifTrue: [ unPourcentage ] ifFalse: [ nil ]
]

{ #category : 'accessing' }
EbiosRMMesure >> categorie [
	"One of the class side #categories, or nil."

	^ categorie
]

{ #category : 'accessing' }
EbiosRMMesure >> categorie: uneCategorie [

	categorie := uneCategorie
]

{ #category : 'accessing' }
EbiosRMMesure >> charge [
	"A number of person-days, or nil."

	^ charge
]

{ #category : 'accessing' }
EbiosRMMesure >> charge: unNombre [

	charge := unNombre
]

{ #category : 'accessing' }
EbiosRMMesure >> commentaires [

	^ commentaires ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMMesure >> commentaires: unTexte [

	commentaires := unTexte
]

{ #category : 'accessing' }
EbiosRMMesure >> cout [

	^ cout ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMMesure >> cout: unTexte [

	cout := unTexte
]

{ #category : 'accessing' }
EbiosRMMesure >> echeance [
	"A number of months from the start of the plan, a Date, or nil."

	^ echeance
]

{ #category : 'accessing' }
EbiosRMMesure >> echeance: desMoisOuUneDate [

	echeance := desMoisOuUneDate
]

{ #category : 'accessing' }
EbiosRMMesure >> elements [
	"The business assets, supporting assets and stakeholders that I apply to."

	^ elements ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMMesure >> elements: desElements [

	elements := desElements asArray
]

{ #category : 'testing' }
EbiosRMMesure >> estEnRetard [
	"Only a date can be over: the study does not know when the months start."

	^ (echeance isKindOf: Date) and: [ echeance < Date today and: [ self statut ~= 'Terminé' ] ]
]

{ #category : 'accessing' }
EbiosRMMesure >> freins [
	"What makes me hard to set up."

	^ freins ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMMesure >> freins: unTexte [

	freins := unTexte
]

{ #category : 'accessing' }
EbiosRMMesure >> mesureEcosysteme [

	^ mesureEcosysteme
]

{ #category : 'accessing' }
EbiosRMMesure >> priorite [

	^ priorite
]

{ #category : 'accessing' }
EbiosRMMesure >> priorite: unePriorite [

	priorite := unePriorite
]

{ #category : 'accessing' }
EbiosRMMesure >> responsable [

	^ responsable ifNil: [ '' ]
]

{ #category : 'accessing' }
EbiosRMMesure >> responsable: unTexte [

	responsable := unTexte
]

{ #category : 'accessing' }
EbiosRMMesure >> responsables [
	"« RSSI/DSI » names two of them."

	^ ((self responsable substrings: '/;,') collect: [ :each | each trimBoth ]) reject: [ :each | each isEmpty ]
]

{ #category : 'accessing' }
EbiosRMMesure >> risques [

	^ risques ifNil: [ #(  ) ]
]

{ #category : 'accessing' }
EbiosRMMesure >> risques: desRisques [

	risques := desRisques asArray
]

{ #category : 'initialization' }
EbiosRMMesure >> setMesureEcosysteme: uneMesure [

	mesureEcosysteme := uneMesure
]

{ #category : 'accessing' }
EbiosRMMesure >> statut [

	^ statut ifNil: [ 'À lancer' ]
]

{ #category : 'accessing' }
EbiosRMMesure >> statut: unStatut [

	unStatut = self statut ifTrue: [ ^ self ].
	statut := unStatut.
	avancement := nil
]

{ #category : 'accessing' }
EbiosRMMesure >> texteStatut [
	"« En cours (40 %) », cut before the parenthesis only."

	^ (self statut = 'En cours' ifTrue: [ avancement ])
		  ifNil: [ self statut ]
		  ifNotNil: [ self statut , ' (' , avancement printString , (String with: Character nbsp) , '%)' ]
]
