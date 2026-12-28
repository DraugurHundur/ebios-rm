"
I test the formatted text: what the user types is kept as text unless it belongs to the subset (bold, italic, lists, links), and the HTML and the plain text say the same thing. I also test the editing commands of the editor's buttons.
"
Class {
	#name : 'EbiosRMTexteEnrichiTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'private' }
EbiosRMTexteEnrichiTest >> html: aString [

	^ EbiosRMTexteEnrichi htmlDe: aString
]

{ #category : 'tests' }
EbiosRMTexteEnrichiTest >> testAccents [

	self assert: (self html: 'Œuvre à **protéger** « ici »') equals: '<p>Œuvre à <strong>protéger</strong> « ici »</p>'.
	self assert: (EbiosRMTexteEnrichi texteBrutDe: 'Œuvre à **protéger**') equals: 'Œuvre à protéger'
]

{ #category : 'tests' }
EbiosRMTexteEnrichiTest >> testCaracteresOrdinairesGardes [
	"Microdown gives these a meaning; typed in prose, they must stay text."

	#( '% de réussite : 80' '@cible du test' '> 3 jours' '| a | b |' 'coût $5 et $6' '{ accolade }' '<!commentaire!>'
	   '!!note' '2026. une année' '1) choix' '```' 'a <br> b' '#mot' '+ plus' '-- deux' '***' 'nom_de_fichier'
	   '2*3*4' 'c:\temp\x' '[x] case' 'x ~ y ~ z' '%% deux' 'un \ seul' '[lien](javascript:alert)' '** **' '_ _' )
		do: [ :ligne |
			| texte |
			texte := 'Avant' , String lf , ligne , String lf , 'Après'.
			self assert: (EbiosRMTexteEnrichi texteBrutDe: texte) equals: texte ]
]

{ #category : 'tests' }
EbiosRMTexteEnrichiTest >> testEntourer [

	| r |
	r := EbiosRMTexteEnrichi entourer: 'un mot ici' de: (4 to: 6) par: '**'.
	self assert: r first equals: 'un **mot** ici'.
	self assert: r second equals: (4 to: 10).
	"Again: the marks go away."
	r := EbiosRMTexteEnrichi entourer: r first de: r second par: '**'.
	self assert: r first equals: 'un mot ici'.
	self assert: r second equals: (4 to: 6).
	"Marks around the selection go away too."
	r := EbiosRMTexteEnrichi entourer: 'un _mot_ ici' de: (5 to: 7) par: '_'.
	self assert: r first equals: 'un mot ici'.
	"No selection: a word to replace."
	r := EbiosRMTexteEnrichi entourer: 'ab' de: (2 to: 1) par: '_'.
	self assert: r first equals: 'a_texte_b'.
	self assert: (r first copyFrom: r second first to: r second last) equals: 'texte'.
	"Several lines: one pair per line."
	r := EbiosRMTexteEnrichi entourer: 'un' , String lf , 'deux' de: (1 to: 7) par: '**'.
	self assert: r first equals: '**un**' , String lf , '**deux**'
]

{ #category : 'tests' }
EbiosRMTexteEnrichiTest >> testGrasItalique [

	self assert: (self html: 'Un **gras _mêlé_** et _italique_') equals: '<p>Un <strong>gras <em>mêlé</em></strong> et <em>italique</em></p>'.
	self assert: (self html: '**a _b** c_') equals: '<p><strong>a _b</strong> c_</p>'.
	self assert: (self html: '**ouvert' , String lf , 'fermé**') equals: '<p>**ouvert<br>fermé**</p>'
]

{ #category : 'tests' }
EbiosRMTexteEnrichiTest >> testHtmlEchappe [

	self assert: (self html: '<script> & "x"') equals: '<p>&lt;script&gt; &amp; &quot;x&quot;</p>'
]

{ #category : 'tests' }
EbiosRMTexteEnrichiTest >> testLienCree [

	| r |
	r := EbiosRMTexteEnrichi lier: 'voir la doc' de: (6 to: 11).
	self assert: r first equals: 'voir [la doc](https://)'.
	self assert: (r first copyFrom: r second first to: r second last) equals: 'https://'
]

{ #category : 'tests' }
EbiosRMTexteEnrichiTest >> testLiens [

	self
		assert: (self html: 'Voir [la doc_de_x](https://ex.fr/a_b?x=1&y=2).')
		equals: '<p>Voir <a href="https://ex.fr/a_b?x=1&amp;y=2">la doc_de_x</a>.</p>'.
	self assert: (self html: '[écrire](mailto:a@b.fr)') equals: '<p><a href="mailto:a@b.fr">écrire</a></p>'.
	self assert: (self html: '[x](javascript:alert)') equals: '<p>[x](javascript:alert)</p>'.
	self assert: (EbiosRMTexteEnrichi texteBrutDe: 'Voir [la doc](https://ex.fr)') equals: 'Voir la doc (https://ex.fr)'
]

{ #category : 'tests' }
EbiosRMTexteEnrichiTest >> testLignes [

	self assert: (self html: 'un' , String lf , 'deux' , String lf , String lf , 'trois') equals: '<p>un<br>deux</p>' , String lf , '<p>trois</p>'.
	self assert: (self html: 'un' , String cr , 'deux') equals: '<p>un<br>deux</p>'
]

{ #category : 'tests' }
EbiosRMTexteEnrichiTest >> testLister [

	| r |
	r := EbiosRMTexteEnrichi lister: 'un' , String lf , 'deux' , String lf , 'trois' de: (2 to: 5) numerotee: true.
	self assert: r first equals: '1. un' , String lf , '2. deux' , String lf , 'trois'.
	r := EbiosRMTexteEnrichi lister: r first de: (1 to: 3) numerotee: true.
	self assert: r first equals: 'un' , String lf , '2. deux' , String lf , 'trois'.
	r := EbiosRMTexteEnrichi lister: '1. un' de: (1 to: 0) numerotee: false.
	self assert: r first equals: '- un'.
	r := EbiosRMTexteEnrichi lister: '' de: (1 to: 0) numerotee: false.
	self assert: r first equals: '- '
]

{ #category : 'tests' }
EbiosRMTexteEnrichiTest >> testListes [

	| texte |
	self
		assert: (self html: '- un
suite
* deux
  - sous-point
  1. premier
  2. second
• trois')
		equals: '<ul><li>un<br>suite</li><li>deux<ul><li>sous-point</li></ul><ol><li>premier</li><li>second</li></ol></li><li>trois</li></ul>'.
	"A numbered list starts with 1."
	self assert: (self html: '3. trois') equals: '<p>3. trois</p>'.
	texte := String lf join: #( '- un' '  1. premier' '  2. second' ).
	self assert: (EbiosRMTexteEnrichi texteBrutDe: texte) equals: texte
]
