tests
testRound3StartsDeclining
	cell regrowBiomass.
	cell regrowBiomass.
	cell regrowBiomass.
	self assert: cell biomassLevel equals: 1.
	self assert: cell nonHarvestTime equals: 2