accessing
saveFamilyStocks: round of: aGame
	self
		write: (aGame cormasModel households asArray withIndexCollect: [ :family :f |
			self row: {
				'round_id' -> round.
				'family' -> f.
				'stock' -> family stock } ])
		to: 'family_stocks'