"
I am an attribute of the study model. Every assignment goes through EbiosRMElement>>#attribut:ecrire:, so that the journal can undo it: the compiler guarantees that no write is forgotten.

Reading costs the same as for an ordinary instance variable.

	EbiosRMElement << #EbiosRMValeurMetier slots: { #nom => EbiosRMAttribut }

Lists and strings are copied and made read-only when stored. To change a list, store a new one.
"
Class {
	#name : 'EbiosRMAttribut',
	#superclass : 'IndexedSlot',
	#category : 'EbiosRM-Socle',
	#package : 'EbiosRM-Socle'
}

{ #category : 'code generation' }
EbiosRMAttribut >> emitStore: aMethodBuilder [
	"Generate: self attribut: index ecrire: <top of the stack>. The answered value stays on the stack."

	| temp |
	temp := '0valeurAEcrire'.
	aMethodBuilder
		addTemp: temp;
		storeTemp: temp;
		popTop;
		pushReceiver;
		pushLiteral: index;
		pushTemp: temp;
		send: #attribut:ecrire:
]

{ #category : 'meta-object-protocol' }
EbiosRMAttribut >> write: aValue to: anObject [

	^ anObject attribut: index ecrire: aValue
]
