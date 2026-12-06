Class {
	#name : 'PCReconnectionTest',
	#superclass : 'TestCase',
	#instVars : [
		'model',
		'game',
		'server'
	],
	#category : 'PlanetC-Model-Tests',
	#package : 'PlanetC-Model-Tests'
}

{ #category : 'splitjoin' }
PCReconnectionTest >> clientNamed: aName [
	^ server clients detect: [ :each | each name = aName ]
]

{ #category : 'splitjoin' }
PCReconnectionTest >> householdOf: aName [
	^ server agentFor: (self clientNamed: aName)
]

{ #category : 'splitjoin' }
PCReconnectionTest >> join: aName [
	| ws |
	ws := CMFakeWebSocket sayingBonjour: aName.
	server handleWebSocket: ws.
	^ ws
]

{ #category : 'as yet unclassified' }
PCReconnectionTest >> othersIn: aState [
	^ (aState at: 'harvesters') inject: 0 into: [ :sum :each | sum + (each at: 'others') ]
]

{ #category : 'splitjoin' }
PCReconnectionTest >> phase: aString [
	game instVarNamed: 'phase' put: aString
]

{ #category : 'running' }
PCReconnectionTest >> setUp [
	super setUp.
	model := PCModel new.
	model nbFamilies: 2.
	model maxSteps: 5.
	model init.
	game := PCGame new.
	game cormasModel: model.
	server := game server
]

{ #category : 'splitjoin' }
PCReconnectionTest >> startGameWith: someNames [
	"Les joueurs arrivent, deviennent des familles, la partie démarre"
	someNames do: [ :each | self join: each ].
	server clients do: [ :each | each role: PCHouseHoldRole ].
	server assignAgents.
	self phase: 'ready'
]

{ #category : 'as yet unclassified' }
PCReconnectionTest >> stateOf: aFakeWebSocket [
	^ (aFakeWebSocket messages select: [ :each | (each at: 'type' ifAbsent: [ '' ]) = 'state' ]) last
]

{ #category : 'as yet unclassified' }
PCReconnectionTest >> testRangerGetsNoResult [
	| state |
	self startGameWith: #('alice').
	self join: 'rita'.
	(self clientNamed: 'rita') role: PCRangerRole.
	(self householdOf: 'alice') gains add: 5.
	state := self stateOf: (self join: 'rita').
	self assert: (state at: 'role') equals: 'Ranger'.
	self deny: (state includesKey: 'roundResult')
]

{ #category : 'as yet unclassified' }
PCReconnectionTest >> testRejoinAfterFinishGetsFinalResults [
	| state |
	self startGameWith: #('alice' 'bob').
	(self householdOf: 'alice') gains add: 5.
	self phase: 'ended'.
	game instVarNamed: 'finished' put: true.
	state := self stateOf: (self join: 'alice').
	self assert: (state includesKey: 'finalResults').
	self deny: (state includesKey: 'roundResult')
]

{ #category : 'as yet unclassified' }
PCReconnectionTest >> testRejoinAfterRoundGetsResult [
	| result |
	self startGameWith: #('alice' 'bob').
	(self householdOf: 'alice') gains add: 4; add: 6.
	result := (self stateOf: (self join: 'alice')) at: 'roundResult'.
	self assert: (result at: 'round') equals: 2.
	self assert: (result at: 'gain') equals: 6.
	self assert: (result at: 'total') equals: 10
]

{ #category : 'as yet unclassified' }
PCReconnectionTest >> testRejoinBeforeFirstRoundGetsNoResult [
	self startGameWith: #('alice' 'bob').
	self deny: ((self stateOf: (self join: 'alice')) includesKey: 'roundResult')
]

{ #category : 'as yet unclassified' }
PCReconnectionTest >> testRejoinBetweenTurnsGetsNoTurn [
	| state |
	self startGameWith: #('alice' 'bob').
	self phase: 'rangerDone'.
	state := self stateOf: (self join: 'alice').
	self assert: (state at: 'turn') equals: ''.
	self assert: (state at: 'secondsLeft') equals: 0
]

{ #category : 'as yet unclassified' }
PCReconnectionTest >> testRejoinDuringTurnGetsTimeLeft [
	| state |
	self startGameWith: #('alice' 'bob').
	self phase: 'householdsTurn'.
	self turnEndsIn: 30 seconds.
	state := self stateOf: (self join: 'alice').
	self assert: (state at: 'turn') equals: 'households'.
	self assert: (state at: 'round') equals: model currentStep.
	self assert: ((state at: 'secondsLeft') between: 28 and: 30)
]

{ #category : 'splitjoin' }
PCReconnectionTest >> testRejoinGetsGrid [
	| state |
	self startGameWith: #('alice' 'bob').
	state := self stateOf: (self join: 'alice').
	#('biomass' 'birds' 'protection' 'harvesters') do: [ :each |
		self assert: (state at: each) size equals: 20 ]
]

{ #category : 'as yet unclassified' }
PCReconnectionTest >> testRejoinGetsRoleBack [
	| ws |
	self startGameWith: #('alice' 'bob').
	ws := self join: 'alice'.
	self assert: (self clientNamed: 'alice') role equals: PCHouseHoldRole.
	self assert: ws types first equals: 'registered'.
	self assert: ((self stateOf: ws) at: 'role') equals: 'Household'
]

{ #category : 'splitjoin' }
PCReconnectionTest >> testRejoinInLobbyOnlyRegisters [
	| ws |
	self join: 'alice'.
	ws := self join: 'alice'.
	self assert: ws types equals: #('registered')
]

{ #category : 'tests' }
PCReconnectionTest >> testRejoinKeepsSameFamily [
	| before |
	self startGameWith: #('alice' 'bob').
	before := self householdOf: 'alice'.
	self join: 'alice'.
	self assert: (self householdOf: 'alice') identicalTo: before.
	self deny: (self householdOf: 'bob') == before
]

{ #category : 'splitjoin' }
PCReconnectionTest >> turnEndsIn: aDuration [
	game instVarNamed: 'turnEndsAt' put: DateAndTime now + aDuration
]
