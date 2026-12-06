Class {
	#name : 'PCHousehold',
	#superclass : 'CMAgentGroup',
	#instVars : [
		'tile',
		'gains'
	],
	#category : 'PlanetC-Model',
	#package : 'PlanetC-Model'
}

{ #category : 'helper methods' }
PCHousehold >> activeHarvesters [ 
	^ children select: [ :h | h cell isNotNil ]

]

{ #category : 'initialization' }
PCHousehold >> gains [
	^ gains
]

{ #category : 'initialization' }
PCHousehold >> harvesters [
	^ children asArray
]

{ #category : 'initialization' }
PCHousehold >> initialize [
	super initialize.
	gains := OrderedCollection new
]

{ #category : 'removing' }
PCHousehold >> leaveHarvesters [
	self activeHarvesters do: [ :harvester | harvester leave ]
]

{ #category : 'moving' }
PCHousehold >> moveHarvestersTo: cellsArray [
	| count |
	count := cellsArray size min: children size.
	1 to: count do: [ :i |
		| harvester cellId |
		harvester := children at: i.
		cellId := cellsArray at: i.
		cellId
			ifNil: [ harvester cell ifNotNil: [ harvester leave ] ]
			ifNotNil: [ harvester moveTo: (self cormasModel cells at: cellId) ] ]
]

{ #category : 'initialization' }
PCHousehold >> recordGain [
	children do: [ :harvester | harvester recordGain ].
	gains add: (children inject: 0 into: [ :sum :harvester | sum + harvester collectedBiomass ])
]

{ #category : 'initialization' }
PCHousehold >> resetHarvest [ 
	children do: [ :harvester | harvester resetHarvest ]

]

{ #category : 'accessing' }
PCHousehold >> stock [
	^ self totalGain - (gains size * children size)
]

{ #category : 'accessing' }
PCHousehold >> tile [

	^ tile
]

{ #category : 'accessing' }
PCHousehold >> tile: anObject [

	tile := anObject
]

{ #category : 'accessing' }
PCHousehold >> totalGain [
	^ gains inject: 0 into: [ :sum :each | sum + each ]
]
