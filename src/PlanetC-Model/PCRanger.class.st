Class {
	#name : 'PCRanger',
	#superclass : 'CMAgent',
	#category : 'PlanetC-Model',
	#package : 'PlanetC-Model'
}

{ #category : 'accessing' }
PCRanger >> aspectDefault: look [
	<aspect>
	look
		color: CMColor black;
		shape: #square;
		size: 0.8
]

{ #category : 'accessing' }
PCRanger >> initialize [
	super initialize.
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
