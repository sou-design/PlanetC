Class {
	#name : 'PCHarvester',
	#superclass : 'CMAgent',
	#instVars : [
		'collectedBiomass',
		'household',
		'gains'
	],
	#category : 'PlanetC-Model',
	#package : 'PlanetC-Model'
}

{ #category : 'enumerating' }
PCHarvester >> collect: amount [ 
	collectedBiomass := collectedBiomass + amount

]

{ #category : 'accessing' }
PCHarvester >> collectedBiomass [

	^ collectedBiomass
]

{ #category : 'accessing' }
PCHarvester >> gains [
	^ gains
]

{ #category : 'accessing' }
PCHarvester >> household [

	^ household
]

{ #category : 'accessing' }
PCHarvester >> household: anObject [

	household := anObject
]

{ #category : 'initialization' }
PCHarvester >> initialize [
	super initialize.
	collectedBiomass := 0.
	gains := OrderedCollection new
]

{ #category : 'accessing' }
PCHarvester >> pov [ 
	<pov>
	^ CMPointOfView new
		tile: (household isNil 
			ifFalse: [ household tile ]);
		size: 0.3;
		yourself


]

{ #category : 'accessing' }
PCHarvester >> recordGain [
	gains add: collectedBiomass
]

{ #category : 'initialization' }
PCHarvester >> resetHarvest [ 
	collectedBiomass := 0 

]

{ #category : 'accessing' }
PCHarvester >> totalGain [
	^ gains inject: 0 into: [ :sum :each | sum + each ]
]
