Class {
	#name : 'PCRanger',
	#superclass : 'CMAgent',
	#category : 'PlanetC-Model',
	#package : 'PlanetC-Model'
}

{ #category : 'accessing' }
PCRanger >> initialize [
	super initialize.
]

{ #category : 'accessing' }
PCRanger >> pov [
	<pov> 
	|color|
	color := CMColor black.
	^ CMPointOfView 
		color: color
		shape: #square size: 0.8
]

{ #category : 'as yet unclassified' }
PCRanger >> protect: cellIds [
	self cormasModel cells do: [ :cell | cell isProtected: false ].
	cellIds do: [ :id | (self cormasModel cells at: id) isProtected: true ]

]

{ #category : 'as yet unclassified' }
PCRanger >> protectCells [ 
	| cellsToProtect |
	cellsToProtect := self cormasModel cells shuffled first: 3.
	cellsToProtect do: [ :cell | cell isProtected: true ]

]
