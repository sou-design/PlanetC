Class {
	#name : 'PCGameMasterRole',
	#superclass : 'CMGameRole',
	#category : 'PlanetC-Game',
	#package : 'PlanetC-Game'
}

{ #category : 'testing' }
PCGameMasterRole class >> isGameMaster [
	^ true

]

{ #category : 'as yet unclassified' }
PCGameMasterRole class >> roleName [
	^ 'GameMaster'
]
