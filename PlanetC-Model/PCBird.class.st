Class {
	#name : 'PCBird',
	#superclass : 'CMAgent',
	#instVars : [
		'state'
	],
	#category : 'PlanetC-Model',
	#package : 'PlanetC-Model'
}

{ #category : 'initialization' }
PCBird >> initialize [ 
	super initialize.
	state := #adult
]

{ #category : 'accessing' }
PCBird >> pov [
	^ state = #adult
		ifTrue: [
			CMPointOfView new
				tile: PCTiles bird;
				size: 0.4;
				yourself ]
		ifFalse: [
			CMPointOfView new
				tile: PCTiles poussin;
				size: 0.2;
				yourself ]

]

{ #category : 'accessing' }
PCBird >> state [

	^ state
]

{ #category : 'accessing' }
PCBird >> state: anObject [

	state := anObject
]
