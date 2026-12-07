Class {
	#name : 'PCBBlocPlayersPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'game',
		'players',
		'nameInput',
		'openButton',
		'playersTable',
		'closeButton',
		'closeAllButton',
		'refreshButton',
		'statusLabel'
	],
	#category : 'PlanetC-Bloc-Client',
	#package : 'PlanetC-Bloc-Client'
}

{ #category : 'actions' }
PCBBlocPlayersPresenter >> closeAllPlayers [
	players copy do: [ :each | self closePlayer: each ]

]

{ #category : 'actions' }
PCBBlocPlayersPresenter >> closePlayer: anElement [
	anElement client announcer unsubscribe: self.
	anElement client close.
	anElement isAttachedToSceneGraph ifTrue: [ anElement space close ].
	players remove: anElement ifAbsent: [ ].
	self refresh

]

{ #category : 'layout' }
PCBBlocPlayersPresenter >> defaultLayout [
	^ SpBoxLayout newTopToBottom
		borderWidth: 5;
		spacing: 10;
		add: (SpBoxLayout newLeftToRight
			spacing: 4;
			add: nameInput;
			add: openButton expand: false;
			yourself) expand: false;
		add: statusLabel expand: false;
		add: playersTable;
		add: (SpBoxLayout newLeftToRight
			spacing: 2;
			add: closeButton;
			add: closeAllButton;
			add: refreshButton width: 40;
			yourself) expand: false;
		yourself

]

{ #category : 'updating' }
PCBBlocPlayersPresenter >> deferRefresh [
	self application defer: [ self refresh ]

]

{ #category : 'private' }
PCBBlocPlayersPresenter >> inform: aString [
	statusLabel label: aString

]

{ #category : 'initialization' }
PCBBlocPlayersPresenter >> initializePresenters [
	nameInput := self newTextInput
		placeholder: 'Player name (3 letters or more)';
		yourself.
	openButton := self newButton
		label: 'Open a Bloc player';
		icon: (self iconNamed: #add);
		action: [ self openPlayer ];
		yourself.
	playersTable := self newTable
		addColumn: (SpStringTableColumn title: 'Player' evaluated: [ :element | element client name asString ]);
		addColumn: (SpStringTableColumn title: 'Role on the server' evaluated: [ :element | self serverRoleOf: element ]);
		addColumn: (SpStringTableColumn title: 'Window' evaluated: [ :element | self statusOf: element ]);
		yourself.
	closeButton := self newButton
		label: 'Close selected';
		icon: (self iconNamed: #delete);
		action: [ playersTable selectedItems do: [ :element | self closePlayer: element ] ];
		yourself.
	closeAllButton := self newButton
		label: 'Close all';
		action: [ self closeAllPlayers ];
		yourself.
	refreshButton := self newButton
		help: 'Refresh';
		icon: (self iconNamed: #refresh);
		action: [ self refresh ];
		yourself.
	statusLabel := self newLabel.
	self refresh

]

{ #category : 'actions' }
PCBBlocPlayersPresenter >> openPlayer [
	| name element |
	game server isRunning ifFalse: [
		^ self inform: 'Connect the server in the "Game server" tab first' ].
	name := nameInput text asString trimBoth.
	name size < 3 ifTrue: [ ^ self inform: 'The name must have at least 3 letters' ].
	(players anySatisfy: [ :each | each client name = name ]) ifTrue: [
		^ self inform: 'A Bloc window is already open for ' , name ].
	element := PCBClientElement openOn: self serverUrl name: name.
	element client announcer
		when: PCBClientChanged
		do: [ :anAnnouncement | self deferRefresh ]
		for: self.
	players add: element.
	nameInput text: ''.
	self refresh

]

{ #category : 'accessing' }
PCBBlocPlayersPresenter >> players [
	^ players

]

{ #category : 'updating' }
PCBBlocPlayersPresenter >> refresh [
	playersTable items: players asArray.
	game server isRunning
		ifTrue: [ self inform: 'Players will connect to ' , self serverUrl ]
		ifFalse: [ self inform: 'Connect the server in the "Game server" tab first' ]

]

{ #category : 'private' }
PCBBlocPlayersPresenter >> serverRoleOf: anElement [
	| client |
	game server isRunning ifFalse: [ ^ '(server stopped)' ].
	client := game server clients
		detect: [ :each | each name = anElement client name ]
		ifNone: [ ^ '(not connected)' ].
	^ client role roleName

]

{ #category : 'accessing' }
PCBBlocPlayersPresenter >> serverUrl [
	^ 'ws://localhost:' , game server portNumber printString , '/ws'

]

{ #category : 'accessing - model' }
PCBBlocPlayersPresenter >> setModelBeforeInitialization: aGame [
	game := aGame.
	players := OrderedCollection new

]

{ #category : 'private' }
PCBBlocPlayersPresenter >> statusOf: anElement [
	| client |
	client := anElement client.
	anElement isAttachedToSceneGraph ifFalse: [ ^ 'closed' ].
	client isLoggingIn ifTrue: [ ^ 'connecting' ].
	client isConnected ifFalse: [ ^ 'reconnecting' ].
	client isWaiting ifTrue: [ ^ 'waiting for the start' ].
	^ 'playing (' , client role asString , ')'

]
