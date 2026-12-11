Class {
	#name : 'PCHousehold',
	#superclass : 'CMAgent',
	#instVars : [
		'tile',
		'gains',
		'harvesters'
	],
	#category : 'PlanetC-Model',
	#package : 'PlanetC-Model'
}

{ #category : 'helper methods' }
PCHousehold >> activeHarvesters [
	^ harvesters select: [ :h | h cell isNotNil ]

]

{ #category : 'initialization' }
PCHousehold >> addHarvester: aHarvester [
	harvesters add: aHarvester
]

{ #category : 'initialization' }
PCHousehold >> gains [
	^ gains
]

{ #category : 'initialization' }
PCHousehold >> harvesters [
	^ harvesters asArray
]

{ #category : 'initialization' }
PCHousehold >> initialize [
	super initialize.
	gains := OrderedCollection new.
	harvesters := OrderedCollection new
]

{ #category : 'removing' }
PCHousehold >> leaveHarvesters [
	harvesters do: [ :harvester | harvester leave ]
]

{ #category : 'moving' }
PCHousehold >> moveHarvestersTo: cellsArray [
	harvesters do: [ :harvester | harvester leave ].
	1 to: (cellsArray size min: harvesters size) do: [ :i |
		(harvesters at: i) moveTo: (self cormasModel cells at: (cellsArray at: i)) ]
]

{ #category : 'initialization' }
PCHousehold >> recordGain [
	harvesters do: [ :harvester | harvester recordGain ].
	gains add: (harvesters inject: 0 into: [ :sum :harvester | sum + harvester collectedBiomass ])
]

{ #category : 'initialization' }
PCHousehold >> resetHarvest [
	harvesters do: [ :harvester | harvester resetHarvest ]

]

{ #category : 'accessing' }
PCHousehold >> stock [
	^ self totalGain - (gains size * harvesters size)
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
