as yet unclassified
assignRanger: aPlayer
	self players
		do: [ :c | c role: PCHouseHoldRole ].
	aPlayer role: PCRangerRole