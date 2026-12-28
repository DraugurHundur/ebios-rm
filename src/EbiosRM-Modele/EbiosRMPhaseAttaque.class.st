"
I am a phase of the typical attack sequence (activity 4a, EXI_M4_03, J41): « Connaître », « Rentrer », « Trouver », « Exploiter » in the example of the guide (v1.5, p. 63). The order of the phases of the study (#phasesAttaque of EbiosRMEtude) is that of the sequence: the attack graphs of workshop 4 draw them as columns.

A new study takes those of its knowledge base (EbiosRMBaseConnaissances); the user may rename, describe, add or delete them. I have no reference: I am chosen by my name.
"
Class {
	#name : 'EbiosRMPhaseAttaque',
	#superclass : 'EbiosRMCategorie',
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMPhaseAttaque class >> activite [

	^ '4a'
]

{ #category : 'model' }
EbiosRMPhaseAttaque class >> nomType [

	^ 'phase de la séquence d''attaque'
]
