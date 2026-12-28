"
I am a rating grid of the operational scenarios (activity 4b, EXI_M4_10 to EXI_M4_12, J44): a scale whose levels rate an elementary action, from the point of view of the attacker. #probabilite rates its probability of success (standard and advanced methods), #difficulte its technical difficulty (advanced method); as in the fiche méthode n° 8 of the ANSSI, both have as many levels as the likelihood scale of the study. A new study takes those of its knowledge base (EbiosRMBaseConnaissances).

The threshold (#seuil) of a level of probability is the percentage from which it applies, as an indication. My levels are edited as those of any scale (EbiosRMEditeurGrilles).
"
Class {
	#name : 'EbiosRMGrilleCotation',
	#superclass : 'EbiosRMEchelle',
	#category : 'EbiosRM-Modele',
	#package : 'EbiosRM-Modele'
}

{ #category : 'versions' }
EbiosRMGrilleCotation class >> activite [

	^ '4b'
]

{ #category : 'model' }
EbiosRMGrilleCotation class >> nomType [

	^ 'grille de cotation'
]
