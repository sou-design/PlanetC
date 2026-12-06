Class {
	#name : 'PCGameServer',
	#superclass : 'CMGameServer',
	#instVars : [
		'agents',
		'game'
	],
	#category : 'PlanetC-Game',
	#package : 'PlanetC-Game'
}

{ #category : 'as yet unclassified' }
PCGameServer class >> web: aFileName [
	^ ((IceRepository registry detect: [ :r | r name = 'PlanetC' ]) location / 'web' / aFileName) contents
]

{ #category : 'projection' }
PCGameServer >> acceptProjection: aClient [
	(self isProjection: aClient) ifFalse: [ ^ self ].
	aClient sendMessage: (Dictionary new
		at: 'type' put: 'gmAccepted';
		at: 'addresses' put: self localNetworkAddresses;
		at: 'port' put: self portNumber;
		yourself)
]

{ #category : 'as yet unclassified' }
PCGameServer >> agentFor: aClient [
	^ agents at: aClient name
]

{ #category : 'initialization' }
PCGameServer >> assignAgents [
	agents := Dictionary new.
	self assignableRoles do: [ :role |
		| entities |
		entities := role entitiesIn: game cormasModel.
		(self playersOf: role) withIndexDo: [ :client :index |
			agents at: client name put: (entities at: index) ] ]
]

{ #category : 'as yet unclassified' }
PCGameServer >> assignRanger: aPlayer [
	self players
		do: [ :c | c role: PCHouseHoldRole ].
	aPlayer role: PCRangerRole
]

{ #category : 'as yet unclassified' }
PCGameServer >> assignRole: aRoleName toPlayerNamed: aPlayerName [
	| player role |
	game phase = 'lobby' ifFalse: [ ^ 'notInLobby' ].
	player := self players
		detect: [ :c | c name = aPlayerName ]
		ifNone: [ ^ 'unknownPlayer' ].
	aRoleName isEmpty
		ifTrue: [ player role: CMGameNoRole ]
		ifFalse: [
			role := self assignableRoles
				detect: [ :r | r roleName = aRoleName ]
				ifNone: [ ^ 'unknownRole' ].
			role = PCRangerRole
				ifTrue: [ self assignRanger: player ]
				ifFalse: [
					(player role ~= role and: [ (self playersOf: role) size >= (self capacityOf: role) ])
						ifTrue: [ ^ 'roleFull' ].
					player role: role ] ].
	whenClientConnectedBlock value: player.
	^ 'ok'
]

{ #category : 'as yet unclassified' }
PCGameServer >> assignableRoles [
	^ game availableRoles reject: [ :role | role = PCGameMasterRole ]
]

{ #category : 'testing' }
PCGameServer >> canStart [
	^ (self players allSatisfy: #hasRole)
		and: [ (self playersOf: PCHouseHoldRole) notEmpty
		and: [ (self playersOf: PCRangerRole) notEmpty
		and: [ self assignableRoles allSatisfy: [ :r | (self playersOf: r) size <= (self capacityOf: r) ] ] ] ]
]

{ #category : 'as yet unclassified' }
PCGameServer >> capacityOf: aRole [
	^ aRole = PCRangerRole
		ifTrue: [ 1 ]
		ifFalse: [20]
]

{ #category : 'as yet unclassified' }
PCGameServer >> clientRegistered: aClient [
	game catchUp: aClient
]

{ #category : 'accessing' }
PCGameServer >> game [

	^ game
]

{ #category : 'accessing' }
PCGameServer >> game: anObject [

	game := anObject
]

{ #category : 'as yet unclassified' }
PCGameServer >> gameMasterPage [
	^ self class web: 'gm.html'
]

{ #category : 'as yet unclassified' }
PCGameServer >> handleData: aDictionary forClient: aClient [
	| type |
	[ type := aDictionary at: 'type' ifAbsent: [ ^ self ].
	type = 'ping' ifTrue: [ ^ aClient sendPongMessage ].
	type = 'projectionLogin' ifTrue: [ ^ self acceptProjection: aClient ].
	(type beginsWith: 'gm') ifTrue: [ ^ self handleGameMasterRequest: aDictionary from: aClient ].
	type = 'move' ifTrue: [
		game phase = 'householdsTurn' ifFalse: [ ^ self ].
		^ game move: (aDictionary at: 'harvesterCells') for: (self agentFor: aClient) ].
	type = 'protect' ifTrue: [ ^ game protect: (aDictionary at: 'cells') ] ]
		on: Error
		do: [ :e | self log: 'Bad message from ', aClient name, ': ', e messageText ]
]

{ #category : 'as yet unclassified' }
PCGameServer >> handleGameMasterRequest: aDictionary from: aClient [
	| type players reply answer canStart seconds |
	type := aDictionary at: 'type'.

	type = 'gmLogin' ifTrue: [
		aClient name = '[GM]' ifFalse: [ ^ self acceptProjection: aClient ].
		aClient role: PCGameMasterRole.
		^ aClient sendMessage: (Dictionary new
			at: 'type' put: 'gmAccepted';
			at: 'addresses' put: self localNetworkAddresses;
			at: 'port' put: self portNumber;
			yourself) ].

	((self isProjection: aClient) and: [ #( 'gmPlayers' 'gmGrid' ) includes: type ])
		ifFalse: [ (aClient role = PCGameMasterRole and: [ aClient name = '[GM]' ]) ifFalse: [ ^ self ] ].
	players := self players.
	canStart := self canStart.
	reply := Dictionary new at: 'type' put: type; yourself.
	answer := [ :result | aClient sendMessage: (reply at: 'result' put: result; yourself) ].

	type = 'gmPlayers' ifTrue: [
		reply
			at: 'phase' put: game phase;
			at: 'session' put: game session;
			at: 'canStart' put: canStart;
			at: 'roles' put: (self assignableRoles collect: [ :r |
				Dictionary new
					at: 'name' put: r roleName;
					at: 'assigned' put: (self playersOf: r) size;
					at: 'capacity' put: (self capacityOf: r);
					yourself ]);
			at: 'players' put: ((players sorted: [ :a :b | a name asLowercase <= b name asLowercase ])
				collect: [ :c |
					Dictionary new
						at: 'name' put: c name;
						at: 'connected' put: c isConnected;
						at: 'role' put: (c hasRole ifTrue: [ c role roleName ] ifFalse: [ '' ]);
						yourself ]).
		game phase = 'lobby' ifFalse: [
			reply
				at: 'round' put: game cormasModel currentStep;
				at: 'maxRounds' put: game cormasModel maxSteps ].
		^ aClient sendMessage: reply ].

	type = 'gmGrid' ifTrue: [
		game phase = 'lobby' ifFalse: [ game broadcastState ].
		game phase = 'householdsDone' ifTrue: [ game broadcastMoves ].
		^ self ].

	type = 'gmStart' ifTrue: [
		game phase = 'lobby' ifFalse: [ ^ answer value: 'alreadyStarted' ].
		canStart ifFalse: [ ^ answer value: 'missingRoles' ].
		game startGame.
		^ answer value: 'started' ].

	type = 'gmProceed' ifTrue: [
		seconds := (((aDictionary at: 'seconds' ifAbsent: [ 60 ]) asInteger) max: 5) min: 3600.
		^ answer value: (game proceed: seconds) ].

	type = 'gmAssignRole' ifTrue: [
		^ answer value: (self
			assignRole: (aDictionary at: 'role' ifAbsent: [ '' ])
			toPlayerNamed: (aDictionary at: 'player' ifAbsent: [ '' ])) ].
	type = 'gmNextSession' ifTrue: [
		^ answer value: ([ game startSecondSession ] on: Error do: [ :e | e messageText ]) ].
	type = 'gmFinish' ifTrue: [ ^ answer value: game finish ].

	type = 'gmShowCharts' ifTrue: [
		^ self broadcast: (game resultsMessage at: 'type' put: 'charts'; yourself) ].

	type = 'gmShowBirds' ifTrue: [ ^ self broadcast: (Dictionary new at: 'type' put: 'showBirds'; at: 'show' put: (aDictionary at: 'show'); yourself) ].

	type = 'gmMove' ifTrue: [
		^ answer value: (game
			changeMove: (aDictionary at: 'harvesterCells')
			ofHousehold: (aDictionary at: 'household')) ]
]

{ #category : 'as yet unclassified' }
PCGameServer >> householdClients [
	^ self playersOf: PCHouseHoldRole
]

{ #category : 'initialization' }
PCGameServer >> initialize [
	super initialize.
	agents := Dictionary new
]

{ #category : 'projection' }
PCGameServer >> isProjection: aClient [
	^ self projection isProjection: aClient
]

{ #category : 'as yet unclassified' }
PCGameServer >> localNetworkAddresses [
	| file command output addresses rank |
	file := FileLocator temp / 'cormas-ipconfig.txt'.
	command := OSPlatform current isWindows
		ifTrue: [ 'ipconfig > "' , file fullName , '"' ]
		ifFalse: [ '(ip -4 -o addr || /sbin/ifconfig) > "' , file fullName , '" 2>/dev/null' ].
	output := [
		LibC runCommand: command.
		file exists
			ifTrue: [ file binaryReadStreamDo: [ :stream | stream upToEnd asString ] ]
			ifFalse: [ '' ] ]
		on: Error
		do: [ :e | self log: 'Could not read the network configuration: ' , e printString. '' ].
	file ensureDelete.

	addresses := OrderedCollection new.
	output lines do: [ :line |
		| marker found |
		marker := #( 'IPv4' 'inet ' ) detect: [ :each | line includesSubstring: each ] ifNone: [ nil ].
		marker ifNotNil: [
			found := (line copyFrom: (line findString: marker) + marker size to: line size)
				allRegexMatches: '\d+\.\d+\.\d+\.\d+'.
			found ifNotEmpty: [ addresses addIfNotPresent: found first ] ] ].
	addresses := addresses reject: [ :each | (each beginsWith: '127.') or: [ each beginsWith: '169.254.' ] ].

	rank := [ :ip |
		(ip beginsWith: '192.168.') ifTrue: [ 1 ] ifFalse: [
		(ip beginsWith: '10.') ifTrue: [ 2 ] ifFalse: [
		(ip beginsWith: '172.') ifTrue: [ 3 ] ifFalse: [ 4 ] ] ] ].
	^ (addresses asSortedCollection: [ :a :b | (rank value: a) <= (rank value: b) ]) asArray
]

{ #category : 'as yet unclassified' }
PCGameServer >> nameFor: anAgent [
	^ agents keyAtValue: anAgent ifAbsent: [ '' ]
]

{ #category : 'accessing' }
PCGameServer >> players [
	^ self clients reject: [ :c | c role = PCGameMasterRole or: [ self isProjection: c ] ]
]

{ #category : 'as yet unclassified' }
PCGameServer >> playersOf: aRole [
	^ self clients select: [ :c | c role = aRole ]
]

{ #category : 'as yet unclassified' }
PCGameServer >> publishState [
	(mutex critical: [ self clients copy ]) do: [ :client | game catchUp: client ]
]

{ #category : 'as yet unclassified' }
PCGameServer >> refuses: aClient [
	^ aClient name = '[GM]'
		and: [ (aClient handshake at: 'gameMaster' ifAbsent: [ false ]) ~= true ]
]

{ #category : 'accessing' }
PCGameServer >> startOn: aPortNumber [
	| wsDelegate dispatcher |
	server ifNotNil: [ self error: 'Already running!' ].
	self stopOtherServersOn: aPortNumber.
	game newGame.
	dispatcher := ZnDispatcherDelegate new.
	wsDelegate := ZnWebSocketDelegate map: '/' to: [ :ws | self handleWebSocket: ws ].

	dispatcher map: '/ws' to: [ :request :response | wsDelegate handleRequest: request ].
	self mapSharedFilesOn: dispatcher.
	dispatcher map: '/' to: [ :request :response |
		response entity: (ZnEntity html: (self class web: 'index.html')).
		response headers at: 'Cache-Control' put: 'no-store'.
		response ].
	dispatcher map: '/style.css' to: [ :request :response |
		response entity: (ZnEntity with: (self class web: 'style.css') type: (ZnMimeType fromString: 'text/css')).
		response headers at: 'Cache-Control' put: 'no-store'.
		response ].
	dispatcher map: '/app.js' to: [ :request :response |
		response entity: (ZnEntity with: (self class web: 'app.js') type: (ZnMimeType fromString: 'application/javascript')).
		response headers at: 'Cache-Control' put: 'no-store'.
		response ].
	dispatcher map: '/gm' to: [ :request :response |
		response entity: (ZnEntity html: (self class web: 'gm.html')).
		response headers at: 'Cache-Control' put: 'no-store'.
		response ].
	dispatcher map: '/gm.css' to: [ :request :response |
		response entity: (ZnEntity with: (self class web: 'gm.css') type: (ZnMimeType fromString: 'text/css')).
		response headers at: 'Cache-Control' put: 'no-store'.
		response ].
	dispatcher map: '/gm.js' to: [ :request :response |
		response entity: (ZnEntity with: (self class web: 'gm.js') type: (ZnMimeType fromString: 'application/javascript')).
		response headers at: 'Cache-Control' put: 'no-store'.
		response ].
	dispatcher map: '/charts.js' to: [ :request :response |
		response entity: (ZnEntity with: (self class web: 'charts.js') type: (ZnMimeType fromString: 'application/javascript')).
		response headers at: 'Cache-Control' put: 'no-store'.
		response ].
	dispatcher map: '/icons/bird.png' to: [ :request :response |
		response entity: (ZnEntity with: (PCModel folder / 'images' / 'bird.png') binaryContents type: (ZnMimeType fromString: 'image/png')) ].
	dispatcher map: '/icons/poussin.png' to: [ :request :response |
		response entity: (ZnEntity with: (PCModel folder / 'images' / 'poussin.png') binaryContents type: (ZnMimeType fromString: 'image/png')) ].

	server := self startZincFrom: aPortNumber.
	self log: 'Started a server at localhost:' , server port printString.
	server delegate: dispatcher
]
