"
I open a presenter as the only window of the application: no Pharo menu bar, no task bar, no internal title bar. The presenter fills the window of the operating system and follows its size.

Cahier des charges, annexe A, item 1.
"
Class {
	#name : 'EbiosRMFenetre',
	#superclass : 'Object',
	#classInstVars : [
		'unique'
	],
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'opening' }
EbiosRMFenetre class >> executerDansInterface: aBlock [
	"Answer the value of aBlock, evaluated in the UI process. Morphic is not thread-safe: a window built or laid out by another process, such as the script given on the command line, while the UI process draws it, shows the rows of its tables in a random order (J07). The calling process waits for the result."

	| interface resultat fait |
	interface := UIManager default uiProcess.
	(interface isNil or: [ interface == Processor activeProcess ]) ifTrue: [ ^ aBlock value ].
	fait := Semaphore new.
	UIManager default defer: [ [ resultat := aBlock value ] ensure: [ fait signal ] ].
	fait wait.
	^ resultat
]

{ #category : 'opening' }
EbiosRMFenetre class >> ouvrir: aPresenter [
	"Open aPresenter as the only window, from any process."

	^ self executerDansInterface: [
		  | fenetre |
		  MenubarMorph showMenubar: false.
		  TaskbarMorph showTaskbar: false.
		  World systemWindows do: [ :each | each delete ].
		  fenetre := aPresenter open.
		  fenetre window openFullscreen.
		  unique := fenetre.
		  self habiller.
		  fenetre ]
]

{ #category : 'private' }
EbiosRMFenetre class >> fenetreDuSysteme [
	"The window of the operating system, or nil without screen."

	^ World worldState worldRenderer ifNotNil: [ :rendu | (rendu respondsTo: #osWindow) ifTrue: [ rendu osWindow ] ifFalse: [ nil ] ]
]

{ #category : 'opening' }
EbiosRMFenetre class >> titre: unTexte de: uneFenetre [
	"The only window of the application has no title bar of its own: its title is that of the window of the system, seen in the task bar (J55). Nothing for another window, such as those of the development image."

	(uneFenetre notNil and: [ uneFenetre == unique ]) ifFalse: [ ^ self ].
	self fenetreDuSysteme ifNotNil: [ :native | native title: unTexte ]
]

{ #category : 'opening' }
EbiosRMFenetre class >> habiller [
	"Give the window of the system the title and the icon of the application: at the opening, and each time Pharo makes a new window (EbiosRMDeploiement class>>#surveillerNouvelleFenetre)."

	unique ifNil: [ ^ self ].
	self titre: unique title de: unique.
	self fenetreDuSysteme ifNotNil: [ :native | native icon: EbiosRMIcone forme ]
]
