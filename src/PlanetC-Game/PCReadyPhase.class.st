Class {
	#name : 'PCReadyPhase',
	#superclass : 'CMGamePhase',
	#category : 'PlanetC-Game-Phases',
	#package : 'PlanetC-Game',
	#tag : 'Phases'
}

{ #category : 'accessing' }
PCReadyPhase >> canProceed [
	^ true

]

{ #category : 'accessing' }
PCReadyPhase >> name [
	^ 'ready'

]

{ #category : 'accessing' }
PCReadyPhase >> resolve [
	game beginNextRound

]
