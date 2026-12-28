"
I am a vertical lane between two columns of a laid out attack graph: the links that bend there. I know the heights where my links come from the left and leave to the right, to count my crossings with another lane.
"
Class {
	#name : 'EbiosRMGrapheCanal',
	#superclass : 'Object',
	#instVars : [
		'gauches',
		'droites',
		'segments'
	],
	#category : 'EbiosRM-Cartographies',
	#package : 'EbiosRM-Cartographies'
}

{ #category : 'instance creation' }
EbiosRMGrapheCanal class >> gauches: desY droites: dAutresY segments: desSegments [

	^ self new
		  setGauches: desY droites: dAutresY segments: desSegments;
		  yourself
]

{ #category : 'accessing' }
EbiosRMGrapheCanal >> bas [

	^ (gauches , droites) max
]

{ #category : 'computing' }
EbiosRMGrapheCanal >> croisementsAGaucheDe: unCanal [
	"Crossings if I am to the left of unCanal: my segments to the right cross its vertical, its segments from the left cross mine."

	^ (droites count: [ :y | unCanal traverse: y ]) + (unCanal gauches count: [ :y | self traverse: y ])
]

{ #category : 'accessing' }
EbiosRMGrapheCanal >> droites [

	^ droites
]

{ #category : 'accessing' }
EbiosRMGrapheCanal >> gauches [

	^ gauches
]

{ #category : 'accessing' }
EbiosRMGrapheCanal >> haut [

	^ (gauches , droites) min
]

{ #category : 'accessing' }
EbiosRMGrapheCanal >> milieu [

	^ (gauches , droites) sum / (gauches size + droites size)
]

{ #category : 'accessing' }
EbiosRMGrapheCanal >> segments [

	^ segments
]

{ #category : 'initialization' }
EbiosRMGrapheCanal >> setGauches: desY droites: dAutresY segments: desSegments [

	gauches := desY.
	droites := dAutresY.
	segments := desSegments
]

{ #category : 'testing' }
EbiosRMGrapheCanal >> traverse: y [
	"Whether my vertical passes through the height y, ends excluded."

	^ y > self haut and: [ y < self bas ]
]
