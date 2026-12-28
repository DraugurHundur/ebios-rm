Extension { #name : 'SDL_Window' }

{ #category : '*EbiosRM-Correctifs' }
SDL_Window >> ebiosRMSetMinimumSizeW: w h: h [
	"SDL_SetWindowMinimumSize, missing from the bindings of Pharo (J19)."

	^ self ffiCall: #( void SDL_SetWindowMinimumSize ( self , int w , int h ) )
]

{ #category : '*EbiosRM-Correctifs' }
SDL_Window >> ebiosRMGetUsableBounds: index into: aRect [
	"SDL_GetDisplayUsableBounds, missing from the bindings of Pharo (W4). 0: done."

	^ self ffiCall: #( int SDL_GetDisplayUsableBounds ( int index , SDL_Rect* aRect ) )
]

{ #category : '*EbiosRM-Correctifs' }
SDL_Window >> ebiosRMGetBordersTop: top left: left bottom: bottom right: right [
	"SDL_GetWindowBordersSize, missing from the bindings of Pharo (W4). 0: done."

	^ self ffiCall: #( int SDL_GetWindowBordersSize ( self , int* top , int* left , int* bottom , int* right ) )
]
