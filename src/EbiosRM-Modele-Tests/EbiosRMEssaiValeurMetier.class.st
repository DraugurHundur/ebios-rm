"
I am a business asset of EbiosRMEssaiModeleEtude: my supporting assets belong to me.
"
Class {
	#name : 'EbiosRMEssaiValeurMetier',
	#superclass : 'EbiosRMObjet',
	#instVars : [
		'#biens => EbiosRMAttribut'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'model' }
EbiosRMEssaiValeurMetier class >> composants [

	^ #( #biens )
]

{ #category : 'model' }
EbiosRMEssaiValeurMetier class >> prefixe [

	^ 'VM'
]

{ #category : 'model' }
EbiosRMEssaiValeurMetier class >> nomType [

	^ 'valeur métier'
]

{ #category : 'model' }
EbiosRMEssaiValeurMetier class >> estFeminin [

	^ true
]

{ #category : 'accessing' }
EbiosRMEssaiValeurMetier >> biens [

	^ biens
]

{ #category : 'accessing' }
EbiosRMEssaiValeurMetier >> biens: aValue [

	biens := aValue
]

{ #category : 'versions' }
EbiosRMEssaiValeurMetier class >> activite [

	^ '1b'
]
