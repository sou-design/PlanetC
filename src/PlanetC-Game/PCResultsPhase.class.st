Class {
	#name : 'PCResultsPhase',
	#superclass : 'CMGamePhase',
	#category : 'PlanetC-Game-Phases',
	#package : 'PlanetC-Game',
	#tag : 'Phases'
}

{ #category : 'accessing' }
PCResultsPhase >> canProceed [
	^ true

]

{ #category : 'accessing' }
PCResultsPhase >> name [
	^ 'ready'

]

{ #category : 'accessing' }
PCResultsPhase >> resolve [
	game regenerate

]

{ #category : 'accessing' }
PCResultsPhase >> start [
	game broadcastRoundEnd

]
