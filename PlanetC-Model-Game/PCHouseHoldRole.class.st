Class {
	#name : 'PCHouseHoldRole',
	#superclass : 'CMGameRole',
	#instVars : [
		'household'
	],
	#category : 'PlanetC-Model-Game',
	#package : 'PlanetC-Model-Game'
}

{ #category : 'as yet unclassified' }
PCHouseHoldRole class >> entitiesIn: aModel [
	^ aModel households 
]

{ #category : 'as yet unclassified' }
PCHouseHoldRole class >> roleName [
	^ 'Household'
]
