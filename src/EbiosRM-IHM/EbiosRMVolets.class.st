"
I am the layout of the main window: the tree on the left takes a share of the width (#positionOfSlider:), but never more than 400 points, until the user moves the bar. With a fixed width, a small window left too little room to the pages (W3).
"
Class {
	#name : 'EbiosRMVolets',
	#superclass : 'SpPanedLayout',
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'specs' }
EbiosRMVolets >> adapterName [

	^ #EbiosRMVoletsAdapter
]
