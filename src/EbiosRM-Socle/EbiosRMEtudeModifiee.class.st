"
I tell that an action was done, undone or redone, so that the screens can be refreshed.
"
Class {
	#name : 'EbiosRMEtudeModifiee',
	#superclass : 'Announcement',
	#instVars : [
		'action'
	],
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'instance creation' }
EbiosRMEtudeModifiee class >> action: uneAction [

	^ self new setAction: uneAction
]

{ #category : 'accessing' }
EbiosRMEtudeModifiee >> action [

	^ action
]

{ #category : 'initialization' }
EbiosRMEtudeModifiee >> setAction: uneAction [

	action := uneAction
]
