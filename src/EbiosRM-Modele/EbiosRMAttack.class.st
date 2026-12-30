"
I know the techniques of MITRE ATT&CK given with the application (EbiosRMAttackDonnees, J76): by number, by name, by phase of the attack sequence.

	EbiosRMAttack technique: 'T1566'.
	EbiosRMAttack regle analyser: 't1566; drive-by compromise'  ""#( 'T1566' 'T1189' )""

The phases are those of the knowledge base of the application (guide, workshop 4); which tactics serve which phase is a choice of ours (T93). A number that is not in my version is kept: it may come from another version, or from the matrices for industrial systems and mobiles.
"
Class {
	#name : 'EbiosRMAttack',
	#superclass : 'Object',
	#classInstVars : [
		'techniques',
		'parNumero'
	],
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'private' }
EbiosRMAttack class >> analyser: unTexte [
	"The number at the start of unTexte (« t1566 », « T1566 Phishing »), else that of the technique whose name it is."

	| mot numero trouvees cle |
	mot := unTexte trimBoth.
	numero := (mot copyUpTo: Character space) asUppercase.
	(self estNumero: numero) ifTrue: [ ^ numero ].
	cle := EbiosRMCleTexte de: mot.
	trouvees := self techniques select: [ :t | (EbiosRMCleTexte de: t nom) = cle ].
	trouvees size = 1 ifTrue: [ ^ trouvees first numero ].
	EbiosRMSaisieInvalide signal: '« ' , mot , ' » : numéro attendu, comme T1566 ou T1566.001, ou nom exact d''une technique.'
]

{ #category : 'testing' }
EbiosRMAttack class >> estNumero: unTexte [
	"T, four digits, and for a sub-technique a dot and three digits."

	(#( 5 9 ) includes: unTexte size) ifFalse: [ ^ false ].
	^ unTexte first = $T and: [
		  ((unTexte copyFrom: 2 to: 5) allSatisfy: [ :c | c between: $0 and: $9 ]) and: [
			  unTexte size = 5 or: [ (unTexte at: 6) = $. and: [ (unTexte last: 3) allSatisfy: [ :c | c between: $0 and: $9 ] ] ] ] ]
]

{ #category : 'accessing' }
EbiosRMAttack class >> mention [
	"What the licence of MITRE asks to show."

	^ 'MITRE ATT&CK® Enterprise, version ' , self version , '. ' , EbiosRMAttackDonnees mention
]

{ #category : 'phases' }
EbiosRMAttack class >> phasesDe: desTactiques [
	"In the order of the attack sequence."

	^ (self phasesDesTactiques select: [ :paire | paire value includesAny: desTactiques ]) collect: [ :paire | paire key ]
]

{ #category : 'phases' }
EbiosRMAttack class >> phasesDesTactiques [
	"Phase of the base of the application -> tactics. Execution and Command and Control serve two phases."

	^ {
		  ('Connaître' -> #( 'Reconnaissance' 'Resource Development' )).
		  ('Rentrer' -> #( 'Initial Access' 'Execution' )).
		  ('Trouver' -> #( 'Execution' 'Persistence' 'Privilege Escalation' 'Stealth' 'Defense Impairment' 'Credential Access' 'Discovery' 'Lateral Movement' 'Command and Control' )).
		  ('Exploiter' -> #( 'Collection' 'Command and Control' 'Exfiltration' 'Impact' )) }
]

{ #category : 'input' }
EbiosRMAttack class >> regle [
	"Several techniques, by number or exact name, separated by semicolons, commas or line breaks. What a page exports is read back."

	^ EbiosRMRegleSaisie new
		  setAnalyse: [ :texte |
			  (((texte substrings: (String with: $; with: $, with: Character cr with: Character lf)) collect: [ :each | each trimBoth ]) reject: [ :each | each isEmpty ])
				  inject: #(  )
				  into: [ :lus :each |
					  | numero |
					  numero := self analyser: each.
					  (lus includes: numero) ifTrue: [ lus ] ifFalse: [ lus , { numero } ] ] ]
		  affichage: [ :desNumeros | self texteDe: desNumeros ]
		  modele: 'T1566'
		  vide: #(  );
		  propositions: [ self techniques collect: [ :t | t texte -> t texte ] ] separateurs: ';,';
		  yourself
]

{ #category : 'input' }
EbiosRMAttack class >> regleUne [
	"One technique, for the lists of a JSON file."

	^ EbiosRMRegleSaisie new
		  setAnalyse: [ :texte | self analyser: texte ] affichage: [ :numero | numero ] modele: 'T1566' vide: nil;
		  yourself
]

{ #category : 'accessing' }
EbiosRMAttack class >> technique: unNumero [
	"Answer the technique, or nil if my version has not this number."

	self techniques.
	^ parNumero at: unNumero ifAbsent: [ nil ]
]

{ #category : 'accessing' }
EbiosRMAttack class >> techniques [
	"All of them, in the order of their numbers; read once."

	| noms |
	techniques ifNotNil: [ ^ techniques ].
	noms := EbiosRMAttackDonnees tactiques.
	techniques := EbiosRMAttackDonnees techniques lines collect: [ :ligne |
		              | champs |
		              champs := ligne substrings: '|'.
		              EbiosRMTechnique new
			              setNumero: champs first nom: champs second tactiques: ((champs third substrings: ',') collect: [ :rang | noms at: rang asInteger ]);
			              yourself ].
	parNumero := Dictionary new.
	techniques do: [ :t | parNumero at: t numero put: t ].
	^ techniques
]

{ #category : 'accessing' }
EbiosRMAttack class >> texteDe: desNumeros [
	"« T1566 Phishing; T1204 User Execution »; a number that my version has not says so."

	^ '; ' join: (desNumeros collect: [ :n |
			   (self technique: n)
				   ifNil: [ n , ' (absente de la version ' , self version , ')' ]
				   ifNotNil: [ :t | t texte ] ])
]

{ #category : 'accessing' }
EbiosRMAttack class >> version [

	^ EbiosRMAttackDonnees version
]
