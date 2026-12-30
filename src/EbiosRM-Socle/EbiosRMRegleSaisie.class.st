"
I am the rule of a field: what the user may type in it, the value it gives, and how a value is shown (cahier des charges, annexe A 4).

	(EbiosRMRegleSaisie date analyser: '1/2/2027') >>> (Date year: 2027 month: 2 day: 1)
	EbiosRMRegleSaisie date texteDe: (Date year: 2027 month: 2 day: 1) >>> '01/02/2027'
	(EbiosRMRegleSaisie entierDe: 1 a: 4) analyser: '5'  → EbiosRMSaisieInvalide « La valeur doit être comprise entre 1 et 4. »

An empty input gives nil, or '' for a text, unless the rule is obligatory (#obligatoire). The messages are written for the user, in French.

A rule among values also answers its #propositions, shown under the field as the user types (decision 3 of the review of phase 3): text shown -> text inserted, « VM1 Recherche & développement » -> « VM1 ». With #separateurs, the field holds several values, and a proposition completes the last one.
"
Class {
	#name : 'EbiosRMRegleSaisie',
	#superclass : 'Object',
	#instVars : [
		'analyse',
		'affichage',
		'modele',
		'obligatoire',
		'vide',
		'propositions',
		'separateurs'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'instance creation' }
EbiosRMRegleSaisie class >> date [
	"A date typed day/month/year, with four digits for the year: 16/12/2026 or 1/2/2027."

	^ self new
		  setAnalyse: [ :texte | self dateDe: texte ]
		  affichage: [ :uneDate | self texteDeDate: uneDate ]
		  modele: 'JJ/MM/AAAA'
		  vide: nil
]

{ #category : 'private' }
EbiosRMRegleSaisie class >> dateDe: unTexte [

	| parties jour mois annee |
	parties := $/ split: unTexte.
	(parties size = 3 and: [
		 (parties first size between: 1 and: 2) and: [
			 (parties second size between: 1 and: 2) and: [ parties third size = 4 and: [ parties allSatisfy: [ :each | each allSatisfy: [ :c | c isDigit ] ] ] ] ] ])
		ifFalse: [ EbiosRMSaisieInvalide signal: 'Date attendue au format JJ/MM/AAAA, par exemple 16/12/2026.' ].
	jour := parties first asNumber.
	mois := parties second asNumber.
	annee := parties third asNumber.
	(mois between: 1 and: 12) ifFalse: [ EbiosRMSaisieInvalide signal: 'Le mois doit être compris entre 1 et 12.' ].
	(jour between: 1 and: (Date daysInMonth: mois forYear: annee)) ifFalse: [
		EbiosRMSaisieInvalide signal: 'Ce jour n''existe pas : ' , (self nomsDesMois at: mois) , ' ' , annee printString , ' compte '
			, (Date daysInMonth: mois forYear: annee) printString , ' jours.' ].
	^ Date year: annee month: mois day: jour
]

{ #category : 'instance creation' }
EbiosRMRegleSaisie class >> entierDe: unMinimum a: unMaximum [
	"A whole number between unMinimum and unMaximum. Spaces between the digits are allowed: 1 000."

	^ self new
		  setAnalyse: [ :texte | self entierDe: texte entre: unMinimum et: unMaximum ]
		  affichage: [ :unEntier | unEntier printString ]
		  modele: unMinimum printString , ' à ' , unMaximum printString
		  vide: nil
]

{ #category : 'private' }
EbiosRMRegleSaisie class >> entierDe: unTexte entre: unMinimum et: unMaximum [

	| chiffres valeur |
	chiffres := unTexte reject: [ :c | c isSeparator or: [ c = Character nbsp ] ].
	(chiffres notEmpty and: [
		 ((chiffres first = $- and: [ chiffres size > 1 ])
			  ifTrue: [ chiffres allButFirst ]
			  ifFalse: [ chiffres ]) allSatisfy: [ :c | c isDigit ] ]) ifFalse: [
		EbiosRMSaisieInvalide signal: 'Nombre entier attendu, de ' , unMinimum printString , ' à ' , unMaximum printString , '.' ].
	valeur := chiffres asNumber.
	(valeur between: unMinimum and: unMaximum) ifFalse: [
		EbiosRMSaisieInvalide signal: 'La valeur doit être comprise entre ' , unMinimum printString , ' et ' , unMaximum printString , '.' ].
	^ valeur
]

{ #category : 'private' }
EbiosRMRegleSaisie class >> nomsDesMois [

	^ #( 'janvier' 'février' 'mars' 'avril' 'mai' 'juin' 'juillet' 'août' 'septembre' 'octobre' 'novembre' 'décembre' )
]

{ #category : 'instance creation' }
EbiosRMRegleSaisie class >> ouiNon [
	"A yes or no, as in a spreadsheet: « oui », « non », « x », « vrai », « faux », « 1 », « 0 »… without regard to case nor accents. An empty input gives nil."

	^ self new
		  setAnalyse: [ :texte |
			  | cle |
			  cle := EbiosRMCleTexte de: texte.
			  (#( 'oui' 'o' 'x' 'vrai' '1' 'yes' 'y' 'true' ) includes: cle)
				  ifTrue: [ true ]
				  ifFalse: [
					  (#( 'non' 'n' 'faux' '0' 'no' 'false' ) includes: cle)
						  ifTrue: [ false ]
						  ifFalse: [ EbiosRMSaisieInvalide signal: 'Oui ou non attendu.' ] ] ]
		  affichage: [ :valeur |
			  valeur
				  ifTrue: [ 'oui' ]
				  ifFalse: [ 'non' ] ]
		  modele: 'oui ou non'
		  vide: nil
]

{ #category : 'instance creation' }
EbiosRMRegleSaisie class >> ouiNonOu: unTexte [
	"#ouiNon, or unTexte itself: « sans objet » (J78)."

	| ouiNon |
	ouiNon := self ouiNon.
	^ self new
		  setAnalyse: [ :texte |
			  (EbiosRMCleTexte de: texte) = (EbiosRMCleTexte de: unTexte)
				  ifTrue: [ unTexte ]
				  ifFalse: [ [ ouiNon analyser: texte ] on: EbiosRMSaisieInvalide do: [ :e | EbiosRMSaisieInvalide signal: 'Oui, non ou « ' , unTexte , ' » attendu.' ] ] ]
		  affichage: [ :valeur | valeur isString ifTrue: [ valeur ] ifFalse: [ ouiNon texteDe: valeur ] ]
		  modele: 'oui, non ou ' , unTexte
		  vide: nil
]

{ #category : 'instance creation' }
EbiosRMRegleSaisie class >> parmi: desTextes [
	"One of desTextes, typed without regard to case nor accents: « rentrer » gives « Rentrer ». A part of one text that is in no other one is enough: « avec » gives « Appliqué avec restrictions » (J28)."

	^ self new
		  setAnalyse: [ :texte |
			  | cle partiels |
			  cle := EbiosRMCleTexte de: texte.
			  desTextes
				  detect: [ :each | (EbiosRMCleTexte de: each) = cle ]
				  ifNone: [
					  partiels := desTextes select: [ :each | (EbiosRMCleTexte de: each) includesSubstring: cle ].
					  partiels size = 1
						  ifTrue: [ partiels first ]
						  ifFalse: [ EbiosRMSaisieInvalide signal: 'Valeur attendue parmi : ' , (', ' join: desTextes) , '.' ] ] ]
		  affichage: [ :texte | texte ]
		  modele: ''
		  vide: nil;
		  propositions: [ desTextes collect: [ :each | each -> each ] ];
		  yourself
]

{ #category : 'instance creation' }
EbiosRMRegleSaisie class >> listeParmi: desSuggestions [
	"Several texts separated by semicolons or line breaks. A text that designates one suggestion, even partly and without regard to case nor accents, becomes that suggestion (« financ » gives « Impacts financiers »); any other text is kept as typed. An empty input gives an empty list."

	^ self new
		  setAnalyse: [ :texte | self liste: texte parmi: desSuggestions ]
		  affichage: [ :desTextes | '; ' join: desTextes ]
		  modele: ''
		  vide: #(  );
		  propositions: [ desSuggestions collect: [ :each | each -> each ] ] separateurs: ';';
		  yourself
]

{ #category : 'private' }
EbiosRMRegleSaisie class >> liste: unTexte parmi: desSuggestions [

	| resultat |
	resultat := OrderedCollection new.
	((unTexte substrings: (String with: $; with: Character cr with: Character lf)) collect: [ :each | each trimBoth ]) do: [ :mot |
		| element |
		mot ifNotEmpty: [
			element := self texte: mot parmi: desSuggestions.
			(resultat includes: element) ifFalse: [ resultat add: element ] ] ].
	^ resultat asArray
]

{ #category : 'private' }
EbiosRMRegleSaisie class >> texte: unMot parmi: desSuggestions [
	"The suggestion unMot designates, even partly and without regard to case nor accents, or unMot."

	| cle candidates |
	cle := EbiosRMCleTexte de: unMot.
	candidates := desSuggestions select: [ :each | (EbiosRMCleTexte de: each) = cle ].
	candidates ifEmpty: [ candidates := desSuggestions select: [ :each | (EbiosRMCleTexte de: each) includesSubstring: cle ] ].
	^ candidates size = 1
		  ifTrue: [ candidates first ]
		  ifFalse: [ unMot ]
]

{ #category : 'instance creation' }
EbiosRMRegleSaisie class >> texteParmi: desSuggestions [
	"A text. When it designates one suggestion, even partly and without regard to case nor accents, it becomes that suggestion: « hygiène » gives « Règles d'hygiène informatique et bonnes pratiques »; any other text is kept as typed (J29)."

	^ self new
		  setAnalyse: [ :texte |
			  | mot |
			  mot := texte trimBoth.
			  mot
				  ifEmpty: [ mot ]
				  ifNotEmpty: [ self texte: mot parmi: desSuggestions ] ]
		  affichage: [ :texte | texte asString ]
		  modele: ''
		  vide: '';
		  propositions: [ desSuggestions collect: [ :each | each -> each ] ];
		  yourself
]

{ #category : 'instance creation' }
EbiosRMRegleSaisie class >> niveauParmi: unBloc [
	"A level of a scale among those that unBloc answers (anything with #texte, #libelle and #valeur): « 3 », « G3 » or the start of its title, « gra » for « Grave »."

	^ self new
		  setAnalyse: [ :texte | self niveau: texte parmi: unBloc value ]
		  affichage: [ :unNiveau | unNiveau texte ]
		  modele: ''
		  vide: nil;
		  propositions: [ unBloc value collect: [ :each | (each texte , ' ' , each libelle) -> each texte ] ];
		  yourself
]

{ #category : 'private' }
EbiosRMRegleSaisie class >> niveau: unTexte parmi: desNiveaux [

	| cle trouves |
	cle := EbiosRMCleTexte de: unTexte.
	trouves := desNiveaux select: [ :each |
		           (EbiosRMCleTexte de: each texte) = cle or: [ each valeur printString = cle or: [ (EbiosRMCleTexte de: each libelle) = cle ] ] ].
	"« G3 – Grave », as the exports write it, or « G3 Grave », as the message below does (W5)."
	trouves ifEmpty: [ trouves := desNiveaux select: [ :each | (self motsDe: each texte , ' ' , each libelle) = (self motsDe: unTexte) ] ].
	trouves ifEmpty: [ trouves := desNiveaux select: [ :each | (EbiosRMCleTexte de: each libelle) beginsWith: cle ] ].
	trouves size = 1 ifTrue: [ ^ trouves first ].
	^ EbiosRMSaisieInvalide signal:
		  'Niveau attendu parmi : ' , (', ' join: (desNiveaux collect: [ :each | each texte , ' ' , each libelle ])) , '.'
]

{ #category : 'instance creation' }
EbiosRMRegleSaisie class >> reference: unBloc modele: unExemple [
	"One reference among the elements that unBloc answers, read from the first word: « vm1 » and « VM1 Recherche & développement » both give VM1, so that the text shown can be typed back. An empty input gives nil."

	^ self new
		  setAnalyse: [ :texte | (self references: (texte substrings: ' ,;') first parmi: unBloc value) first ]
		  affichage: [ :unElement | unElement reference , ' ' , (unElement libelle ifNil: [ '' ]) ]
		  modele: unExemple
		  vide: nil;
		  propositions: [ self propositionsDe: unBloc value ];
		  yourself
]

{ #category : 'instance creation' }
EbiosRMRegleSaisie class >> references: unBloc modele: unExemple [
	"References of elements among those that unBloc answers (anything that has a #reference), separated by commas, semicolons or spaces, without regard to case: « vm3, VM1 » gives the two business assets, in the order typed, each once. An empty input gives an empty list."

	^ self new
		  setAnalyse: [ :texte | self references: texte parmi: unBloc value ]
		  affichage: [ :desElements | ', ' join: (desElements collect: [ :each | each reference ]) ]
		  modele: unExemple
		  vide: #(  );
		  propositions: [ self propositionsDe: unBloc value ] separateurs: ',;';
		  yourself
]

{ #category : 'private' }
EbiosRMRegleSaisie class >> propositionsDe: desElements [
	"« VM1 Recherche & développement » -> « VM1 »."

	^ (desElements select: [ :each | each reference notNil ]) collect: [ :each |
		  (each reference , ' ' , (each libelle ifNil: [ '' ])) trimBoth -> each reference ]
]

{ #category : 'instance creation' }
EbiosRMRegleSaisie class >> nommeParmi: unBloc [
	"One element among those that unBloc answers, typed by its name (#libelle), without regard to case nor accents; a part of the name that is in no other one is enough: « etat » gives « Organisation étatique ». An empty input gives nil (J30: the categories, which have no reference)."

	^ self new
		  setAnalyse: [ :texte | self nomme: texte parmi: unBloc value ]
		  affichage: [ :unElement | unElement libelle ifNil: [ '' ] ]
		  modele: ''
		  vide: nil;
		  propositions: [ unBloc value collect: [ :each | each libelle -> each libelle ] ];
		  yourself
]

{ #category : 'private' }
EbiosRMRegleSaisie class >> nomme: unTexte parmi: desElements [

	| cle trouves |
	cle := EbiosRMCleTexte de: unTexte.
	trouves := desElements select: [ :each | (EbiosRMCleTexte de: (each libelle ifNil: [ '' ])) = cle ].
	trouves ifEmpty: [ trouves := desElements select: [ :each | (EbiosRMCleTexte de: (each libelle ifNil: [ '' ])) includesSubstring: cle ] ].
	trouves size = 1 ifTrue: [ ^ trouves first ].
	^ EbiosRMSaisieInvalide signal: (desElements
			   ifEmpty: [ 'Aucune valeur n''est encore saisie.' ]
			   ifNotEmpty: [ 'Valeur attendue parmi : ' , (', ' join: (desElements collect: [ :each | each libelle ])) , '.' ])
]

{ #category : 'private' }
EbiosRMRegleSaisie class >> references: unTexte parmi: desElements [

	| trouves |
	trouves := OrderedCollection new.
	(unTexte substrings: ', ;') do: [ :mot |
		| element |
		element := desElements
			           detect: [ :each | each reference notNil and: [ (EbiosRMCleTexte de: each reference) = (EbiosRMCleTexte de: mot) ] ]
			           ifNone: [
				           EbiosRMSaisieInvalide signal: (desElements
						            ifEmpty: [ 'Référence inconnue : ' , mot , '. Aucun élément n''est encore saisi.' ]
						            ifNotEmpty: [
						            'Référence inconnue : ' , mot , '. Références possibles : '
						            , (', ' join: (desElements collect: [ :each | each reference ])) , '.' ]) ].
		(trouves identityIncludes: element) ifFalse: [ trouves add: element ] ].
	^ trouves asArray
]

{ #category : 'instance creation' }
EbiosRMRegleSaisie class >> codeReference [
	"The start of references, as « C » for C1 (J34): one to three letters without accents, put in capitals; an empty input gives ''."

	^ self new
		  setAnalyse: [ :texte |
			  | code |
			  code := texte trimBoth asUppercase.
			  ((code size between: 1 and: 3) and: [ code allSatisfy: [ :c | c between: $A and: $Z ] ]) ifFalse: [
				  EbiosRMSaisieInvalide signal: 'Une à trois lettres sans accent attendues, par exemple C ou ST.' ].
			  code ]
		  affichage: [ :texte | texte asString ]
		  modele: 'C, ST…'
		  vide: ''
]

{ #category : 'instance creation' }
EbiosRMRegleSaisie class >> texte [
	"Any text, kept as typed."

	^ self new
		  setAnalyse: [ :texte | texte ]
		  affichage: [ :texte | texte asString ]
		  modele: ''
		  vide: ''
]

{ #category : 'private' }
EbiosRMRegleSaisie class >> texteDeDate: uneDate [

	^ String streamContents: [ :s |
		  s
			  nextPutAll: (uneDate dayOfMonth printPaddedWith: $0 to: 2);
			  nextPut: $/;
			  nextPutAll: (uneDate monthIndex printPaddedWith: $0 to: 2);
			  nextPut: $/;
			  nextPutAll: (uneDate year printPaddedWith: $0 to: 4) ]
]

{ #category : 'analysing' }
EbiosRMRegleSaisie >> analyser: unTexte [
	"Answer the value typed, or signal EbiosRMSaisieInvalide with a message for the user."

	| texte |
	texte := (unTexte ifNil: [ '' ]) asString.
	texte trimBoth isEmpty ifTrue: [
		obligatoire ifTrue: [ EbiosRMSaisieInvalide signal: 'Ce champ est obligatoire.' ].
		^ vide ].
	^ analyse value: (vide = '' ifTrue: [ texte ] ifFalse: [ texte trimBoth ])
]

{ #category : 'testing' }
EbiosRMRegleSaisie >> estObligatoire [

	^ obligatoire
]

{ #category : 'testing' }
EbiosRMRegleSaisie >> erreurDe: unTexte [
	"Answer the message for unTexte, or nil if it is valid."

	^ [
	  self analyser: unTexte.
	  nil ]
		  on: EbiosRMSaisieInvalide
		  do: [ :e | e return: e messageText ]
]

{ #category : 'initialization' }
EbiosRMRegleSaisie >> initialize [

	obligatoire := false
]

{ #category : 'accessing' }
EbiosRMRegleSaisie >> modele [
	"A hint shown in the empty field: JJ/MM/AAAA, 1 à 4."

	^ modele
]

{ #category : 'accessing' }
EbiosRMRegleSaisie >> obligatoire [
	"Make me refuse an empty input. Answer myself."

	obligatoire := true
]

{ #category : 'initialization' }
EbiosRMRegleSaisie >> setAnalyse: unBloc affichage: unAutreBloc modele: unTexte vide: uneValeur [

	analyse := unBloc.
	affichage := unAutreBloc.
	modele := unTexte.
	vide := uneValeur
]

{ #category : 'accessing' }
EbiosRMRegleSaisie >> texteDe: uneValeur [
	"Answer the text showing uneValeur in a field: the input that #analyser: reads back."

	^ uneValeur ifNil: [ '' ] ifNotNil: [ affichage value: uneValeur ]
]

{ #category : 'proposals' }
EbiosRMRegleSaisie >> propositions [
	"Answer the proposals for the input (text shown -> text inserted), or nil when the input is free."

	^ propositions ifNotNil: [ :bloc | bloc value asArray ]
]

{ #category : 'proposals' }
EbiosRMRegleSaisie >> propositions: unBloc [
	"unBloc answers the proposals, text shown -> text inserted, when the field opens."

	propositions := unBloc
]

{ #category : 'proposals' }
EbiosRMRegleSaisie >> propositions: unBloc separateurs: uneChaine [
	"The field holds several values, separated by any character of uneChaine; a proposition completes the last one."

	propositions := unBloc.
	separateurs := uneChaine
]

{ #category : 'proposals' }
EbiosRMRegleSaisie >> separateurs [
	"Answer the separators of several values, or nil for a single value."

	^ separateurs
]

{ #category : 'rules' }
EbiosRMRegleSaisie class >> decimalDe: unMinimum a: unMaximum [
	"A number between unMinimum and unMaximum, with at most two decimals after a comma or a point: 2,5 or 0.25 (J35: the dangerousness, its thresholds, the weights of its criteria). It is kept as an integer when it has no decimal, else as a float, which the file keeps; an empty input gives nil."

	^ self new
		  setAnalyse: [ :texte | self decimalDe: texte entre: unMinimum et: unMaximum ]
		  affichage: [ :unNombre | self texteDeNombre: unNombre ]
		  modele: (self texteDeNombre: unMinimum) , ' à ' , (self texteDeNombre: unMaximum)
		  vide: nil
]

{ #category : 'private' }
EbiosRMRegleSaisie class >> decimalDe: unTexte entre: unMinimum et: unMaximum [

	| chiffres parties valeur message |
	message := 'Nombre attendu, de ' , (self texteDeNombre: unMinimum) , ' à ' , (self texteDeNombre: unMaximum) , ', avec au plus deux décimales : 2,5.'.
	chiffres := (unTexte reject: [ :c | c isSeparator or: [ c = Character nbsp ] ]) copyReplaceAll: ',' with: '.'.
	parties := chiffres substrings: '.'.
	((chiffres occurrencesOf: $.) <= 1 and: [
		 chiffres first ~= $. and: [
			 chiffres last ~= $. and: [ (parties allSatisfy: [ :each | each notEmpty and: [ each allSatisfy: [ :c | c isDigit ] ] ]) and: [ parties size = 1 or: [ parties second size <= 2 ] ] ] ] ])
		ifFalse: [ EbiosRMSaisieInvalide signal: message ].
	valeur := parties size = 1
		          ifTrue: [ parties first asNumber ]
		          ifFalse: [ parties first asNumber + (parties second asNumber / (10 raisedTo: parties second size)) ].
	(valeur between: unMinimum and: unMaximum) ifFalse: [
		EbiosRMSaisieInvalide signal: 'La valeur doit être comprise entre ' , (self texteDeNombre: unMinimum) , ' et ' , (self texteDeNombre: unMaximum) , '.' ].
	^ valeur isInteger
		  ifTrue: [ valeur ]
		  ifFalse: [ valeur asFloat ]
]

{ #category : 'formatting' }
EbiosRMRegleSaisie class >> texteDeNombre: unNombre [
	"Answer unNombre rounded to two decimals, in the French way: 2,25 ; 0,33 ; 3. Empty for nil."

	| centiemes decimales |
	unNombre ifNil: [ ^ '' ].
	centiemes := (unNombre * 100) rounded.
	decimales := (centiemes \\ 100) printPaddedWith: $0 to: 2.
	decimales last = $0 ifTrue: [ decimales := decimales allButLast ].
	decimales = '0' ifTrue: [ decimales := '' ].
	^ (centiemes // 100) printString , (decimales ifEmpty: [ '' ] ifNotEmpty: [ ',' , decimales ])
]

{ #category : 'rules' }
EbiosRMRegleSaisie class >> echeance [
	"A deadline of the treatment plan (J50): a number of months, « 6 mois » as in the guide (« 6 » is enough), or a date. Gives an Integer or a Date; an empty input gives nil."

	^ self new
		  setAnalyse: [ :texte | self echeanceDe: texte ]
		  affichage: [ :valeur |
			  valeur isInteger
				  ifTrue: [ valeur printString , ' mois' ]
				  ifFalse: [ self texteDeDate: valeur ] ]
		  modele: '6 mois'
		  vide: nil
]

{ #category : 'instance creation' }
EbiosRMRegleSaisie class >> etapeDuPlan [
	"A step of the treatment plan (J77): a number of months from its start, « T0+6 mois », « 6 mois » or « 6 »."

	^ self new
		  setAnalyse: [ :texte |
			  | mois |
			  mois := (EbiosRMCleTexte de: texte) trimBoth.
			  (mois beginsWith: 't0') ifTrue: [ mois := (mois allButFirst: 2) trimBoth ].
			  (mois beginsWith: '+') ifTrue: [ mois := mois allButFirst trimBoth ].
			  (mois endsWith: 'mois') ifTrue: [ mois := (mois allButLast: 4) trimBoth ].
			  self entierDe: mois entre: 1 et: 240 ]
		  affichage: [ :valeur | 'T0+' , valeur printString , ' mois' ]
		  modele: '6 mois'
		  vide: nil
]

{ #category : 'private' }
EbiosRMRegleSaisie class >> echeanceDe: unTexte [

	| nombre mois |
	(unTexte includes: $/) ifTrue: [ ^ self dateDe: unTexte ].
	nombre := (EbiosRMCleTexte de: unTexte) trimBoth.
	(nombre endsWith: 'mois') ifTrue: [ nombre := (nombre allButLast: 4) trimBoth ].
	(nombre notEmpty and: [ nombre size <= 3 and: [ nombre allSatisfy: [ :c | c isDigit ] ] ]) ifFalse: [
		EbiosRMSaisieInvalide signal: 'Échéance attendue : une durée en mois (« 6 mois ») ou une date (« 30/06/2027 »).' ].
	mois := nombre asNumber.
	mois = 0 ifTrue: [ EbiosRMSaisieInvalide signal: 'La durée est d''au moins un mois.' ].
	^ mois
]

{ #category : 'rules' }
EbiosRMRegleSaisie class >> chargeEnJours [
	"An amount of work in person-days, shown « 10 j/h » as in the guide (p. 77); « 10 », « 2,5 j » and « 10 jh » are understood. An empty input gives nil (J50)."

	^ self new
		  setAnalyse: [ :texte |
			  | nombre |
			  nombre := (EbiosRMCleTexte de: texte) trimBoth.
			  #( 'j/h' 'jh' 'jours' 'jour' 'j' ) detect: [ :unite | nombre endsWith: unite ] ifFound: [ :unite | nombre := (nombre allButLast: unite size) trimBoth ].
			  nombre ifEmpty: [ EbiosRMSaisieInvalide signal: 'Nombre de jours attendu, par exemple 10 j/h.' ].
			  self decimalDe: nombre entre: 0 et: 100000 ]
		  affichage: [ :nombre | (self texteDeNombre: nombre) , ' j/h' ]
		  modele: '10 j/h'
		  vide: nil
]

{ #category : 'rules' }
EbiosRMRegleSaisie class >> pourcentage [
	"A whole number from 0 to 100, shown « 40 % », typed with or without the sign (J50). An empty input gives nil."

	^ self new
		  setAnalyse: [ :texte | self entierDe: (texte copyWithout: $%) entre: 0 et: 100 ]
		  affichage: [ :nombre | nombre printString , ' %' ]
		  modele: '0 à 100 %'
		  vide: nil
]

{ #category : 'choices' }
EbiosRMRegleSaisie class >> designation: unBloc modele: unExemple [
	"One element among those that unBloc answers, written with its reference and its name: « ER1 Fuite de données ». The name counts more than the reference, that another study may give to something else; one of the two is enough (J67)."

	^ self new
		  setAnalyse: [ :texte | self designe: texte parmi: unBloc value ]
		  affichage: [ :unElement | (unElement reference ifNil: [ '' ]) , ' ' , (unElement libelle ifNil: [ '' ]) ]
		  modele: unExemple
		  vide: nil
]

{ #category : 'choices' }
EbiosRMRegleSaisie class >> designe: unTexte parmi: desElements [

	| cle nom trouves cleDe |
	cleDe := [ :x | EbiosRMColonneImport normaliser: (x ifNil: [ '' ]) ].
	cle := cleDe value: unTexte.
	trouves := desElements select: [ :e | (cleDe value: (e reference ifNil: [ '' ]) , ' ' , (e libelle ifNil: [ '' ])) = cle ].
	trouves ifNotEmpty: [ ^ trouves first ].
	nom := cleDe value: (self sansReference: unTexte).
	nom ifEmpty: [ trouves := desElements select: [ :e | (cleDe value: e reference) = cle ] ] ifNotEmpty: [
		trouves := desElements select: [ :e | (cleDe value: e libelle) = nom ] ].
	trouves size = 1 ifTrue: [ ^ trouves first ].
	^ EbiosRMSaisieInvalide signal: (trouves
			   ifEmpty: [ '« ' , unTexte , ' » n''est pas dans l''étude.' ]
			   ifNotEmpty: [ 'Plusieurs éléments s''appellent « ' , nom , ' » : ' , (', ' join: (trouves collect: [ :e | e reference ])) , '.' ])
]

{ #category : 'choices' }
EbiosRMRegleSaisie class >> sansReference: unTexte [
	"« SS1 Un concurrent vole… » without « SS1 »; a text without reference is unchanged."

	| texte mot lettres |
	texte := unTexte trimBoth.
	mot := texte copyUpTo: Character space.
	lettres := mot copyUpTo: (mot detect: [ :c | c isDigit ] ifNone: [ ^ texte ]).
	((lettres size between: 1 and: 3) and: [
		 (lettres allSatisfy: [ :c | c isUppercase ]) and: [ (mot allButFirst: lettres size) allSatisfy: [ :c | c isDigit ] ] ]) ifFalse: [ ^ texte ].
	^ (texte allButFirst: mot size) trimBoth
]

{ #category : 'choices' }
EbiosRMRegleSaisie class >> nomDe: unElement [
	"The name of an element for an import, its reference when it has none."

	| nom |
	nom := (unElement libelle ifNil: [ '' ]) trimBoth.
	^ nom ifEmpty: [ unElement reference ifNil: [ '' ] ]
]

{ #category : 'choices' }
EbiosRMRegleSaisie class >> numeroEtNom [
	"The number of an element written « 2. Corruption d'un salarié » by an export, or « 2 »; 0 when empty (J70)."

	^ self new
		  setAnalyse: [ :texte |
			  | chiffres |
			  chiffres := texte copyUpTo: $..
			  self entierDe: chiffres entre: 1 et: 1000 ]
		  affichage: [ :unNombre | unNombre printString ]
		  modele: '1'
		  vide: 0
]

{ #category : 'choices' }
EbiosRMRegleSaisie class >> nomSansReference [
	"The name of an element written « SS1 Un concurrent vole… » by an export: the reference is left out, the study that imports gives its own (J67)."

	^ self new
		  setAnalyse: [ :texte | (self sansReference: texte) ifEmpty: [ texte trimBoth ] ]
		  affichage: [ :texte | texte asString ]
		  modele: ''
		  vide: ''
]

{ #category : 'private' }
EbiosRMRegleSaisie class >> motsDe: unTexte [
	"The words of unTexte, without the dash nor the punctuation between them."

	^ ((EbiosRMCleTexte de: unTexte) collect: [ :c | c isAlphaNumeric ifTrue: [ c ] ifFalse: [ Character space ] ]) substrings
]
