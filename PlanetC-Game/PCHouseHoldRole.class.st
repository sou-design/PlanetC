Class {
	#name : 'PCHouseHoldRole',
	#superclass : 'CMGameRole',
	#instVars : [
		'household'
	],
	#category : 'PlanetC-Game',
	#package : 'PlanetC-Game'
}

{ #category : 'as yet unclassified' }
PCHouseHoldRole class >> entitiesIn: aModel [
	^ aModel households 
]

{ #category : 'as yet unclassified' }
PCHouseHoldRole class >> roleName [
	^ 'Household'
]
