"
I am the theme of the closed application: PharoLightTheme, without the window menu (the ▼ of the title bars), which offers « About » Pharo, « Open as external window », « Create window group »… (found in J19).
"
Class {
	#name : 'EbiosRMTheme',
	#superclass : 'PharoLightTheme',
	#category : 'EbiosRM-Deploiement',
	#package : 'EbiosRM-Deploiement'
}

{ #category : 'accessing' }
EbiosRMTheme class >> themeName [

	^ 'EBIOS RM'
]

{ #category : 'morph creation' }
EbiosRMTheme >> createMenuBoxFor: aSystemWindow [
	"No window menu: an invisible button, without action, takes its place (the window still sends it #labelGraphic:)."

	^ MultistateButtonMorph new
		  extent: 0 @ 0;
		  enabled: false;
		  visible: false;
		  yourself
]
