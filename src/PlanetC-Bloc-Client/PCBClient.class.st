Class {
	#name : 'PCBClient',
	#superclass : 'Object',
	#instVars : [
		'url',
		'connection',
		'name',
		'role',
		'view',
		'connected',
		'announcer',
		'deferBlock',
		'ticker',
		'ticking',
		'cells',
		'me',
		'others',
		'serverCounts',
		'serverProtection',
		'placement',
		'protectedSelection',
		'locked',
		'round',
		'turn',
		'turnEndsAt',
		'counting',
		'lastAction',
		'birdsVisible',
		'roundResult',
		'showRoundResult',
		'charts',
		'finalResults',
		'statusText',
		'instructionsText',
		'notice',
		'noticeIsError',
		'noticeAt'
	],
	#classVars : [
		'Tokens'
	],
	#category : 'PlanetC-Bloc-Client',
	#package : 'PlanetC-Bloc-Client'
}

{ #category : 'accessing' }
PCBClient class >> cellName: anId [
	^ ('ABCDE' at: anId - 1 \\ self columns + 1) asString , (anId - 1 // self columns + 1) printString

]

{ #category : 'accessing' }
PCBClient class >> columns [
	^ 5

]

{ #category : 'accessing' }
PCBClient class >> defaultHarvesterCount [
	^ 4

]

{ #category : 'accessing' }
PCBClient class >> handlers [
	^ Dictionary newFrom: {
		CMGameRegisteredOutput type -> #handleRegistered:.
		CMGameStartedOutput type -> #handleGameStarted:.
		'round' -> #handleRound:.
		'turn' -> #handleTurn:.
		'turnEnded' -> #handleTurnEnded:.
		'roundEnded' -> #handleRoundEnded:.
		'regenerated' -> #handleRegenerated:.
		'roundResult' -> #handleRoundResult:.
		'state' -> #handleState:.
		'charts' -> #handleCharts:.
		'sessionStarted' -> #handleSessionStarted:.
		'gameOver' -> #handleGameOver:.
		'biomass' -> #handleBiomass:.
		'birds' -> #handleBirds:.
		'showBirds' -> #handleShowBirds:.
		'protection' -> #handleProtection:.
		'harvesters' -> #handleHarvesters:.
		'rejected' -> #handleRejected:.
		'replaced' -> #handleReplaced:.
		'error' -> #handleError: }

]

{ #category : 'accessing' }
PCBClient class >> homeCell [
	^ 0

]

{ #category : 'class initialization' }
PCBClient class >> initialize [
	Tokens := Dictionary new

]

{ #category : 'accessing' }
PCBClient class >> maxProtectedZones [
	^ 3

]

{ #category : 'accessing' }
PCBClient class >> rows [
	^ 4

]

{ #category : 'accessing' }
PCBClient class >> tokenFor: aName [
	^ Tokens at: aName ifAbsentPut: [ UUID new asString ]

]

{ #category : 'instance creation' }
PCBClient class >> url: aUrlString [
	^ self new
		url: aUrlString;
		yourself

]

{ #category : 'accessing' }
PCBClient >> actionLabel [
	self isRanger ifTrue: [ ^ 'Protect zones' ].
	^ 'Move harvesters'

]

{ #category : 'accessing' }
PCBClient >> announcer [
	^ announcer

]

{ #category : 'board' }
PCBClient >> applyBiomass: values [
	values withIndexDo: [ :value :index |
		index <= cells size ifTrue: [ (cells at: index) level: value ] ]

]

{ #category : 'board' }
PCBClient >> applyBirds: values [
	values withIndexDo: [ :entry :index |
		index <= cells size ifTrue: [
			(cells at: index)
				adultBirds: (entry at: 'adults' ifAbsent: [ 0 ])
				newbornBirds: (entry at: 'newborns' ifAbsent: [ 0 ]) ] ]

]

{ #category : 'board' }
PCBClient >> applyCounts: someAssociations [
	someAssociations withIndexDo: [ :each :index |
		index <= serverCounts size ifTrue: [ serverCounts at: index put: each ] ].
	self refreshHarvesters

]

{ #category : 'board' }
PCBClient >> applyHarvesters: values [
	self applyCounts: (values collect: [ :entries |
		| mine theOthers |
		mine := 0.
		theOthers := 0.
		entries do: [ :entry |
			(entry at: 'household' ifAbsent: [ '' ]) = name
				ifTrue: [ mine := mine + (entry at: 'count' ifAbsent: [ 0 ]) ]
				ifFalse: [ theOthers := theOthers + (entry at: 'count' ifAbsent: [ 0 ]) ] ].
		mine -> theOthers ])

]

{ #category : 'board' }
PCBClient >> applyProtection: values [
	values withIndexDo: [ :value :index |
		index <= serverProtection size ifTrue: [ serverProtection at: index put: value == true ] ].
	self refreshProtection

]

{ #category : 'testing' }
PCBClient >> canMoveHarvesters [
	^ self isHousehold and: [ turn = 'households' and: [ locked not ] ]

]

{ #category : 'testing' }
PCBClient >> canProtectZones [
	^ self isRanger and: [ turn = 'ranger' and: [ locked not ] ]

]

{ #category : 'testing' }
PCBClient >> canSend [
	^ self canMoveHarvesters or: [ self canProtectZones ]

]

{ #category : 'accessing' }
PCBClient >> cellNumbered: anId [
	^ cells at: anId

]

{ #category : 'accessing' }
PCBClient >> cells [
	^ cells

]

{ #category : 'accessing' }
PCBClient >> charts [
	^ charts

]

{ #category : 'actions' }
PCBClient >> clickOnCell: aCell [
	self canMoveHarvesters ifTrue: [ ^ self placeHarvesterOn: aCell ].
	self canProtectZones ifTrue: [ ^ self toggleProtectionOf: aCell ]

]

{ #category : 'connection' }
PCBClient >> close [
	self disconnect.
	self stopTicker

]

{ #category : 'accessing' }
PCBClient >> connection [
	^ connection

]

{ #category : 'accessing' }
PCBClient >> connection: aConnection [
	connection := aConnection

]

{ #category : 'connection' }
PCBClient >> connectionStatus: aSymbol [
	connected := aSymbol = #connected.
	self notifyChanged

]

{ #category : 'turns' }
PCBClient >> defaultInstructions [
	self isHousehold ifTrue: [
		turn = 'ranger' ifTrue: [ ^ 'Waiting for the Ranger to protect zones...' ].
		turn = 'households' ifFalse: [ ^ 'Waiting for the game master to start the next turn...' ].
		locked ifTrue: [ ^ 'Waiting for the round to resolve...' ].
		^ 'Click a cell to send a harvester there, right-click (or shift-click) to take one back, then send.' ].
	self isRanger ifTrue: [
		turn = 'households' ifTrue: [ ^ 'Waiting for Households to move their harvesters...' ].
		turn = 'ranger' ifFalse: [ ^ 'Waiting for the game master to start the next turn...' ].
		locked ifTrue: [ ^ 'Waiting for Households to take their turn...' ].
		^ 'Click up to ' , self class maxProtectedZones printString , ' cells to protect, then send.' ].
	role = 'GameMaster' ifTrue: [
		^ 'This name has the GameMaster role. In Cormas, give it the Household or Ranger role, then join again.' ].
	^ 'You have no role in this game. Ask the game master to give you a role in Cormas, then join again.'

]

{ #category : 'private' }
PCBClient >> defer: aBlock [
	deferBlock value: aBlock

]

{ #category : 'accessing' }
PCBClient >> deferBlock: aBlock [
	deferBlock := aBlock

]

{ #category : 'connection' }
PCBClient >> disconnect [
	connection stop.
	connected := false

]

{ #category : 'accessing' }
PCBClient >> finalResults [
	^ finalResults

]

{ #category : 'messages' }
PCBClient >> handle: aDictionary [
	| selector |
	selector := self class handlers
		at: (aDictionary at: 'type' ifAbsent: [ ^ self ])
		ifAbsent: [ ^ self ].
	self perform: selector with: aDictionary.
	self notifyChanged

]

{ #category : 'handlers' }
PCBClient >> handleBiomass: aDictionary [
	self applyBiomass: (aDictionary at: 'values')

]

{ #category : 'handlers' }
PCBClient >> handleBirds: aDictionary [
	self applyBirds: (aDictionary at: 'values')

]

{ #category : 'handlers' }
PCBClient >> handleCharts: aDictionary [
	charts := aDictionary.
	finalResults := Dictionary new.
	showRoundResult := false

]

{ #category : 'handlers' }
PCBClient >> handleError: aDictionary [
	self showError: 'Error: ' , (self reasonOf: aDictionary) asString

]

{ #category : 'handlers' }
PCBClient >> handleGameOver: aDictionary [
	locked := true.
	(aDictionary at: 'session' ifAbsent: [ 2 ]) = 1
		ifTrue: [ self pauseTurns: 'Session 1 is over' text: 'Here are your results. Session 2 will start soon.' ]
		ifFalse: [ self pauseTurns: 'Game over' text: 'The game is over. Thank you for playing!!' ].
	showRoundResult := false.
	finalResults := aDictionary

]

{ #category : 'handlers' }
PCBClient >> handleGameStarted: aDictionary [
	role := (self payloadOf: aDictionary) at: 'role' ifAbsent: [ role ].
	view := #game.
	self updateTexts

]

{ #category : 'handlers' }
PCBClient >> handleHarvesters: aDictionary [
	self applyHarvesters: (aDictionary at: 'values')

]

{ #category : 'handlers' }
PCBClient >> handleProtection: aDictionary [
	self applyProtection: (aDictionary at: 'values')

]

{ #category : 'handlers' }
PCBClient >> handleRegenerated: aDictionary [
	locked := true.
	self
		pauseTurns: 'Round ' , (aDictionary at: 'round') printString , ': biomass regeneration'
		text: 'Look at the new biomass on the grid. Waiting for the game master...'

]

{ #category : 'handlers' }
PCBClient >> handleRegistered: aDictionary [
	name := (self payloadOf: aDictionary) at: 'name' ifAbsent: [ name ].
	connected := true.
	role isEmpty ifTrue: [
		view := #waiting.
		self show: '' ]

]

{ #category : 'handlers' }
PCBClient >> handleRejected: aDictionary [
	(self reasonOf: aDictionary) = 'name-taken' ifFalse: [ ^ self ].
	self leave.
	self showError: 'This name is already used by a connected player. Choose another name.'

]

{ #category : 'handlers' }
PCBClient >> handleReplaced: aDictionary [
	self leave.
	self showError: 'This name was opened in another window. Join again to play here.'

]

{ #category : 'handlers' }
PCBClient >> handleRound: aDictionary [
	| newRound |
	newRound := (aDictionary at: 'round') ~= round.
	round := aDictionary at: 'round'.
	finalResults := Dictionary new.
	newRound ifFalse: [ ^ self ].
	lastAction := #().
	self resetSelections.
	self unlock.
	round > 1
		ifTrue: [ self pauseTurns: 'Round ' , round printString text: 'The game master will start the round.' ]
		ifFalse: [ self pauseTurns ]

]

{ #category : 'handlers' }
PCBClient >> handleRoundEnded: aDictionary [
	locked := true.
	self
		pauseTurns: 'Round ' , (aDictionary at: 'round') printString , ' is over'
		text: 'Look at your harvest and the newborn birds. Waiting for the game master...'

]

{ #category : 'handlers' }
PCBClient >> handleRoundResult: aDictionary [
	roundResult := aDictionary.
	showRoundResult := true

]

{ #category : 'handlers' }
PCBClient >> handleSessionStarted: aDictionary [
	charts := Dictionary new.
	round := 0.
	lastAction := #().
	self resetSelections.
	self unlock.
	finalResults := Dictionary new.
	showRoundResult := false.
	self
		pauseTurns: 'Session ' , (aDictionary at: 'session') printString
		text: 'Same role and family, new board. Waiting for the game master to start round 1...'

]

{ #category : 'handlers' }
PCBClient >> handleShowBirds: aDictionary [
	birdsVisible := (aDictionary at: 'show' ifAbsent: [ false ]) == true

]

{ #category : 'handlers' }
PCBClient >> handleState: aDictionary [
	| roundNumber turnName phase sent |
	self handleGameStarted: (Dictionary new
		at: 'payload' put: (Dictionary new at: 'role' put: (aDictionary at: 'role'); yourself);
		yourself).
	self harvesterCount: (aDictionary at: 'harvesterCount' ifAbsent: [ 0 ]).
	self applyBiomass: (aDictionary at: 'biomass' ifAbsent: [ #() ]).
	self applyBirds: (aDictionary at: 'birds' ifAbsent: [ #() ]).
	self applyProtection: (aDictionary at: 'protection' ifAbsent: [ #() ]).
	self applyCounts: ((aDictionary at: 'harvesters' ifAbsent: [ #() ]) collect: [ :each |
		(each at: 'mine' ifAbsent: [ 0 ]) -> (each at: 'others' ifAbsent: [ 0 ]) ]).
	aDictionary at: 'finalResults' ifPresent: [ :final | ^ self handleGameOver: final ].
	aDictionary at: 'roundResult' ifPresent: [ :result | self handleRoundResult: result ].
	roundNumber := aDictionary at: 'round' ifAbsent: [ 0 ].
	turnName := aDictionary at: 'turn' ifAbsent: [ '' ].
	phase := aDictionary at: 'phase' ifAbsent: [ '' ].
	turnName isEmpty ifFalse: [
		sent := (self sentInRound: roundNumber turn: turnName)
			ifTrue: [ lastAction ]
			ifFalse: [ #() ].
		lastAction := #().
		self handleRound: (self roundMessage: roundNumber).
		self handleTurn: ((self roundMessage: roundNumber)
			at: 'turn' put: turnName;
			at: 'seconds' put: (aDictionary at: 'secondsLeft' ifAbsent: [ 0 ]);
			yourself).
		lastAction := sent.
		(aDictionary at: 'submitted' ifAbsent: [ false ]) == true
			ifTrue: [ self lock ]
			ifFalse: [
				sent ifNotEmpty: [
					self sendNow: sent third.
					self lock ] ].
		^ self ].
	(#( 'rangerDone' 'householdsDone' ) includes: phase) ifTrue: [
		self handleRound: (self roundMessage: roundNumber).
		^ self handleTurnEnded: aDictionary ].
	phase = 'newBiomass' ifTrue: [ ^ self handleRound: (self roundMessage: roundNumber) ].
	phase = 'regenerated' ifTrue: [ ^ self handleRegenerated: (self roundMessage: roundNumber) ].
	roundNumber > 0 ifTrue: [ self handleRoundEnded: (self roundMessage: roundNumber) ]

]

{ #category : 'handlers' }
PCBClient >> handleTurn: aDictionary [
	showRoundResult := false.
	round := aDictionary at: 'round'.
	turn := aDictionary at: 'turn'.
	(self sentInRound: round turn: turn)
		ifTrue: [
			self sendNow: lastAction third.
			self lock ]
		ifFalse: [ self unlock ].
	self startCountdown: (aDictionary at: 'seconds' ifAbsent: [ 0 ]) - (aDictionary at: 'age' ifAbsent: [ 0 ])

]

{ #category : 'handlers' }
PCBClient >> handleTurnEnded: aDictionary [
	self pauseTurns

]

{ #category : 'actions' }
PCBClient >> harvesterCells [
	^ placement reject: [ :each | each = self class homeCell ]

]

{ #category : 'board' }
PCBClient >> harvesterCount: aNumber [
	(aNumber = 0 or: [ aNumber = placement size ]) ifTrue: [ ^ self ].
	placement := Array new: aNumber withAll: self class homeCell.
	self refreshHarvesters

]

{ #category : 'accessing' }
PCBClient >> harvestersAtHome [
	^ placement count: [ :each | each = self class homeCell ]

]

{ #category : 'testing' }
PCBClient >> hasCharts [
	^ charts notEmpty

]

{ #category : 'testing' }
PCBClient >> hasFinalResults [
	^ finalResults notEmpty

]

{ #category : 'initialization' }
PCBClient >> initialize [
	super initialize.
	url := 'ws://localhost:8080/ws'.
	name := ''.
	role := ''.
	round := 0.
	turn := ''.
	turnEndsAt := DateAndTime now.
	counting := false.
	lastAction := #().
	roundResult := Dictionary new.
	charts := Dictionary new.
	finalResults := Dictionary new.
	ticker := [ ] newProcess.
	ticking := false.
	noticeAt := DateAndTime now.
	connection := PCBConnection url: url name: name token: ''.
	view := #login.
	connected := false.
	announcer := Announcer new.
	deferBlock := [ :aBlock | aBlock value ].
	me := PCBHousehold new
		index: 1;
		color: (Color fromHexString: '2A78D6');
		yourself.
	others := PCBHousehold new
		index: 2;
		color: Color black;
		yourself.
	cells := (1 to: self class columns * self class rows) collect: [ :id |
		PCBClientCell new
			id: id;
			row: id - 1 // self class columns + 1;
			column: id - 1 \\ self class columns + 1;
			yourself ].
	serverCounts := Array new: cells size withAll: 0 -> 0.
	serverProtection := Array new: cells size withAll: false.
	placement := Array new: self class defaultHarvesterCount withAll: self class homeCell.
	protectedSelection := OrderedCollection new.
	locked := false.
	birdsVisible := false.
	showRoundResult := false.
	statusText := ''.
	instructionsText := ''.
	notice := ''.
	noticeIsError := false

]

{ #category : 'accessing' }
PCBClient >> instructionsText [
	^ instructionsText

]

{ #category : 'testing' }
PCBClient >> isConnected [
	^ connected

]

{ #category : 'testing' }
PCBClient >> isHousehold [
	^ role = 'Household'

]

{ #category : 'testing' }
PCBClient >> isLocked [
	^ locked

]

{ #category : 'testing' }
PCBClient >> isLoggingIn [
	^ view = #login or: [ view = #connecting ]

]

{ #category : 'testing' }
PCBClient >> isPlaying [
	^ view = #game

]

{ #category : 'testing' }
PCBClient >> isRanger [
	^ role = 'Ranger'

]

{ #category : 'testing' }
PCBClient >> isWaiting [
	^ view = #waiting

]

{ #category : 'connection' }
PCBClient >> join: aName [
	| trimmed |
	trimmed := aName trimBoth.
	trimmed size < 3 ifTrue: [ ^ self showError: 'Your name must have at least 3 letters' ].
	name := trimmed.
	self disconnect.
	connection := (PCBConnection url: url name: name token: (self class tokenFor: name))
		whenMessageDo: [ :message | self defer: [ self receive: message ] ];
		whenStatusChangedDo: [ :status | self defer: [ self connectionStatus: status ] ];
		yourself.
	view := #connecting.
	self show: 'Connecting to ' , url , '...'.
	connection start.
	self startTicker.
	self notifyChanged

]

{ #category : 'accessing' }
PCBClient >> lastAction [
	^ lastAction

]

{ #category : 'connection' }
PCBClient >> leave [
	self disconnect.
	view := #login.
	role := ''.
	self show: ''.
	self notifyChanged

]

{ #category : 'turns' }
PCBClient >> lock [
	locked := true.
	self refreshHarvesters.
	self updateTexts

]

{ #category : 'accessing' }
PCBClient >> me [
	^ me

]

{ #category : 'accessing' }
PCBClient >> name [
	^ name

]

{ #category : 'accessing' }
PCBClient >> notice [
	^ notice

]

{ #category : 'testing' }
PCBClient >> noticeIsError [
	^ noticeIsError

]

{ #category : 'private' }
PCBClient >> notifyChanged [
	announcer announce: (PCBClientChanged new client: self; yourself)

]

{ #category : 'accessing' }
PCBClient >> others [
	^ others

]

{ #category : 'turns' }
PCBClient >> pauseTurns [
	self stopCountdown.
	turn := ''.
	self refreshProtection.
	self updateTexts

]

{ #category : 'turns' }
PCBClient >> pauseTurns: aStatusString text: anInstructionsString [
	self pauseTurns.
	statusText := aStatusString.
	instructionsText := anInstructionsString

]

{ #category : 'messages' }
PCBClient >> payloadOf: aDictionary [
	^ aDictionary at: 'payload' ifAbsent: [ Dictionary new ]

]

{ #category : 'actions' }
PCBClient >> placeHarvesterOn: aCell [
	| index |
	index := placement indexOf: self class homeCell.
	index = 0 ifTrue: [ ^ self showError: 'All your harvesters are placed. Right-click a cell to take one back.' ].
	placement at: index put: aCell id.
	self refreshHarvesters.
	self notifyChanged

]

{ #category : 'accessing' }
PCBClient >> protectedSelection [
	^ protectedSelection

]

{ #category : 'messages' }
PCBClient >> reasonOf: aDictionary [
	^ (self payloadOf: aDictionary) at: 'reason' ifAbsent: [ aDictionary at: 'reason' ifAbsent: [ 'unknown' ] ]

]

{ #category : 'messages' }
PCBClient >> receive: aDictionary [
	[ self handle: aDictionary ]
		on: Error
		do: [ :e | ('[PlanetC player] cannot handle ' , aDictionary printString , ': ' , e messageText asString) traceCr ]

]

{ #category : 'board' }
PCBClient >> refreshHarvesters [
	cells withIndexDo: [ :cell :index |
		| counts pending |
		counts := serverCounts at: index.
		pending := locked
			ifTrue: [ 0 ]
			ifFalse: [ placement count: [ :each | each = index ] ].
		cell counts: {
			me -> (counts key + pending).
			others -> counts value } ]

]

{ #category : 'board' }
PCBClient >> refreshProtection [
	| choosing |
	choosing := self isRanger and: [ turn = 'ranger' ].
	cells withIndexDo: [ :cell :index |
		cell protected: ((serverProtection at: index)
			or: [ choosing and: [ protectedSelection includes: index ] ]) ]

]

{ #category : 'turns' }
PCBClient >> resetSelections [
	placement := Array new: placement size withAll: self class homeCell.
	protectedSelection removeAll.
	self refreshHarvesters.
	self refreshProtection

]

{ #category : 'accessing' }
PCBClient >> role [
	^ role

]

{ #category : 'accessing' }
PCBClient >> roleText [
	^ name asString , ' - ' , role asString

]

{ #category : 'accessing' }
PCBClient >> round [
	^ round

]

{ #category : 'messages' }
PCBClient >> roundMessage: aRound [
	^ Dictionary new
		at: 'round' put: aRound;
		yourself

]

{ #category : 'accessing' }
PCBClient >> roundResult [
	^ roundResult

]

{ #category : 'actions' }
PCBClient >> secondaryClickOnCell: aCell [
	| index |
	self canMoveHarvesters ifFalse: [ ^ self ].
	index := (placement size to: 1 by: -1)
		detect: [ :i | (placement at: i) = aCell id ]
		ifNone: [ ^ self ].
	placement at: index put: self class homeCell.
	self refreshHarvesters.
	self notifyChanged

]

{ #category : 'accessing' }
PCBClient >> secondsLeft [
	counting ifFalse: [ ^ 0 ].
	^ (turnEndsAt - DateAndTime now) asSeconds max: 0

]

{ #category : 'actions' }
PCBClient >> sendAction: aDictionary [
	lastAction := { round. turn. aDictionary }.
	self lock.
	(self sendNow: aDictionary) ifFalse: [
		^ self showError: 'Connection lost. Your choice will be sent when the connection is back.' ].
	self notifyChanged

]

{ #category : 'actions' }
PCBClient >> sendChoice [
	self canMoveHarvesters ifTrue: [
		^ self sendAction: (Dictionary new
			at: 'type' put: 'move';
			at: 'harvesterCells' put: self harvesterCells;
			yourself) ].
	self canProtectZones ifTrue: [
		^ self sendAction: (Dictionary new
			at: 'type' put: 'protect';
			at: 'cells' put: protectedSelection asArray;
			yourself) ].
	self showError: 'You can only send your choice during your turn'

]

{ #category : 'connection' }
PCBClient >> sendNow: aDictionary [
	^ connection send: aDictionary

]

{ #category : 'turns' }
PCBClient >> sentInRound: aRound turn: aTurn [
	^ lastAction notEmpty and: [ lastAction first = aRound and: [ lastAction second = aTurn ] ]

]

{ #category : 'private' }
PCBClient >> show: aString [
	notice := aString.
	noticeIsError := false.
	noticeAt := DateAndTime now

]

{ #category : 'private' }
PCBClient >> showError: aString [
	self show: aString.
	noticeIsError := true.
	self notifyChanged

]

{ #category : 'testing' }
PCBClient >> showsBirds [
	^ self isHousehold not or: [ birdsVisible ]

]

{ #category : 'testing' }
PCBClient >> showsBoard [
	^ finalResults isEmpty

]

{ #category : 'testing' }
PCBClient >> showsRoundResult [
	^ showRoundResult

]

{ #category : 'turns' }
PCBClient >> startCountdown: seconds [
	turnEndsAt := DateAndTime now + (seconds max: 0) seconds.
	counting := true.
	self updateTexts

]

{ #category : 'private' }
PCBClient >> startTicker [
	ticking ifTrue: [ ^ self ].
	ticking := true.
	ticker := [
		[ true ] whileTrue: [
			(Delay forSeconds: 1) wait.
			self defer: [ self tick ] ] ]
		forkAt: Processor userBackgroundPriority
		named: 'PlanetC player: ticker'

]

{ #category : 'accessing' }
PCBClient >> statusText [
	^ statusText

]

{ #category : 'turns' }
PCBClient >> stopCountdown [
	counting := false

]

{ #category : 'private' }
PCBClient >> stopTicker [
	ticking ifTrue: [ ticker terminate ].
	ticking := false

]

{ #category : 'private' }
PCBClient >> tick [
	| changed |
	changed := counting.
	(self isPlaying and: [ notice notEmpty and: [ (DateAndTime now - noticeAt) asSeconds >= 4 ] ])
		ifTrue: [
			notice := ''.
			changed := true ].
	changed ifTrue: [ self notifyChanged ]

]

{ #category : 'accessing' }
PCBClient >> timerText [
	| seconds |
	counting ifFalse: [ ^ '' ].
	seconds := self secondsLeft.
	^ 'Time left: ' , (seconds // 60) printString , ':' , ((seconds \\ 60) printString padLeftTo: 2 with: $0)

]

{ #category : 'actions' }
PCBClient >> toggleProtectionOf: aCell [
	(protectedSelection includes: aCell id)
		ifTrue: [ protectedSelection remove: aCell id ]
		ifFalse: [
			protectedSelection size >= self class maxProtectedZones ifTrue: [
				^ self showError: 'You can only protect ' , self class maxProtectedZones printString , ' zones' ].
			protectedSelection add: aCell id ].
	self refreshProtection.
	self notifyChanged

]

{ #category : 'accessing' }
PCBClient >> trayText [
	self canMoveHarvesters ifFalse: [ ^ '' ].
	^ 'Harvesters at home: ' , self harvestersAtHome printString , ' of ' , placement size printString

]

{ #category : 'accessing' }
PCBClient >> turn [
	^ turn

]

{ #category : 'turns' }
PCBClient >> unlock [
	locked := false.
	self refreshHarvesters.
	self updateTexts

]

{ #category : 'turns' }
PCBClient >> updateTexts [
	statusText := round = 0
		ifTrue: [ '' ]
		ifFalse: [
			'Round ' , round printString , (turn = 'ranger'
				ifTrue: [ ' - Ranger''s turn' ]
				ifFalse: [ turn = 'households' ifTrue: [ ' - Household''s turn' ] ifFalse: [ '' ] ]) ].
	instructionsText := self defaultInstructions

]

{ #category : 'accessing' }
PCBClient >> url [
	^ url

]

{ #category : 'accessing' }
PCBClient >> url: aString [
	url := aString

]

{ #category : 'accessing' }
PCBClient >> view [
	^ view

]

{ #category : 'accessing' }
PCBClient >> waitingText [
	^ 'Welcome, ' , name asString , '!! Waiting for the game to start...'

]
