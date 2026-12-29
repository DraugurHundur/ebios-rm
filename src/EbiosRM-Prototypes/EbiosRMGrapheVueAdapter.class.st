"
I bind an EbiosRMGrapheVue to an EbiosRMGrapheMorph (J63).
"
Class {
	#name : 'EbiosRMGrapheVueAdapter',
	#superclass : 'SpMorphicRoassalAdapter',
	#category : 'EbiosRM-Prototypes',
	#package : 'EbiosRM-Prototypes'
}

{ #category : 'factory' }
EbiosRMGrapheVueAdapter >> buildWidget [

	| leCanvas morphe |
	leCanvas := RSCanvas new.
	morphe := EbiosRMGrapheMorph new
		          renderer: RSAthensRenderer new;
		          canvas: leCanvas;
		          whenDeposeDo: [ :elements :point | self presenter deposer: elements en: point ];
		          yourself.
	leCanvas host morph: morphe.
	^ morphe
]
