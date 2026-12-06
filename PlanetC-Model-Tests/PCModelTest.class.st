Class {
	#name : 'PCModelTest',
	#superclass : 'TestCase',
	#instVars : [
		'model',
		'cell',
		'harvester',
		'harvester2',
		'harvester3'
	],
	#category : 'PlanetC-Model-Tests',
	#package : 'PlanetC-Model-Tests'
}

{ #category : 'as yet unclassified' }
PCModelTest >> assertHarvesters: aCollectionOfHarvesters collectedBiomassMatches: anExpectedDescendingArray [ 
 
	| actual |
	actual := (aCollectionOfHarvesters collect: [ :h | h collectedBiomass ])
		asSortedCollection: [ :a :b | a > b ].
	self assert: actual asArray equals: anExpectedDescendingArray

]

{ #category : 'as yet unclassified' }
PCModelTest >> performStepOn: aCell [ 
 
	aCell regrowBiomass.
	aCell updateNewbornBirds

]

{ #category : 'as yet unclassified' }
PCModelTest >> placeHarvestersCount: aNumber onCell: aCell [
	| harvesters |
	harvesters := OrderedCollection new.
	aNumber timesRepeat: [
		| h |
		h := model newEntity: PCHarvester.
		h moveTo: aCell.
		harvesters add: h ].
	^ harvesters
]

{ #category : 'as yet unclassified' }
PCModelTest >> relocateStrayHarvestersAwayFrom: aCell [ 
 
	| farCell |
	farCell := model cells detect: [ :c |
		(c = aCell) not and: [ (aCell neighbourhood includes: c) not ] ].
	model harvesters do: [ :h | h moveTo: farCell ]
]

{ #category : 'running' }
PCModelTest >> setUp [
	super setUp.

	model := PCModel new.
	model nbFamilies: 1.
	model init.
	cell := model cells first.
	cell biomassLevel: 1.
	harvester := model newEntity: PCHarvester.
	harvester2 := model newEntity: PCHarvester.
	harvester3 := model newEntity: PCHarvester
]

{ #category : 'as yet unclassified' }
PCModelTest >> testBiomass [ 
 
	cell biomassLevel: 2.
 
	self assert: cell biomassLevel equals: 2.

]

{ #category : 'as yet unclassified' }
PCModelTest >> testCollectBiomassInCorrectOrder [ 
 
	cell biomassLevel: 3.
	harvester moveTo: cell.
	harvester2 moveTo: cell.
 
	cell collectHarvest.
 
	self assertHarvesters: (OrderedCollection with: harvester with: harvester2)
		collectedBiomassMatches: #(2 1)


]

{ #category : 'as yet unclassified' }
PCModelTest >> testCollectingOfOneBiomass [ 
 
	cell biomassLevel: 1.
	harvester moveTo: cell.
	cell collectHarvest.
	self assert: harvester collectedBiomass equals: 1
]

{ #category : 'as yet unclassified' }
PCModelTest >> testCollectingOfOneBiomassThreeHarvesters [ 
 
	cell biomassLevel: 1.
	harvester moveTo: cell.
	harvester2 moveTo: cell.
	harvester3 moveTo: cell.
	cell collectHarvest.
 
	self assertHarvesters: (OrderedCollection with: harvester with: harvester2 with: harvester3)
		collectedBiomassMatches: #(1 0 0)
]

{ #category : 'as yet unclassified' }
PCModelTest >> testCollectingOfOneBiomassTwoHarvesters [ 
 
	cell biomassLevel: 1.
	harvester moveTo: cell.
	harvester2 moveTo: cell.
	cell collectHarvest.
 
	self assertHarvesters: (OrderedCollection with: harvester with: harvester2)
		collectedBiomassMatches: #(1 0)
]

{ #category : 'as yet unclassified' }
PCModelTest >> testCollectingOfThreeBiomass [ 
 
	cell biomassLevel: 3.
	harvester moveTo: cell.
	cell collectHarvest.
	self assert: harvester collectedBiomass equals: 2.
]

{ #category : 'as yet unclassified' }
PCModelTest >> testCollectingOfThreeBiomassThreeHarvesters [ 
 
	cell biomassLevel: 3.
	harvester moveTo: cell.
	harvester2 moveTo: cell.
	harvester3 moveTo: cell.
	cell collectHarvest.
 
	self assertHarvesters: (OrderedCollection with: harvester with: harvester2 with: harvester3)
		collectedBiomassMatches: #(2 1 0)
]

{ #category : 'as yet unclassified' }
PCModelTest >> testCollectingOfThreeBiomassTwoHarvesters [ 
 
	cell biomassLevel: 3.
	harvester moveTo: cell.
	harvester2 moveTo: cell.
	cell collectHarvest.
 
	self assertHarvesters: (OrderedCollection with: harvester with: harvester2)
		collectedBiomassMatches: #(2 1)
]

{ #category : 'as yet unclassified' }
PCModelTest >> testCollectingOfTwoBiomass [ 
 
	cell biomassLevel: 2.
	harvester moveTo: cell.
	cell collectHarvest.
	self assert: harvester collectedBiomass equals: 2.
]

{ #category : 'as yet unclassified' }
PCModelTest >> testCollectingOfTwoBiomassThreeHarvesters [ 
 
	cell biomassLevel: 2.
	harvester moveTo: cell.
	harvester2 moveTo: cell.
	harvester3 moveTo: cell.
	cell collectHarvest.
 
	self assertHarvesters: (OrderedCollection with: harvester with: harvester2 with: harvester3)
		collectedBiomassMatches: #(2 0 0)
]

{ #category : 'as yet unclassified' }
PCModelTest >> testCollectingOfZeroBiomass [ 
 
	cell biomassLevel: 0.
	harvester moveTo: cell.
	cell collectHarvest.
	self assert: harvester collectedBiomass equals: 0.

]

{ #category : 'as yet unclassified' }
PCModelTest >> testCollectingOfZeroBiomassThreeHarvesters [ 
 
	cell biomassLevel: 0.
	harvester moveTo: cell.
	harvester2 moveTo: cell.
	harvester3 moveTo: cell.
	cell collectHarvest.
 
	self assertHarvesters: (OrderedCollection with: harvester with: harvester2 with: harvester3)
		collectedBiomassMatches: #(0 0 0)

]

{ #category : 'as yet unclassified' }
PCModelTest >> testCollectingOfZeroBiomassTwoHarvesters [ 
 
	cell biomassLevel: 0.
	harvester moveTo: cell.
	harvester2 moveTo: cell.
	cell collectHarvest.
 
	self assertHarvesters: (OrderedCollection with: harvester with: harvester2)
		collectedBiomassMatches: #(0 0)

]

{ #category : 'as yet unclassified' }
PCModelTest >> testDoubleStep [ 
 
	cell biomassLevel: 3.
	self performStepOn: cell.
	self performStepOn: cell.
 
	self
		assert: cell biomassLevel equals: 3;
		assert: cell nbNewBorns equals: 2;
		assert: cell nonHarvestTime equals: 2


]

{ #category : 'as yet unclassified' }
PCModelTest >> testFiveRoundsWithOneHarvestInMiddle [
	cell regrowBiomass. 
	self assert: cell biomassLevel equals: 2.

	cell regrowBiomass. 
	self assert: cell biomassLevel equals: 2.

	self placeHarvestersCount: 1 onCell: cell.
	cell collectHarvest.
	self assert: cell biomassLevel equals: 2.

	cell regrowBiomass. 
	self assert: cell biomassLevel equals: 2.

	cell regrowBiomass.
	self assert: cell biomassLevel equals: 2.
]

{ #category : 'as yet unclassified' }
PCModelTest >> testHarvesterPresenceResetsNonHarvestTime [
	cell nonHarvestTime: 2.  
	self placeHarvestersCount: 1 onCell: cell.
	cell updateNonHarvestTime.
	self assert: cell nonHarvestTime equals: 0
]

{ #category : 'as yet unclassified' }
PCModelTest >> testHasHarvestersBlocksRegrowth [
	cell biomassLevel: 1.
	cell nonHarvestTime: 0.
	self placeHarvestersCount: 1 onCell: cell.
	cell regrowBiomass.
	self assert: cell biomassLevel equals: 1
]

{ #category : 'as yet unclassified' }
PCModelTest >> testInitialize [ 
 
	self assert: ((cell biomassLevel >= 0) and: (cell biomassLevel <= 3)).
	self assert: cell nbNewBorns equals: 0.
	self assert: cell nonHarvestTime equals: 0.

]

{ #category : 'as yet unclassified' }
PCModelTest >> testMultipleHarvestersOnNonFullCellWinnerTakesAll [
	| harvesters totalCollected |
	cell biomassLevel: 2.
	harvesters := self placeHarvestersCount: 3 onCell: cell.
	cell collectHarvest.
	totalCollected := harvesters inject: 0 into: [ :sum :h | sum + h collectedBiomass ].
	self assert: totalCollected equals: 2. 
	cell applyPendingHarvest.
	self assert: cell biomassLevel equals: 0
]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfThreeBiomass [ 
 
	cell biomassLevel: 3.
	self performStepOn: cell.
	self assert: cell biomassLevel equals: 3


]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfThreeBiomassAndOneHarvester [ 
 
	harvester moveTo: cell.
	cell biomassLevel: 3.
	self performStepOn: cell.
	self assert: cell biomassLevel equals: 3

]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfThreeBiomassAndOneHarvesterDoubleStep [ 
 
	harvester moveTo: cell.
	cell biomassLevel: 3.
	self performStepOn: cell.
	self performStepOn: cell.
 
	self assert: cell biomassLevel equals: 3

]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfThreeBiomassAndOneHarvesterQuadrupleStep [ 
 
	harvester moveTo: cell.
	cell biomassLevel: 3.
	4 timesRepeat: [ self performStepOn: cell ].
	self assert: cell biomassLevel equals: 3


]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfThreeBiomassAndOneHarvesterQuintupleStep [ 
 
	harvester moveTo: cell.
	cell biomassLevel: 3.
	5 timesRepeat: [ self performStepOn: cell ].
	self assert: cell biomassLevel equals: 3

 

]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfThreeBiomassAndOneHarvesterTripleStep [ 
 
	harvester moveTo: cell.
	cell biomassLevel: 3.
	3 timesRepeat: [ self performStepOn: cell ].
	self assert: cell biomassLevel equals: 3

 

]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfThreeBiomassAndTwoHarvester [ 
 
	harvester moveTo: cell.
	harvester2 moveTo: cell.
	cell biomassLevel: 3.
	self performStepOn: cell.
	self assert: cell biomassLevel equals: 3

 

]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfThreeBiomassAndTwoHarvesterDoubleStep [ 
 
	harvester moveTo: cell.
	harvester2 moveTo: cell.
	cell biomassLevel: 3.
	2 timesRepeat: [ self performStepOn: cell ].
 
	self assert: cell biomassLevel equals: 3

 

]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfThreeBiomassAndTwoHarvesterQuadrupleStep [ 
 
	harvester moveTo: cell.
	harvester2 moveTo: cell.
	cell biomassLevel: 3.
	4 timesRepeat: [ self performStepOn: cell ].
	self assert: cell biomassLevel equals: 3

 

]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfThreeBiomassAndTwoHarvesterQuintupleStep [ 
 
	harvester moveTo: cell.
	harvester2 moveTo: cell.
	cell biomassLevel: 3.
	5 timesRepeat: [ self performStepOn: cell ].
	self assert: cell biomassLevel equals: 3

 

]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfThreeBiomassAndTwoHarvesterTripleStep [ 
 
	harvester moveTo: cell.
	harvester2 moveTo: cell.
	cell biomassLevel: 3.
	3 timesRepeat: [ self performStepOn: cell ].
	self assert: cell biomassLevel equals: 3

 

]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfThreeBiomassDoubleStep [ 
 
	cell biomassLevel: 3.
	self performStepOn: cell.
	self performStepOn: cell.
 
	self assert: cell biomassLevel equals: 3

 

]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfThreeBiomassQuadrupleStep [ 
 
	cell biomassLevel: 3.
	4 timesRepeat: [ self performStepOn: cell ].
	self assert: cell biomassLevel equals: 1

 

]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfThreeBiomassQuintupleStep [ 
 
	cell biomassLevel: 3.
	5 timesRepeat: [ self performStepOn: cell ].
	self assert: cell biomassLevel equals: 0

 

]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfThreeBiomassTripleStep [ 
 
	cell biomassLevel: 3.
	3 timesRepeat: [ self performStepOn: cell ].
	self assert: cell biomassLevel equals: 2
 

]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfTwoBiomass [ 
 
	cell biomassLevel: 2.
	self performStepOn: cell.
	self assert: cell biomassLevel equals: 3
 

]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfTwoBiomassAndOneHarvester [ 
 
	harvester moveTo: cell.
	cell biomassLevel: 2.
	self performStepOn: cell.
	self assert: cell biomassLevel equals: 2

 

]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfTwoBiomassAndOneHarvesterDoubleStep [ 
 
	harvester moveTo: cell.
	cell biomassLevel: 2.
	self performStepOn: cell.
	self performStepOn: cell.
 
	self assert: cell biomassLevel equals: 2
 

]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfTwoBiomassAndOneHarvesterQuadrupleStep [ 
 
	harvester moveTo: cell.
	cell biomassLevel: 2.
	4 timesRepeat: [ self performStepOn: cell ].
	self assert: cell biomassLevel equals: 2
 

]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfTwoBiomassAndOneHarvesterQuintupleStep [ 
 
	harvester moveTo: cell.
	cell biomassLevel: 2.
	5 timesRepeat: [ self performStepOn: cell ].
	self assert: cell biomassLevel equals: 2
 

]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfTwoBiomassAndOneHarvesterTripleStep [ 
 
	harvester moveTo: cell.
	cell biomassLevel: 2.
	3 timesRepeat: [ self performStepOn: cell ].
	self assert: cell biomassLevel equals: 2
 
]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfTwoBiomassDoubleStep [ 
 
	cell biomassLevel: 2.
	self performStepOn: cell.
	self performStepOn: cell.
 
	self assert: cell biomassLevel equals: 3
 
]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfTwoBiomassQuadrupleStep [ 
 
	cell biomassLevel: 2.
	4 timesRepeat: [ self performStepOn: cell ].
	self assert: cell biomassLevel equals: 1
 
]

{ #category : 'as yet unclassified' }
PCModelTest >> testProgressionOfTwoBiomassQuintupleStep [ 
 
	cell biomassLevel: 2.
	5 timesRepeat: [ self performStepOn: cell ].
	self assert: cell biomassLevel equals: 0
 
]

{ #category : 'tests' }
PCModelTest >> testProgressionOfTwoBiomassTripleStep [ 
 
	cell biomassLevel: 2.
	3 timesRepeat: [ self performStepOn: cell ].
	self assert: cell biomassLevel equals: 2
]

{ #category : 'tests' }
PCModelTest >> testProgressionOfZeroBiomass [ 
 
	cell biomassLevel: 0.
	self performStepOn: cell.
	self assert: cell biomassLevel equals: 1
]

{ #category : 'tests' }
PCModelTest >> testProgressionOfZeroBiomassAndOneHarvester [ 
 
	harvester moveTo: cell.
	cell biomassLevel: 0.
	self performStepOn: cell.
	self assert: cell biomassLevel equals: 0
]

{ #category : 'tests' }
PCModelTest >> testProgressionOfZeroBiomassAndOneHarvesterDoubleStep [ 
 
	harvester moveTo: cell.
	cell biomassLevel: 0.
	self performStepOn: cell.
	self performStepOn: cell.
 
	self assert: cell biomassLevel equals: 0
]

{ #category : 'tests' }
PCModelTest >> testProgressionOfZeroBiomassAndOneHarvesterTripleStep [ 
 
	harvester moveTo: cell.
	cell biomassLevel: 0.
	3 timesRepeat: [ self performStepOn: cell ].
	self assert: cell biomassLevel equals: 0
]

{ #category : 'tests' }
PCModelTest >> testProgressionOfZeroBiomassDoubleStep [ 
 
	cell biomassLevel: 0.
	self performStepOn: cell.
	self performStepOn: cell.
 
	self assert: cell biomassLevel equals: 1
]

{ #category : 'tests' }
PCModelTest >> testProgressionOfZeroBiomassTripleStep [ 
 
	cell biomassLevel: 0.
	3 timesRepeat: [ self performStepOn: cell ].
	self assert: cell biomassLevel equals: 0
]

{ #category : 'tests' }
PCModelTest >> testRound2StaysFlat [
	cell regrowBiomass.
	cell regrowBiomass.
	self assert: cell biomassLevel equals: 2.
	self assert: cell nonHarvestTime equals: 2
]

{ #category : 'tests' }
PCModelTest >> testRound3StartsDeclining [
	cell regrowBiomass.
	cell regrowBiomass.
	cell regrowBiomass.
	self assert: cell biomassLevel equals: 1.
	self assert: cell nonHarvestTime equals: 2
]

{ #category : 'tests' }
PCModelTest >> testStep [ 
 
	cell biomassLevel: 3.
	self performStepOn: cell.
 
	self assert: cell biomassLevel equals: 3.
	self assert: cell nbNewBorns equals: 2.
	self assert: cell nonHarvestTime equals: 1.
]

{ #category : 'tests' }
PCModelTest >> testStepWithHarvester [
 
	harvester moveTo: cell.
	cell biomassLevel: 3.
	1 to: 5 do: [ :tmp1 | self performStepOn: cell ].
	self
		assert: cell biomassLevel equals: 3;
		assert: cell nbNewBorns equals: 0;
		assert: cell nonHarvestTime equals: 0
]

{ #category : 'tests' }
PCModelTest >> testTripleStep [ 
 
	cell biomassLevel: 3.
	self performStepOn: cell.
	self performStepOn: cell.
	self performStepOn: cell.
 
	self
		assert: cell biomassLevel equals: 2;
		assert: cell nbNewBorns equals: 2;
		assert: cell nonHarvestTime equals: 2

 
]

{ #category : 'as yet unclassified' }
PCModelTest >> testTwoHarvestersOnFullCellShareTwoAndOne [
	| harvesters totalCollected |
	cell biomassLevel: 3.
	harvesters := self placeHarvestersCount: 2 onCell: cell.
	cell collectHarvest.
	totalCollected := harvesters inject: 0 into: [ :sum :h | sum + h collectedBiomass ].
	self assert: totalCollected equals: 3. 
	cell applyPendingHarvest.
	self assert: cell biomassLevel equals: 1
]

{ #category : 'tests' }
PCModelTest >> testUpdateNewbornBirdsHighBiomass [ 
 
	cell biomassLevel: 3.
	cell updateNewbornBirds.
	self assert: cell nbNewBorns equals: 2

]

{ #category : 'tests' }
PCModelTest >> testUpdateNewbornBirdsLowBiomass [ 
 
	cell biomassLevel: 0.
	cell updateNewbornBirds.
	self assert: cell nbNewBorns equals: 0


]

{ #category : 'tests' }
PCModelTest >> testUpdateNewbornBirdsWithHarvester [ 
 
	cell biomassLevel: 3.
	harvester moveTo: cell.
	cell updateNewbornBirds.
	self assert: cell nbNewBorns equals: 0.

]

{ #category : 'tests' }
PCModelTest >> testUpdateUnvisitedCounter [ 
 
	cell updateNonHarvestTime.
 
	self assert: cell nonHarvestTime equals: 0.

]
