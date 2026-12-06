Class {
	#name : 'PCRangerRole',
	#superclass : 'CMGameRole',
	#instVars : [
		'household'
	],
	#category : 'PlanetC-Game',
	#package : 'PlanetC-Game'
}

{ #category : 'as yet unclassified' }
PCRangerRole class >> entitiesIn: aModel [
	^ aModel rangers 
]

{ #category : 'as yet unclassified' }
PCRangerRole class >> roleName [
	^ 'Ranger'
]
