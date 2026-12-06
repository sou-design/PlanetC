Class {
	#name : 'PCRangerRole',
	#superclass : 'CMGameRole',
	#instVars : [
		'household'
	],
	#category : 'PlanetC-Model-Game',
	#package : 'PlanetC-Model-Game'
}

{ #category : 'as yet unclassified' }
PCRangerRole class >> entitiesIn: aModel [
	^ aModel rangers 
]

{ #category : 'as yet unclassified' }
PCRangerRole class >> roleName [
	^ 'Ranger'
]
