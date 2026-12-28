"
I check what the application expects from the Pharo virtual machine and image.

I fail when somebody switches to a version known to be defective.
"
Class {
	#name : 'EbiosRMEnvironnementTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'tests' }
EbiosRMEnvironnementTest >> testGrandsEntiersNegatifsRelusExactement [
	"Virtual machine 10.3.13 silently answers wrong values here (pharo issue 9931, fixed in pharo-vm PR 1066)."

	#( -1152921504606846977 -2305843009213693952 -4611686018427387905 -9223372036854775807 ) do: [ :entier |
		| octets |
		octets := ByteArray new: 8.
		octets signedLongLongAt: 1 put: entier.
		self assert: (octets signedLongLongAt: 1) equals: entier ]
]

{ #category : 'tests' }
EbiosRMEnvironnementTest >> testPharo14 [

	self assert: SystemVersion current major equals: 14
]
