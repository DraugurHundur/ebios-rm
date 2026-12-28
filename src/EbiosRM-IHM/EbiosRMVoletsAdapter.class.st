"
I bind an EbiosRMVolets to its Morphic widget.
"
Class {
	#name : 'EbiosRMVoletsAdapter',
	#superclass : 'SpMorphicPanedAdapter',
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'factory' }
EbiosRMVoletsAdapter >> newPanel [

	^ super newPanel
		  layoutPolicy: EbiosRMVoletsDisposition new;
		  yourself
]
