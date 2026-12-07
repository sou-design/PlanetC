Class {
	#name : 'PCBConnection',
	#superclass : 'Object',
	#instVars : [
		'url',
		'name',
		'token',
		'player',
		'hasPlayer',
		'mutex',
		'running',
		'attempts',
		'lastMessageAt',
		'readProcess',
		'heartbeatProcess',
		'onMessage',
		'onStatus'
	],
	#category : 'PlanetC-Bloc-Client',
	#package : 'PlanetC-Bloc-Client'
}

{ #category : 'decoding' }
PCBConnection class >> decode: aString [
	| decoded |
	decoded := aString isString
		ifTrue: [ STONJSON fromString: aString ]
		ifFalse: [ aString ].
	decoded isString ifTrue: [ decoded := STONJSON fromString: decoded ].
	^ decoded

]

{ #category : 'instance creation' }
PCBConnection class >> url: aUrlString name: aName token: aToken [
	^ self new
		url: aUrlString;
		name: aName;
		token: aToken;
		yourself

]

{ #category : 'private' }
PCBConnection >> bonjourMessage [
	^ Dictionary new
		at: 'type' put: CMGameBonjourAction type;
		at: 'name' put: name;
		at: 'token' put: token;
		yourself

]

{ #category : 'private' }
PCBConnection >> closeSocket [
	| current open |
	mutex critical: [
		open := hasPlayer.
		current := player.
		hasPlayer := false ].
	open ifTrue: [ [ current disconnect ] on: Error do: [ :e | ] ]

]

{ #category : 'settings' }
PCBConnection >> deadAfterMilliseconds [
	^ 15000

]

{ #category : 'private' }
PCBConnection >> heartbeatLoop [
	[ running ] whileTrue: [
		(Delay forMilliseconds: self heartbeatMilliseconds) wait.
		self isConnected ifTrue: [
			(DateAndTime now - lastMessageAt) asMilliSeconds > self deadAfterMilliseconds
				ifTrue: [ self closeSocket ]
				ifFalse: [ self send: (Dictionary new at: 'type' put: 'ping'; yourself) ] ] ]

]

{ #category : 'settings' }
PCBConnection >> heartbeatMilliseconds [
	^ 5000

]

{ #category : 'initialization' }
PCBConnection >> initialize [
	super initialize.
	mutex := Mutex new.
	hasPlayer := false.
	running := false.
	attempts := 0.
	lastMessageAt := DateAndTime now.
	readProcess := [ ] newProcess.
	heartbeatProcess := [ ] newProcess.
	onMessage := [ :aDictionary | ].
	onStatus := [ :aSymbol | ]

]

{ #category : 'testing' }
PCBConnection >> isConnected [
	^ hasPlayer and: [ player isConnected ]

]

{ #category : 'testing' }
PCBConnection >> isRunning [
	^ running

]

{ #category : 'logging' }
PCBConnection >> log: aString [
	('[PlanetC player ' , name asString , '] ' , aString) traceCr

]

{ #category : 'accessing' }
PCBConnection >> name [
	^ name

]

{ #category : 'accessing' }
PCBConnection >> name: aString [
	name := aString

]

{ #category : 'private' }
PCBConnection >> openSocket [
	| newPlayer |
	newPlayer := (CMGameClient fromWebSocket: (ZnWebSocket to: url))
		name: name;
		yourself.
	mutex critical: [
		player := newPlayer.
		hasPlayer := true ].
	lastMessageAt := DateAndTime now.
	self send: self bonjourMessage.
	onStatus value: #connected

]

{ #category : 'private' }
PCBConnection >> readMessages [
	[ running and: [ self isConnected ] ] whileTrue: [
		[ self received: player readMessage ]
			on: ConnectionTimedOut
			do: [ :e | ] ]

]

{ #category : 'private' }
PCBConnection >> received: aParsedMessage [
	| message |
	lastMessageAt := DateAndTime now.
	message := [ self class decode: aParsedMessage ]
		on: Error
		do: [ :e |
			self log: 'Bad JSON from the server: ' , aParsedMessage printString.
			'' ].
	message isDictionary ifFalse: [ ^ self ].
	onMessage value: message

]

{ #category : 'settings' }
PCBConnection >> reconnectDelay [
	^ attempts = 0
		ifTrue: [ 300 ]
		ifFalse: [ 1000 * attempts min: 5000 ]

]

{ #category : 'private' }
PCBConnection >> runLoop [
	[ running ] whileTrue: [
		[ self openSocket.
		attempts := 0.
		self readMessages ]
			on: Error
			do: [ :e | self log: 'Connection error: ' , e messageText asString ].
		self closeSocket.
		running ifTrue: [
			onStatus value: #disconnected.
			(Delay forMilliseconds: self reconnectDelay) wait.
			attempts := attempts + 1 ] ]

]

{ #category : 'protocol' }
PCBConnection >> send: aDictionary [
	| current |
	self isConnected ifFalse: [ ^ false ].
	current := player.
	mutex critical: [ current sendMessage: aDictionary ].
	^ current isConnected

]

{ #category : 'connection open/close' }
PCBConnection >> start [
	running ifTrue: [ ^ self ].
	running := true.
	readProcess := [ self runLoop ]
		forkAt: Processor userBackgroundPriority
		named: 'PlanetC player ' , name , ': read'.
	heartbeatProcess := [ self heartbeatLoop ]
		forkAt: Processor userBackgroundPriority
		named: 'PlanetC player ' , name , ': heartbeat'

]

{ #category : 'connection open/close' }
PCBConnection >> stop [
	running := false.
	self closeSocket.
	{ readProcess. heartbeatProcess } do: [ :each |
		each ~~ Processor activeProcess ifTrue: [ each terminate ] ]

]

{ #category : 'accessing' }
PCBConnection >> token: aString [
	token := aString

]

{ #category : 'accessing' }
PCBConnection >> url [
	^ url

]

{ #category : 'accessing' }
PCBConnection >> url: aString [
	url := aString

]

{ #category : 'accessing' }
PCBConnection >> whenMessageDo: aBlock [
	onMessage := aBlock

]

{ #category : 'accessing' }
PCBConnection >> whenStatusChangedDo: aBlock [
	onStatus := aBlock

]
