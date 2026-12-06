Class {
	#name : 'PCRegeneratedPhase',
	#superclass : 'CMGamePhase',
	#category : 'PlanetC-Game-Phases',
	#package : 'PlanetC-Game',
	#tag : 'Phases'
}

{ #category : 'accessing' }
PCRegeneratedPhase >> canProceed [
	^ true

]

{ #category : 'accessing' }
PCRegeneratedPhase >> name [
	^ game isLastRound
		ifTrue: [ 'ended' ]
		ifFalse: [ 'regenerated' ]

]

{ #category : 'accessing' }
PCRegeneratedPhase >> start [
	game broadcastRegeneration

]
