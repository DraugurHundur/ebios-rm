"
I am the adapter of the text fields of a form.

I hide the arrow that the Pharo field draws by itself: it is cut at the top, and EbiosRMSelecteur has its own button.
"
Class {
	#name : 'EbiosRMChampSelecteurAdapter',
	#superclass : 'SpMorphicTextInputFieldAdapter',
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'widget API' }
EbiosRMChampSelecteurAdapter >> bindKeyCombination: aShortcut toAction: aBlock [
	"Bind on the text area itself: it has the focus, and its own shortcuts (Ctrl+Z) would win."

	self widgetDo: [ :w | w textArea bindKeyCombination: aShortcut toAction: aBlock ]
]

{ #category : 'factory' }
EbiosRMChampSelecteurAdapter >> buildWidget [

	^ super buildWidget
		  withoutDropListButton;
		  yourself
]
