"
I am the superclass of the tests that open a window.

A test changes the window from its own process: at the same priority, the interface could take over in the middle and draw it half done. That gave « index out of range » in the tabs (once in J47, then each time in J49, which closed the image), and the unstable testApercuDessous (J29 to J51). One priority higher, the interface only runs when the test waits for it, or runs a cycle itself.
"
Class {
	#name : 'EbiosRMTestFenetre',
	#superclass : 'TestCase',
	#category : 'EbiosRM-IHM-Tests',
	#package : 'EbiosRM-IHM-Tests'
}

{ #category : 'testing' }
EbiosRMTestFenetre class >> isAbstract [

	^ self == EbiosRMTestFenetre
]

{ #category : 'running' }
EbiosRMTestFenetre >> runCase [

	| processus priorite |
	processus := Processor activeProcess.
	priorite := processus priority.
	processus priority: priorite + 1.
	[ super runCase ] ensure: [ processus priority: priorite ]
]
