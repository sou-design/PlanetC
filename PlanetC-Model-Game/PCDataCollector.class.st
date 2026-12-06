Class {
	#name : 'PCDataCollector',
	#superclass : 'CMGameServer',
	#instVars : [
		'folder',
		'gameId',
		'sessionId'
	],
	#category : 'PlanetC-Model-Game-Data',
	#package : 'PlanetC-Model-Game',
	#tag : 'Data'
}

{ #category : 'accessing' }
PCDataCollector >> biomassAfterHarvest: aCell [
	^ aCell biomassToApply >= 0
		ifTrue: [ aCell biomassToApply ]
		ifFalse: [ aCell biomassLevel ]
]

{ #category : 'writing' }
PCDataCollector >> csvField: aValue [
	| text |
	aValue ifNil: [ ^ '' ].
	text := aValue asString.
	^ (text includesAny: ',"' , String crlf)
		ifTrue: [ '"' , (text copyReplaceAll: '"' with: '""') , '"' ]
		ifFalse: [ text ]
]

{ #category : 'as yet unclassified' }
PCDataCollector >> csvLine: values [
	^ ',' join: (values collect: [ :each | self csvField: each ])

]

{ #category : 'accessing' }
PCDataCollector >> folder [
	^ folder
]

{ #category : 'accessing' }
PCDataCollector >> folder: aFileReference [
	folder := aFileReference asFileReference
]

{ #category : 'accessing' }
PCDataCollector >> gameId [
	^ gameId
]

{ #category : 'initialization' }
PCDataCollector >> initialize [
	super initialize.
	folder := (FileLocator imageDirectory / 'planetc-data') asFileReference.
	gameId := 1.
	sessionId := DateAndTime now asUnixTime
]

{ #category : 'accessing' }
PCDataCollector >> now [
	| now |
	now := DateAndTime now.
	^ now asDate yyyymmdd , ' ' , now asTime print24
]

{ #category : 'accessing' }
PCDataCollector >> row: associations [
	^ ({ 'game_id' -> gameId. 'session_id' -> sessionId } , associations) asOrderedDictionary


]

{ #category : 'accessing' }
PCDataCollector >> saveCellStates: round of: aGame [
	self
		write: (aGame cormasModel cells withIndexCollect: [ :cell :id |
			self row: {
				'round_id' -> round.
				'cell_id' -> id.
				'is_protected' -> cell isProtected.
				'biomass' -> cell biomassLevel.
				'newborns' -> cell nbNewBorns } ])
		to: 'cell_states'
]

{ #category : 'accessing' }
PCDataCollector >> saveFamilyStocks: round of: aGame [
	self
		write: (aGame cormasModel households asArray withIndexCollect: [ :family :f |
			self row: {
				'round_id' -> round.
				'family' -> f.
				'stock' -> family gains sum } ])
		to: 'family_stocks'
]

{ #category : 'as yet unclassified' }
PCDataCollector >> saveGame [
	| now |
	(folder / 'games.csv') exists ifTrue: [ ^ self ].
	now := self now.
	self
		write: { {
			'game_id' -> gameId.
			'organization_name' -> ''.             
			'description' -> 'PlanetC'.            
			'business_type' -> nil.                
			'game_type' -> nil.                    "edit"
			'development_diff' -> nil.             "edit"
			'conservation_diff' -> nil.            "edit"
			'is_valid' -> true.
			'created_by' -> nil.                   "edit"
			'status' -> 'active'.                  "edit"
			'created_at' -> now.
			'updated_at' -> now } asOrderedDictionary }
		to: 'games'
]

{ #category : 'accessing' }
PCDataCollector >> saveHarvesters: round of: aGame [
	| cells rows |
	cells := aGame cormasModel cells.
	rows := OrderedCollection new.
	aGame cormasModel households asArray withIndexDo: [ :family :f |
		family harvesters withIndexDo: [ :harvester :h |
			rows add: (self row: {
				'round_id' -> round.
				'family' -> f.
				'harvester_id' -> h.
				'cell_id' -> (harvester cell ifNotNil: [ :c | cells indexOf: c ]).
				'biomass_qty' -> harvester collectedBiomass }) ] ].
	self write: rows to: 'harvesters'
]

{ #category : 'accessing' }
PCDataCollector >> saveRound: round of: aGame [
	self
		saveCellStates: round of: aGame;
		saveRoundResults: round of: aGame;
		saveHarvesters: round of: aGame;
		saveFamilyStocks: round of: aGame
]

{ #category : 'accessing' }
PCDataCollector >> saveRoundResults: round of: aGame [
	| cells |
	cells := aGame cormasModel cells.
	self
		write: { self row: {
			'round_id' -> round.
			'total_harvest' -> aGame cormasModel harvestedBiomass.
			'final_biomass' -> (cells inject: 0 into: [ :sum :cell | sum + (self biomassAfterHarvest: cell) ]).
			'total_newborns' -> (cells inject: 0 into: [ :sum :cell | sum + cell nbNewBorns ]).
			'end_time_at' -> self now } }
		to: 'round_results'
]

{ #category : 'accessing' }
PCDataCollector >> sessionId [
	^ sessionId
]

{ #category : 'as yet unclassified' }
PCDataCollector >> startSession [
	sessionId := DateAndTime now asUnixTime
]

{ #category : 'writing' }
PCDataCollector >> write: rows to: fileName [
	| file |
	rows ifEmpty: [ ^ self ].
	folder ensureCreateDirectory.
	file := folder / (fileName , '.csv').
	file exists ifFalse: [
		file writeStreamDo: [ :stream | stream << (self csvLine: rows first keys); lf ] ].
	file writeStreamDo: [ :stream |
		stream setToEnd.
		rows do: [ :row | stream << (self csvLine: row values); lf ] ]
]
