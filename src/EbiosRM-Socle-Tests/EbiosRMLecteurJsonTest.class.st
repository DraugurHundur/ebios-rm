"
I test that the reader accepts JSON, and only JSON.
"
Class {
	#name : 'EbiosRMLecteurJsonTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Socle-Tests',
	#package : 'EbiosRM-Socle-Tests'
}

{ #category : 'tests' }
EbiosRMLecteurJsonTest >> testLireJson [

	| lu |
	lu := EbiosRMLecteurJson lire: ' {"a" : [1, -2.5, 1e3, true, false, null, "é\n"], "b":{}, "c":[]} '.
	self assert: (lu at: 'a') equals: {
			1.
			-2.5.
			1000.
			true.
			false.
			nil.
			('é' , String lf) }.
	self assert: (lu at: 'b') isEmpty.
	self assert: (lu at: 'c') isEmpty
]

{ #category : 'tests' }
EbiosRMLecteurJsonTest >> testRefuserLeReste [
	"STON would create objects, share references or ignore the end."

	#( 'Object' 'OrderedCollection[1]' '[Date["2026-12-14"]]' '{"a":Point[1,2]}' '#symbole' '[1,@1]' '''texte''' '"a":1' '[1,2' '[1] 2' '{"a":1,"a":2}'
	   '{1:2}' '"abc' '' ) do: [ :each | self should: [ EbiosRMLecteurJson lire: each ] raise: Error description: each ].
	self should: [ EbiosRMLecteurJson lire: (String new: 100000 withAll: $[) ] raise: STONReaderError
]
