"
I test the consistency checks of a study (J55): nothing on the example of the guide, then one inconsistency at a time.
"
Class {
	#name : 'EbiosRMCoherenceEtudeTest',
	#superclass : 'TestCase',
	#instVars : [
		'etude'
	],
	#category : 'EbiosRM-Modele-Tests',
	#package : 'EbiosRM-Modele-Tests'
}

{ #category : 'private' }
EbiosRMCoherenceEtudeTest >> apres: unBloc controle: unNom donne: desTextes [
	"unBloc changes the study; the check then says exactly desTextes. The change is undone."

	etude journal executer: 'Essai' pendant: unBloc.
	self assert: ((EbiosRMCoherenceEtude de: etude) perform: unNom) equals: desTextes.
	etude journal annuler
]

{ #category : 'running' }
EbiosRMCoherenceEtudeTest >> setUp [

	super setUp.
	etude := EbiosRMExempleBiotech atelier5
]

{ #category : 'tests' }
EbiosRMCoherenceEtudeTest >> testActions [
	"SO1: 8 (Rentrer) after 11 (Exploiter)."

	| so1 |
	so1 := etude scenariosOperationnels first.
	self
		apres: [ (so1 actions at: 8) predecesseurs: { (so1 actions at: 11) } ]
		controle: #actions
		donne: #( 'SO1 : l''action 8 (Rentrer) suit l''action 11 (Exploiter), d''une phase plus avancée.' )
]

{ #category : 'tests' }
EbiosRMCoherenceEtudeTest >> testCadre [

	self apres: [ etude cycleOperationnel: 48 ] controle: #cadre donne: #( 'Le cycle opérationnel (48 mois) est plus long que le cycle stratégique (36 mois).' ).
	self apres: [ etude cycleOperationnel: nil ] controle: #cadre donne: #(  )
]

{ #category : 'tests' }
EbiosRMCoherenceEtudeTest >> testCibles [
	"P3 of the example has targets."

	| partie critere faible fort |
	partie := etude partiesPrenantes detect: [ :p | p aDesCibles ].
	critere := etude criteresDangerosite detect: [ :c | c estExposition not and: [ (partie niveauPour: c) valeur > 1 ] ].
	fort := (partie niveauPour: critere) valeur.
	faible := critere niveau: 1.
	self
		apres: [ partie cible: faible pour: critere ]
		controle: #mesuresEcosysteme
		donne: { (partie reference , ' : niveau cible qui augmente la dangerosité : ' , critere nom , ' ' , fort printString , ' → 1.') }.
	self
		apres: [ partie dangerositeForcee: 0.01 ]
		controle: #mesuresEcosysteme
		donne: { (partie reference , ' : dangerosité résiduelle plus haute que l''initiale, forcée en 3a.') }
]

{ #category : 'tests' }
EbiosRMCoherenceEtudeTest >> testExempleDuGuide [
	"Nothing to say on the example, nor on a new study."

	#( #cadre #scenarios #mesuresEcosysteme #actions #grilles #strategies ) do: [ :nom |
		self assert: ((EbiosRMCoherenceEtude de: etude) perform: nom) isEmpty.
		self assert: ((EbiosRMCoherenceEtude de: EbiosRMSession nouvelle etude) perform: nom) isEmpty ]
]

{ #category : 'tests' }
EbiosRMCoherenceEtudeTest >> testGrilles [

	| probabilite |
	probabilite := etude grilleCotation: 'probabilite'.
	self
		apres: [ (probabilite niveau: 3) seuil: 10 ]
		controle: #grilles
		donne: { ('Grille « ' , probabilite nom , ' » : les seuils ne croissent pas d''un niveau au suivant.') }.
	etude croiser: (probabilite niveau: 4) difficulte: ((etude grilleCotation: 'difficulte') niveau: 1) donne: ((etude echelleDe: 'vraisemblance') niveau: 1).
	self assert: (EbiosRMCoherenceEtude de: etude) grilles equals: #( 'Croisement : Pr4 × Diff1 donne moins que Pr3 × Diff1.' )
]

{ #category : 'tests' }
EbiosRMCoherenceEtudeTest >> testMesuresEcosysteme [

	| mesure autre |
	mesure := etude mesuresEcosysteme first.
	autre := etude cheminsAttaque detect: [ :c | (c partiesPrenantes identityIncludes: mesure partiePrenante) not ].
	self
		apres: [ mesure chemins: { autre } ]
		controle: #mesuresEcosysteme
		donne: { (mesure reference , ' : ' , autre reference , ' ne passe pas par ' , mesure partiePrenante reference , '.') }.
	etude journal executer: 'Essai' pendant: [ (etude mesuresEcosysteme copy) do: [ :m | etude retirer: m de: #mesuresEcosysteme ] ].
	self assert: ((EbiosRMCoherenceEtude de: etude) mesuresEcosysteme first beginsWith: 'Parties prenantes critiques sans mesure : ').
	self assert: ((EbiosRMCoherenceEtude de: etude) mesuresEcosysteme second endsWith: ' : un niveau cible, mais aucune mesure pour l''atteindre.')
]

{ #category : 'tests' }
EbiosRMCoherenceEtudeTest >> testScenarios [

	| ss1 ca1 |
	ss1 := etude scenariosStrategiques first.
	ca1 := ss1 chemins first.
	self apres: [ ss1 ajouter: (EbiosRMCheminAttaque libelle: 'Vide') dans: #chemins ] controle: #scenarios donne: #( 'CA6 : aucun événement.' ).
	self
		apres: [ etude ajouter: (EbiosRMScenarioStrategique libelle: 'Vide' couple: ss1 couple) dans: #scenariosStrategiques ]
		controle: #scenarios
		donne: #( 'SS3 : aucun chemin d''attaque.' ).
	self
		apres: [ ca1 evenements last partiePrenante: etude partiesPrenantes first ]
		controle: #scenarios
		donne: #( 'CA1 : n''atteint aucun événement redouté ; il ne compte pas dans la gravité de son scénario.' ).
	self
		apres: [ ca1 ajouter: ((EbiosRMEvenementStrategique libelle: 'Suite') partiePrenante: etude partiesPrenantes first; yourself) dans: #evenements ]
		controle: #scenarios
		donne: #( 'CA1 : continue après son dernier événement redouté ; vérifiez l''ordre.' ).
	self
		apres: [ ca1 evenements: { (ca1 ajouter: (EbiosRMEvenementStrategique libelle: 'Flou') dans: #evenements) } , (ca1 evenements allButLast) ]
		controle: #scenarios
		donne: #( 'CA1 : sans partie prenante ni événement redouté : « Flou ».' ).
	self
		apres: [ (etude couples detect: [ :c | c retenu not ]) priorite: 'P3' ]
		controle: #scenarios
		donne: { ((etude couples detect: [ :c | c retenu not ]) designationCourte , ' : retenu en 2c, sans scénario stratégique.') }
]

{ #category : 'tests' }
EbiosRMCoherenceEtudeTest >> testStrategies [

	| g v |
	g := etude echelleDe: 'gravite'.
	v := etude echelleDe: 'vraisemblance'.
	etude donner: EbiosRMStrategie acceptable aLaCaseGravite: (g niveau: 4) vraisemblance: (v niveau: 4).
	self assert: (EbiosRMCoherenceEtude de: etude) strategies equals: #( 'La case G4 × V4 est mieux acceptée que G3 × V4, moins grave ou moins vraisemblable.' )
]
