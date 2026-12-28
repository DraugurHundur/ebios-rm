"
I compose the preview of a formatted text typed by the user (see EbiosRMTexteEnrichi): a Text with the bullets of EbiosRMTexteStyle and links underlined, as in the HTML export. A link takes the color of the theme (TextAction), blue in the light theme.

`EbiosRMTexteApercu texteDe: 'Un **mot**'`
"
Class {
	#name : 'EbiosRMTexteApercu',
	#superclass : 'MicRichTextComposer',
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'converting' }
EbiosRMTexteApercu class >> texteDe: aString [

	^ self new asRichText: (EbiosRMTexteEnrichi documentDe: aString)
]

{ #category : 'initialization' }
EbiosRMTexteApercu >> initialize [

	super initialize.
	self textStyler: EbiosRMTexteStyle new
]

{ #category : 'visiting' }
EbiosRMTexteApercu >> visitLink: aLink [

	canvas includeAttribute: TextEmphasis underlined in: [ super visitLink: aLink ]
]
