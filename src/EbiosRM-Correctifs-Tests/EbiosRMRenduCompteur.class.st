"
I count how many times the window is presented, without drawing anything.
"
Class {
	#name : 'EbiosRMRenduCompteur',
	#superclass : 'OSSDL2FormRenderer',
	#instVars : [
		'presentations'
	],
	#category : 'EbiosRM-Correctifs-Tests',
	#package : 'EbiosRM-Correctifs-Tests'
}

{ #category : 'accessing' }
EbiosRMRenduCompteur >> presentations [

	^ presentations ifNil: [ 0 ]
]

{ #category : 'accessing' }
EbiosRMRenduCompteur >> useDeferredUpdates [

	presentations := self presentations + 1
]
