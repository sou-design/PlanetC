Class {
	#name : 'PCGame',
	#superclass : 'CMGame',
	#instVars : [
		'phase',
		'runnerPresenter',
		'recorder',
		'rangerRounds'
	],
	#category : 'PlanetC-Model-Game',
	#package : 'PlanetC-Model-Game'
}

{ #category : 'initialization' }
PCGame >> allRequiredActionsSubmitted [
	| households submitted |
	households := server householdClients collect: [ :c | server agentFor: c ].
	submitted := self cormasModel submittedMoves.
	^ households isNotEmpty and: [ households allSatisfy: [ :h | submitted includesKey: h ] ]
]

{ #category : 'game flow' }
PCGame >> beginNextRound [
	self cormasModel beginRound.
	server broadcast: (Dictionary new
		at: 'type' put: 'round';
		at: 'round' put: self cormasModel currentRound;
		at: 'maxRounds' put: self cormasModel maxRounds;
		yourself).
	self broadcastState
]

{ #category : 'broadcast' }
PCGame >> broadcastBiomass [
	server broadcast: (Dictionary new
		at: 'type' put: 'biomass';
		at: 'values' put: (self cormasModel cells collect: #biomassLevel) asArray;
		yourself)
]

{ #category : 'broadcast' }
PCGame >> broadcastBirds [
	| message |
	message := Dictionary new
		at: 'type' put: 'birds';
		at: 'values' put: (self cormasModel cells collect: [ :c |
			Dictionary new
				at: 'adults' put: ((c occupantsOfClass: PCBird) count: [ :b | b state = #adult ]);
				at: 'newborns' put: ((c occupantsOfClass: PCBird) count: [ :b | b state = #newborn ]);
				yourself ]) asArray;
		yourself.
	server broadcast: message
]

{ #category : 'broadcast' }
PCGame >> broadcastHarvesters [
	server broadcast: (Dictionary new
		at: 'type' put: 'harvesters';
		at: 'values' put: (self cormasModel cells collect: [ :c |
			| counts |
			counts := Dictionary new.
			(c occupantsOfClass: PCHarvester) do: [ :h |
				| key |
				key := server nameFor: h household.
				counts at: key put: (counts at: key ifAbsent: [ 0 ]) + 1 ].
			counts associations collect: [ :assoc |
				Dictionary new
					at: 'household' put: assoc key;
					at: 'count' put: assoc value;
					yourself ] ]) asArray;
		yourself)
]

{ #category : 'broadcast' }
PCGame >> broadcastMoves [
	| model message |
	model := self cormasModel.
	message := Dictionary new
		at: 'type' put: 'gmMoves';
		at: 'households' put: (model households asArray withIndexCollect: [ :household :index |
			Dictionary new
				at: 'index' put: index;
				at: 'name' put: (server nameFor: household);
				at: 'cells' put: (household children asArray collect: [ :harvester |
					harvester cell ifNotNil: [ :cell | model cells indexOf: cell ] ]);
				yourself ]);
		yourself.
	(server clients select: [ :c | c role = PCGameMasterRole ])
		do: [ :c | c sendMessage: message ]
]

{ #category : 'broadcast' }
PCGame >> broadcastProtection [
	server broadcast: (Dictionary new
		at: 'type' put: 'protection';
		at: 'values' put: (self cormasModel cells collect: #isProtected) asArray;
		yourself)
]

{ #category : 'results' }
PCGame >> broadcastResults [
	| results |
	results := self resultsMessage.
	server clients do: [ :client |
		[ client role = PCGameMasterRole ifTrue: [ client sendMessage: results ].
		client role = PCHouseHoldRole ifTrue: [
			| gains |
			gains := (server agentFor: client) gains.
			client sendMessage: (Dictionary new
				at: 'type' put: 'roundResult';
				at: 'round' put: gains size;
				at: 'gain' put: (gains ifEmpty: [ 0 ] ifNotEmpty: [ :g | g last ]);
				at: 'total' put: (gains inject: 0 into: [ :sum :each | sum + each ]);
				at: 'harvesters' put: (self harvesterResultsFor: (server agentFor: client));
				yourself).
			client sendMessage: results ] ]
			on: Error
			do: [ :e | Transcript showCr: 'Could not send results to ', client name printString, ': ', e messageText ] ]
]

{ #category : 'broadcast' }
PCGame >> broadcastState [

	self broadcastBiomass.
	self broadcastBirds.
	self broadcastProtection.
	self broadcastHarvesters.
	self refreshCormasUI
]

{ #category : 'accessing' }
PCGame >> changeMove: cellIds ofHousehold: index [
	| household |
	phase = 'householdsDone' ifFalse: [ ^ 'notReady' ].
	household := self cormasModel households asArray at: index ifAbsent: [ ^ 'notReady' ].
	self move: cellIds for: household.
	self broadcastMoves.
	^ 'ok'
]

{ #category : 'initialization' }
PCGame >> finish [
	| model |
	model := self cormasModel.
	((phase = 'ready' or: [ phase = 'ended' ]) and: [ model currentRound > 1 ])
		ifFalse: [ ^ 'notReady' ].
	model maxRounds: model currentRound - 1.
	phase := 'ended'.
	server broadcast: (self resultsMessage
		at: 'type' put: 'gameOver';
		at: 'ranger' put: rangerRounds asArray;
		yourself).
	^ 'ok'
]

{ #category : 'results' }
PCGame >> harvesterResultsFor: aHousehold [
	^ aHousehold harvesters withIndexCollect: [ :harvester :index |
		Dictionary new
			at: 'name' put: 'H' , index printString;
			at: 'gains' put: harvester gains asArray;
			at: 'gain' put: (harvester gains ifEmpty: [ 0 ] ifNotEmpty: [ :g | g last ]);
			at: 'total' put: harvester totalGain;
			yourself ]
]

{ #category : 'initialization' }
PCGame >> initialize [
	super initialize.
	phase := 'lobby'.
	recorder := PCDataCollector new.
	rangerRounds := OrderedCollection new.
	server := PCGameServer new.
	server game: self
]

{ #category : 'game flow' }
PCGame >> move: cellIds for: aHousehold [
	self cormasModel recordMove: cellIds for: aHousehold.
	self refreshCormasUI.
	self broadcastHarvesters
]

{ #category : 'accessing' }
PCGame >> phase [
	^ phase
]

{ #category : 'accessing' }
PCGame >> proceed: seconds [
	| model |
	model := self cormasModel.
	phase = 'householdsDone' ifTrue: [
		self resolveHouseholdsTurn.
		^ 'ok' ].
	phase = 'ended' ifTrue: [
		model maxRounds: model currentRound.
		phase := 'ready' ].
	phase = 'ready' ifTrue: [
		self beginNextRound.
		model currentRound = 1
			ifTrue: [ self startHouseholdsTurn: seconds ]
			ifFalse: [ phase := 'newBiomass' ].
		^ 'ok' ].
	phase = 'newBiomass' ifTrue: [
		self startRangerTurn: seconds.
		^ 'ok' ].
	phase = 'rangerDone' ifFalse: [ ^ 'notReady' ].
	self startHouseholdsTurn: seconds.
	^ 'ok'
]

{ #category : 'game flow' }
PCGame >> protect: cellIds [
	self cormasModel recordProtect: cellIds.
	self refreshCormasUI.
	self broadcastProtection
]

{ #category : 'initialization' }
PCGame >> recordRangerRound: round [

	| model |
	model := self cormasModel.
	rangerRounds add: (Dictionary new
		at: 'round' put: round;
		at: 'protected' put: ((model cells select: #isProtected) collect: [ :c | model cells indexOf: c ]) asArray;
		at: 'newborns' put: model totalNewbornsProbe;
		yourself)
]

{ #category : 'ui' }
PCGame >> refreshCormasUI [
	| spacePresenter builder |
	runnerPresenter ifNil: [ ^ self ].
	runnerPresenter displayCurrentTimeStep.
	spacePresenter := runnerPresenter instVarNamed: 'spacePresenter'.
	spacePresenter ifNil: [ ^ self ].
	builder := spacePresenter spaceBuilder.
	builder renderIn: builder container.
	builder container signalUpdate
]

{ #category : 'initialization' }
PCGame >> resolveHouseholdsTurn [
	| model round |
	model := self cormasModel.
	round := model currentRound.
	[ model resolveRound.
	model households do: [ :household | household recordGain ].
	rangerRounds add: (Dictionary new
		at: 'round' put: round;
		at: 'protected' put: ((model cells select: #isProtected) collect: [ :c | model cells indexOf: c ]) asArray;
		at: 'newborns' put: model totalNewbornsProbe;
		yourself).
	self incrementCurrentTimeStep.
	model removeDestroyedEntities.
	self recordData.
	self broadcastState.
	self broadcastResults.
	server broadcast: (Dictionary new
		at: 'type' put: 'roundEnded';
		at: 'round' put: round;
		at: 'maxRounds' put: model maxRounds;
		yourself).
	self saveData: [ recorder saveRound: round of: self ] ]
		on: Error
		do: [ :e | Transcript showCr: 'Round resolution crashed: ', e messageText ].
	phase := model currentRound > model maxRounds
		ifTrue: [ 'ended' ]
		ifFalse: [ 'ready' ]
]

{ #category : 'ui' }
PCGame >> resultsMessage [
	| families |
	families := self cormasModel households asArray select: [ :household | (server nameFor: household) notEmpty ].
	^ Dictionary new
		at: 'type' put: 'results';
		at: 'rounds' put: self cormasModel currentRound - 1;
		at: 'families' put: (families collect: [ :household |
			| gains |
			gains := household gains.
			Dictionary new
				at: 'name' put: (server nameFor: household);
				at: 'gains' put: gains asArray;
				at: 'total' put: (gains inject: 0 into: [ :sum :each | sum + each ]);
				at: 'harvesters' put: (self harvesterResultsFor: household);
				yourself ]);
		yourself
]

{ #category : 'game flow' }
PCGame >> runStep [
	super runStep.
	self broadcastState
	

	
]

{ #category : 'accessing' }
PCGame >> runnerPresenter: aPresenter [
	runnerPresenter := aPresenter
]

{ #category : 'as yet unclassified' }
PCGame >> saveData: aBlock [
	recorder ifNil: [ ^ self ].
	aBlock
		on: Error
		do: [ :e | Transcript showCr: 'PlanetC data not saved: ' , e messageText ]
]

{ #category : 'initialization' }
PCGame >> startGame [
	super startGame.
	recorder startSession.
	self saveData: [ recorder saveGame ].
	self broadcastState.
	phase := 'ready'
]

{ #category : 'initialization' }
PCGame >> startHouseholdsTurn: seconds [
	| round |
	round := self cormasModel currentRound.
	phase := 'householdsTurn'.
	[ [ | waited |
		server broadcast: (Dictionary new
			at: 'type' put: 'turn';
			at: 'round' put: round;
			at: 'turn' put: 'households';
			at: 'seconds' put: seconds;
			yourself).
		waited := 0.
		[ waited < (seconds * 1000) and: [ self allRequiredActionsSubmitted not ] ] whileTrue: [
			(Delay forMilliseconds: 500) wait.
			waited := waited + 500 ].
		phase := 'householdsDone'.
		server broadcast: (Dictionary new
			at: 'type' put: 'turnEnded';
			at: 'round' put: round;
			at: 'turn' put: 'households';
			yourself).
		self broadcastMoves ]
			on: Error
			do: [ :e |
				phase := 'householdsDone'.
				Transcript showCr: 'Households turn crashed: ', e messageText ] ] forkNamed: 'Households turn'
]

{ #category : 'game flow' }
PCGame >> startRangerTurn: seconds [
	| round |
	round := self cormasModel currentRound.
	phase := 'rangerTurn'.
	[ [ server broadcast: (Dictionary new
			at: 'type' put: 'turn';
			at: 'round' put: round;
			at: 'turn' put: 'ranger';
			at: 'seconds' put: seconds;
			yourself).
		(Delay forSeconds: seconds) wait.
		server broadcast: (Dictionary new
			at: 'type' put: 'turnEnded';
			at: 'round' put: round;
			at: 'turn' put: 'ranger';
			yourself) ]
			on: Error
			do: [ :e | Transcript showCr: 'Ranger turn crashed: ', e messageText ].
	phase := 'rangerDone' ] forkNamed: 'Ranger turn'
]
