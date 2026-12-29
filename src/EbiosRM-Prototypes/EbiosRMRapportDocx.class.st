"
I write the report of a study as a Word document (prototype of J64): the same parts and pieces as EbiosRMRapport, given to an EbiosRMExportDocx.
"
Class {
	#name : 'EbiosRMRapportDocx',
	#superclass : 'EbiosRMRapport',
	#category : 'EbiosRM-Prototypes',
	#package : 'EbiosRM-Prototypes'
}

{ #category : 'writing' }
EbiosRMRapportDocx >> docx [

	^ self html
]

{ #category : 'private' }
EbiosRMRapportDocx >> nouvelExport [

	^ (EbiosRMExportDocx titre: self titre mention: (self etude mention ifNil: [ '' ]) version: self etude version)
		  date: date;
		  avecSommaire: self presentation;
		  yourself
]
