Class {
	#name : 'PCTurnPhase',
	#superclass : 'CMGamePhase',
	#instVars : [
		'done'
	],
	#category : 'PlanetC-Game-Phases',
	#package : 'PlanetC-Game',
	#tag : 'Phases'
}

{ #category : 'accessing' }
PCTurnPhase >> canProceed [
	^ done

]

{ #category : 'accessing' }
PCTurnPhase >> finishTurn [
	done := true

]

{ #category : 'initialization' }
PCTurnPhase >> initialize [
	super initialize.
	done := false

]
