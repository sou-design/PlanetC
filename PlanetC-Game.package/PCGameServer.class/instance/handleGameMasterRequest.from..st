as yet unclassified
handleGameMasterRequest: aDictionary from: aClient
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