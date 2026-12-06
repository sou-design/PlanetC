Class {
	#name : 'PCDataCollector',
	#superclass : 'Object',
	#instVars : [
		'folder',
		'gameId',
		'sessionId'
	],
	#category : 'PlanetC-Game-Data',
	#package : 'PlanetC-Game',
	#tag : 'Data'
}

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
	gameId := UUID new asString first: 8.
	sessionId := UUID new asString first: 8.
]

{ #category : 'instance creation' }
PCDataCollector >> newSession [
	sessionId := UUID new asString first: 8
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
	now := DateAndTime now .
	self
		write: { {
			'game_id' -> gameId.
			'organization_name' -> ''.             
			'description' -> 'PlanetC'.            
			'business_type' -> ''.                
			'game_type' -> ''.                    
			'development_diff' -> ''.          
			'conservation_diff' -> ''.           
			'is_valid' -> ''.
			'created_by' -> ''.                  
			'status' -> 'active'.                 
			'created_at' -> DateAndTime now .
			'updated_at' -> DateAndTime now  } asOrderedDictionary }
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
	| model |
	model := aGame cormasModel.
	self
		write: { self row: {
			'round_id' -> round.
			'total_harvest' -> model harvestedBiomass.
			'final_biomass' -> model biomassAfterHarvest.
			'total_newborns' -> model totalNewborns.
			'end_time_at' -> DateAndTime now  } }
		to: 'round_results'
]

{ #category : 'accessing' }
PCDataCollector >> sessionId [
	^ sessionId
]

{ #category : 'writing' }
PCDataCollector >> write: rows to: fileName [
	| file |
	rows ifEmpty: [ ^ self ].
	folder ensureCreateDirectory.
	file := folder / (fileName , '.csv').
	file exists ifFalse: [
		file writeStreamDo: [ :s | s << (',' join: rows first keys); lf ] ].
	file writeStreamDo: [ :s |
		s setToEnd.
		rows do: [ :row | s << (',' join: (row values collect: #asString)); lf ] ]
]
