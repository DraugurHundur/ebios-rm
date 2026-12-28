"
I test the theme of the closed application: a window opened with it has no window menu.
"
Class {
	#name : 'EbiosRMThemeTest',
	#superclass : 'TestCase',
	#category : 'EbiosRM-Deploiement-Tests',
	#package : 'EbiosRM-Deploiement-Tests'
}

{ #category : 'tests' }
EbiosRMThemeTest >> testSansMenuDeFenetre [
	"A Spec window opened with the theme: its menu box neither shows nor acts."

	| ancien fenetre boite |
	ancien := UITheme current.
	[
	UITheme current: EbiosRMTheme new.
	fenetre := SpLabelPresenter new
		           label: 'Essai';
		           open.
	boite := fenetre window instVarNamed: #menuBox.
	self deny: boite visible.
	self deny: boite enabled.
	self assert: boite width equals: 0 ] ensure: [
		fenetre ifNotNil: [ fenetre close ].
		UITheme current: ancien ]
]
