"
I edit the metrics of the criteria of dangerousness (EXI_M3_08, J35): the levels of each EbiosRMCritere of the study, as EbiosRMEditeurEchelles does for the scales.
"
Class {
	#name : 'EbiosRMEditeurCriteres',
	#superclass : 'EbiosRMEditeurEchelles',
	#category : 'EbiosRM-IHM',
	#package : 'EbiosRM-IHM'
}

{ #category : 'accessing' }
EbiosRMEditeurCriteres >> contenusExport [
	"Every criterion, each one a table of its metrics."

	^ self echelles collect: [ :critere |
		  EbiosRMContenuTableau
			  titre: 'Métrique du critère « ' , critere nom , ' »'
			  entetes: #( 'Niveau' 'Intitulé' 'Description' )
			  lignes: (critere niveaux collect: [ :niveau | { niveau valeur printString. niveau libelle. niveau description } ]) ]
]

{ #category : 'accessing' }
EbiosRMEditeurCriteres >> echelles [

	^ etude criteresDangerosite
]

{ #category : 'accessing' }
EbiosRMEditeurCriteres >> libelleChoix [

	^ 'Critère'
]
