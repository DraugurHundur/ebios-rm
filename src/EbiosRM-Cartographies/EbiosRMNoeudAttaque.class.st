"
I am a node of an attack graph: an elementary action, the risk source at the start, or the targeted objective at the end.

An action belongs to a phase of the attack sequence (1 Connaître, 2 Rentrer, 3 Trouver, 4 Exploiter) and may be rated with a probability of success and a technical difficulty (fiche méthode 8). When I have several predecessors, my operator tells whether one of them is enough (#ou, the default) or whether all are needed (#et).

The graph computes my cumulated indices: see EbiosRMGrapheAttaque>>#cumuler.
"
Class {
	#name : 'EbiosRMNoeudAttaque',
	#superclass : 'Object',
	#instVars : [
		'libelle',
		'phase',
		'nature',
		'operateur',
		'probabilite',
		'difficulte',
		'probabiliteCumulee',
		'difficulteCumulee',
		'objet',
		'critique',
		'estompe'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'instance creation' }
EbiosRMNoeudAttaque class >> action: aString phase: anInteger [

	^ self new
		  libelle: aString;
		  phase: anInteger;
		  yourself
]

{ #category : 'instance creation' }
EbiosRMNoeudAttaque class >> objectif: aString [

	^ self new
		  libelle: aString;
		  nature: #objectif;
		  yourself
]

{ #category : 'instance creation' }
EbiosRMNoeudAttaque class >> source: aString [

	^ self new
		  libelle: aString;
		  phase: 1;
		  nature: #source;
		  yourself
]

{ #category : 'accessing' }
EbiosRMNoeudAttaque >> difficulte [

	^ difficulte
]

{ #category : 'accessing' }
EbiosRMNoeudAttaque >> difficulte: anInteger [

	difficulte := anInteger
]

{ #category : 'accessing' }
EbiosRMNoeudAttaque >> difficulteCumulee [

	^ difficulteCumulee
]

{ #category : 'accessing' }
EbiosRMNoeudAttaque >> difficulteCumulee: anInteger [

	difficulteCumulee := anInteger
]

{ #category : 'testing' }
EbiosRMNoeudAttaque >> estAction [

	^ self nature = #action
]

{ #category : 'testing' }
EbiosRMNoeudAttaque >> estEt [

	^ self operateur = #et
]

{ #category : 'testing' }
EbiosRMNoeudAttaque >> estObjectif [

	^ self nature = #objectif
]

{ #category : 'testing' }
EbiosRMNoeudAttaque >> estSource [

	^ self nature = #source
]

{ #category : 'initialization' }
EbiosRMNoeudAttaque >> initialize [

	super initialize.
	nature := #action.
	operateur := #ou
]

{ #category : 'accessing' }
EbiosRMNoeudAttaque >> libelle [

	^ libelle
]

{ #category : 'accessing' }
EbiosRMNoeudAttaque >> libelle: aString [

	libelle := aString
]

{ #category : 'accessing' }
EbiosRMNoeudAttaque >> nature [
	"#action, #source or #objectif."

	^ nature
]

{ #category : 'accessing' }
EbiosRMNoeudAttaque >> nature: aSymbol [

	nature := aSymbol
]

{ #category : 'accessing' }
EbiosRMNoeudAttaque >> objet [
	"The object of the application that I show, given back on a click."

	^ objet
]

{ #category : 'accessing' }
EbiosRMNoeudAttaque >> objet: anObject [

	objet := anObject
]

{ #category : 'accessing' }
EbiosRMNoeudAttaque >> operateur [
	"#ou or #et: how my predecessors combine."

	^ operateur
]

{ #category : 'accessing' }
EbiosRMNoeudAttaque >> operateur: aSymbol [

	operateur := aSymbol
]

{ #category : 'accessing' }
EbiosRMNoeudAttaque >> phase [
	"Index of my phase in the attack sequence. The objective takes the last one."

	^ phase
]

{ #category : 'accessing' }
EbiosRMNoeudAttaque >> phase: anInteger [

	phase := anInteger
]

{ #category : 'printing' }
EbiosRMNoeudAttaque >> printOn: aStream [

	aStream nextPutAll: libelle asString
]

{ #category : 'accessing' }
EbiosRMNoeudAttaque >> probabilite [

	^ probabilite
]

{ #category : 'accessing' }
EbiosRMNoeudAttaque >> probabilite: anInteger [

	probabilite := anInteger
]

{ #category : 'accessing' }
EbiosRMNoeudAttaque >> probabiliteCumulee [

	^ probabiliteCumulee
]

{ #category : 'accessing' }
EbiosRMNoeudAttaque >> probabiliteCumulee: anInteger [

	probabiliteCumulee := anInteger
]

{ #category : 'accessing' }
EbiosRMNoeudAttaque >> probabilite: p difficulte: d [

	probabilite := p.
	difficulte := d
]

{ #category : 'testing' }
EbiosRMNoeudAttaque >> estCritique [
	"Whether I am one of the most critical actions (EXI_M4_17, J46)."

	^ critique = true
]

{ #category : 'accessing' }
EbiosRMNoeudAttaque >> critique: aBoolean [

	critique := aBoolean
]

{ #category : 'testing' }
EbiosRMNoeudAttaque >> estEstompe [
	"Whether I am outside the operating mode shown: written in grey."

	^ estompe = true
]

{ #category : 'accessing' }
EbiosRMNoeudAttaque >> estompe: aBoolean [

	estompe := aBoolean
]
