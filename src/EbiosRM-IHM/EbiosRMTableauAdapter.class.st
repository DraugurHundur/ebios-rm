"
I bind an EbiosRMTableau to its Morphic widget.
"
Class {
	#name : 'EbiosRMTableauAdapter',
	#superclass : 'SpMorphicTableAdapter',
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'factory' }
EbiosRMTableauAdapter >> buildWidget [
	"The alternate colours are set here: #alternateRowsColor of the presenter reaches only its first widget, and a table shown again in another layout lost them (J44). The same for the search by typing: #disableSearch before the widget is built has no effect in Spec, and what was typed on a row opened a search field under the table (bugs-amont/019)."

	widget := EbiosRMTableauMorph new
		          hResizing: #spaceFill;
		          vResizing: #spaceFill;
		          intercellSpacing: self class intercellSpacing;
		          dragEnabled: self dragEnabled;
		          dropEnabled: self dropEnabled;
		          yourself.
	self addModelTo: widget.
	widget alternateRowsColor: true.
	self updateSearch.
	^ widget
]

{ #category : 'factory' }
EbiosRMTableauAdapter >> newDataSource [

	^ EbiosRMTableauSource new
		  model: self model;
		  yourself
]
