"
I build a large fictitious study (J56), to measure the application on more than 1 000 elements typed by the user: the example of the guide, then hundreds of elements with links, levels and long texts, in the proportions of a real study of a large organisation. Nothing in it is random: each run gives the same study.
"
Class {
	#name : 'EbiosRMExempleGrand',
	#superclass : 'Object',
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'examples' }
EbiosRMExempleGrand class >> etude [
	"About 1 500 elements, bases included."

	| etude |
	etude := EbiosRMExempleBiotech atelier5.
	etude journal executer: 'Grande étude' pendant: [
		etude nom: 'Grande étude fictive'.
		self perimetreDans: etude.
		self socleDans: etude.
		self sourcesDans: etude.
		self ecosystemeDans: etude.
		self scenariosDans: etude.
		self scenariosOperationnelsDans: etude ].
	etude ajouterRisquesManquants.
	etude journal executer: 'Grande étude, mesures' pendant: [ self mesuresDans: etude ].
	etude changerMethodeVraisemblance: 'avancee'.
	^ etude
]

{ #category : 'private' }
EbiosRMExempleGrand class >> phrase: unNombre [

	^ 'Description fictive n° ' , unNombre printString , ', assez longue pour tenir sur deux ou trois lignes dans une cellule, comme celles que l''on écrit dans une étude réelle.'
]

{ #category : 'private' }
EbiosRMExempleGrand class >> perimetreDans: etude [

	| gravite |
	gravite := etude echelleDe: 'gravite'.
	1 to: 4 do: [ :i | etude ajouter: (EbiosRMMission libelle: 'Mission fictive ' , i printString description: (self phrase: i)) dans: #missions ].
	1 to: 40 do: [ :i |
		etude
			ajouter: ((EbiosRMValeurMetier libelle: 'Valeur métier fictive ' , i printString nature: (#( 'Processus' 'Information' ) atWrap: i))
					 missions: { (etude missions atWrap: i) };
					 description: (self phrase: i);
					 yourself)
			dans: #valeursMetier ].
	1 to: 120 do: [ :i |
		etude
			ajouter: ((EbiosRMBienSupport libelle: 'Bien support fictif ' , i printString description: (self phrase: i) proprietaire: 'Service ' , (i \\ 9) printString)
					 valeursMetier: { (etude valeursMetier atWrap: i). (etude valeursMetier atWrap: i + 7) };
					 yourself)
			dans: #biensSupports ].
	1 to: 120 do: [ :i |
		| evenement |
		evenement := etude ajouter: (EbiosRMEvenementRedoute libelle: 'Événement redouté fictif ' , i printString valeurMetier: (etude valeursMetier atWrap: i)) dans: #evenementsRedoutes.
		evenement
			impacts: { 'Impacts financiers'. 'Impacts juridiques' };
			gravite: (gravite niveaux atWrap: i);
			justification: (self phrase: i) ]
]

{ #category : 'private' }
EbiosRMExempleGrand class >> socleDans: etude [

	| referentiel |
	referentiel := etude ajouter: (EbiosRMReferentiel libelle: 'Référentiel fictif' type: 'Règles de sécurité internes') dans: #referentiels.
	1 to: 150 do: [ :i | (referentiel ajouterExigence: 'Exigence fictive ' , i printString) respectee: i \\ 3 > 0; justification: (self phrase: i) ]
]

{ #category : 'private' }
EbiosRMExempleGrand class >> sourcesDans: etude [

	1 to: 20 do: [ :i |
		| source |
		source := etude ajouter: (EbiosRMSourceRisque libelle: 'Source fictive ' , i printString categorie: (etude categoriesSources atWrap: i)) dans: #sourcesRisque.
		1 to: 2 do: [ :j |
			(etude ajouter: (EbiosRMCouple source: source objectif: 'Objectif visé fictif ' , i printString , '.' , j printString categorie: (etude categoriesObjectifs atWrap: i + j)) dans: #couples)
				motivation: 'Importante';
				ressources: (#( 'Modérée' 'Significative' 'Importante' ) atWrap: i);
				activite: 'Modérée';
				priorite: (j = 1 ifTrue: [ 'P1' ] ifFalse: [ nil ]);
				evenements: { (etude evenementsRedoutes atWrap: i * 3) } ] ]
]

{ #category : 'private' }
EbiosRMExempleGrand class >> ecosystemeDans: etude [

	1 to: 50 do: [ :i |
		| partie |
		partie := etude ajouter: (EbiosRMPartiePrenante libelle: 'Partie prenante fictive ' , i printString categorie: (etude categoriesPartiesPrenantes atWrap: i)) dans: #partiesPrenantes.
		etude criteresDangerosite doWithIndex: [ :critere :k | partie niveau: (critere niveaux atWrap: i + k) pour: critere ].
		partie
			critique: i \\ 5 = 0;
			justification: (self phrase: i) ]
]

{ #category : 'private' }
EbiosRMExempleGrand class >> scenariosDans: etude [
	"Twenty scenarios of two paths of three events."

	((etude couples select: [ :c | c retenu ]) last: 20) doWithIndex: [ :couple :i |
		| scenario |
		scenario := etude ajouter: ((EbiosRMScenarioStrategique libelle: 'Scénario stratégique fictif ' , i printString couple: couple) description: (self phrase: i); yourself) dans: #scenariosStrategiques.
		1 to: 2 do: [ :j |
			| chemin |
			chemin := scenario ajouter: (EbiosRMCheminAttaque libelle: 'Chemin fictif ' , i printString , '.' , j printString) dans: #chemins.
			chemin ajouter: (EbiosRMEvenementStrategique libelle: 'Compromission d''un accès' partiePrenante: (etude partiesPrenantes atWrap: i * 2 + j)) dans: #evenements.
			chemin ajouter: (EbiosRMEvenementStrategique libelle: 'Rebond' partiePrenante: (etude partiesPrenantes atWrap: i * 2 + j + 9)) dans: #evenements.
			chemin ajouter: (EbiosRMEvenementStrategique libelle: 'Atteinte de la valeur métier' evenementRedoute: (etude evenementsRedoutes atWrap: i * 3 + j)) dans: #evenements ] ]
]

{ #category : 'private' }
EbiosRMExempleGrand class >> scenariosOperationnelsDans: etude [
	"One per path of the fictitious scenarios: ten actions, two ways that meet, two operating modes."

	| probabilite difficulte |
	probabilite := etude grilleCotation: 'probabilite'.
	difficulte := etude grilleCotation: 'difficulte'.
	(etude scenariosStrategiques last: 20) do: [ :ss |
		ss chemins do: [ :chemin |
			| so actions |
			so := etude ajouter: ((EbiosRMScenarioOperationnel libelle: 'Scénario opérationnel de ' , chemin libelle) chemin: chemin scenario: ss; yourself) dans: #scenariosOperationnels.
			actions := (1 to: 10) collect: [ :i |
				           | action |
				           action := so
					                     ajouter: (EbiosRMActionScenario
							                      libelle: 'Action fictive ' , i printString
							                      action: (etude actionsElementaires atWrap: i * 4)
							                      bienSupport: (etude biensSupports atWrap: i * 11))
					                     dans: #actions.
				           action
					           probabilite: (probabilite niveaux atWrap: i);
					           difficulte: (difficulte niveaux atWrap: i + 1).
				           action ].
			#( #( 3 1 ) #( 4 2 ) #( 5 3 4 ) #( 6 5 ) #( 7 6 ) #( 8 7 ) #( 9 8 ) #( 10 9 ) ) do: [ :lien |
				so predecesseursDe: (actions at: lien first) sont: (lien allButFirst collect: [ :n | actions at: n ]) ].
			so mener: actions last aLObjectif: true.
			#( #( 1 3 5 6 7 8 9 10 ) #( 2 4 5 6 7 8 9 10 ) ) doWithIndex: [ :numeros :i |
				so ajouter: ((EbiosRMModeOperatoire libelle: 'Mode fictif ' , i printString) actions: (numeros collect: [ :n | actions at: n ]); yourself) dans: #modes ] ] ]
]

{ #category : 'private' }
EbiosRMExempleGrand class >> mesuresDans: etude [

	1 to: 60 do: [ :i |
		etude
			ajouter: ((EbiosRMMesure libelle: 'Mesure fictive ' , i printString , ' du plan de traitement')
					 categorie: (EbiosRMMesure categories atWrap: i);
					 risques: { (etude risques atWrap: i). (etude risques atWrap: i + 5) };
					 responsable: 'Service ' , (i \\ 9) printString;
					 cout: '++';
					 echeance: i \\ 12 + 1;
					 yourself)
			dans: #mesures ]
]
