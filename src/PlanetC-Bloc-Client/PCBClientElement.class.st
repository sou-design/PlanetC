Class {
	#name : 'PCBClientElement',
	#superclass : 'BlElement',
	#instVars : [
		'client',
		'loginBox',
		'nameField',
		'waitingBox',
		'waitingLabel',
		'gameBox',
		'roleLabel',
		'timerLabel',
		'actionButton',
		'statusLabel',
		'instructionsLabel',
		'trayLabel',
		'noticeLabel',
		'bannerLabel',
		'board',
		'cellElements',
		'resultBox',
		'chartBox',
		'openedCharts'
	],
	#category : 'PlanetC-Bloc-Client',
	#package : 'PlanetC-Bloc-Client'
}

{ #category : 'instance creation' }
PCBClientElement class >> open [
	<script>
	^ self openOn: 'ws://localhost:8080/ws'

]

{ #category : 'instance creation' }
PCBClientElement class >> openClient: aClient [
	| element space |
	element := self new
		client: aClient;
		yourself.
	space := BlSpace new.
	space title: 'PlanetC Player'.
	space extent: 1200 @ 820.
	space root addChild: element.
	space addEventHandlerOn: BlSpaceClosedEvent do: [ :anEvent | aClient close ].
	space show.
	^ element

]

{ #category : 'instance creation' }
PCBClientElement class >> openOn: aUrlString [
	^ self openClient: (PCBClient url: aUrlString)

]

{ #category : 'instance creation' }
PCBClientElement class >> openOn: aUrlString name: aName [
	| element |
	element := self openOn: aUrlString.
	element client join: aName.
	^ element

]

{ #category : 'accessing' }
PCBClientElement >> actionButton [
	^ actionButton

]

{ #category : 'results' }
PCBClientElement >> addCharts: aDictionary [
	| rounds families ranger colors |
	rounds := aDictionary at: 'rounds' ifAbsent: [ 0 ].
	rounds = 0 ifTrue: [ ^ self ].
	families := aDictionary at: 'families' ifAbsent: [ #() ].
	ranger := aDictionary at: 'ranger' ifAbsent: [ #() ].
	colors := self familyColors.
	chartBox addChild: (self
		chartTitled: 'Harvest per family per round'
		rounds: rounds
		series: (families withIndexCollect: [ :family :index |
			{ family at: 'name' ifAbsent: [ '' ].
			colors at: index - 1 \\ colors size + 1.
			self values: (family at: 'gains' ifAbsent: [ #() ]) rounds: rounds } ])).
	chartBox addChild: (self
		chartTitled: 'Newborn birds per round'
		rounds: rounds
		series: { { 'Newborn birds'. Color fromHexString: '008300'. self values: (ranger collect: [ :each | each at: 'newborns' ifAbsent: [ 0 ] ]) rounds: rounds } }).
	chartBox addChild: (self
		chartTitled: 'Biomass on the grid'
		rounds: rounds
		series: { { 'Biomass'. Color fromHexString: '4C7A1F'. self values: (ranger collect: [ :each | each at: 'biomass' ifAbsent: [ each at: 'biomassAfterHarvest' ifAbsent: [ 0 ] ] ]) rounds: rounds } })
]

{ #category : 'results' }
PCBClientElement >> addResults: aDictionary title: aString withMembers: aBoolean [
	| rounds families table rangerRounds ranger |
	rounds := aDictionary at: 'rounds' ifAbsent: [ 0 ].
	families := aDictionary at: 'families' ifAbsent: [ #() ].
	resultBox addChild: (BlTextElement new
		text: (self boldText: aString size: 24 color: Color black);
		yourself).
	resultBox addChild: (BlTextElement new
		text: (self boldText: 'Households' size: 16 color: (Color fromHexString: '2F6B4F'));
		yourself).
	table := PCBTableElement headers: { 'FAMILY' } , ((1 to: rounds) collect: [ :i | 'R' , i printString ]) , { 'TOTAL'. 'STOCK' }.
	families do: [ :family |
		table
			addFamilyRow: { family at: 'name' ifAbsent: [ '' ] } , (family at: 'gains' ifAbsent: [ #() ]) asArray , { family at: 'total' ifAbsent: [ 0 ]. family at: 'stock' ifAbsent: [ 0 ] }
			highlighted: (family at: 'name' ifAbsent: [ '' ]) = client name.
		aBoolean ifTrue: [
			(family at: 'harvesters' ifAbsent: [ #() ]) do: [ :harvester |
				table addMemberRow: { '   ' , (harvester at: 'name' ifAbsent: [ '' ]) } , (harvester at: 'gains' ifAbsent: [ #() ]) asArray , { harvester at: 'total' ifAbsent: [ 0 ]. '' } ] ] ].
	resultBox addChild: table.
	rangerRounds := aDictionary at: 'ranger' ifAbsent: [ #() ].
	rangerRounds ifEmpty: [ ^ self ].
	resultBox addChild: (BlTextElement new
		text: (self boldText: 'Ranger' size: 16 color: (Color fromHexString: '2F6B4F'));
		yourself).
	ranger := (PCBTableElement new columnWidth: 150; yourself)
		headers: #( 'ROUND' 'PROTECTED ZONES' 'NEWBORN BIRDS' );
		yourself.
	rangerRounds do: [ :each |
		| zones |
		zones := (each at: 'protected' ifAbsent: [ #() ]) collect: [ :id | PCBClient cellName: id ].
		ranger addMemberRow: {
			each at: 'round' ifAbsent: [ '' ].
			zones isEmpty ifTrue: [ '-' ] ifFalse: [ ', ' join: zones ].
			each at: 'newborns' ifAbsent: [ 0 ] } ].
	resultBox addChild: ranger

]

{ #category : 'results' }
PCBClientElement >> addRoundResult: aDictionary [
	| round members table sum |
	round := aDictionary at: 'round' ifAbsent: [ 0 ].
	resultBox addChild: (BlTextElement new
		text: (self boldText: 'Round ' , round printString , ': your family harvested ' , (aDictionary at: 'gain' ifAbsent: [ 0 ]) printString size: 22 color: Color black);
		yourself).
	resultBox addChild: (BlTextElement new
		text: (self boldText: 'Your stock: ' , (aDictionary at: 'stock' ifAbsent: [ 0 ]) printString size: 18 color: (Color fromHexString: '2F6B4F'));
		yourself).
	members := aDictionary at: 'harvesters' ifAbsent: [ #() ].
	members ifEmpty: [ ^ self ].
	table := PCBTableElement headers: { 'MEMBER'. 'ROUND ' , round printString }.
	sum := 0.
	members do: [ :each |
		| gain |
		gain := each at: 'gain' ifAbsent: [ 0 ].
		sum := sum + gain.
		table addMemberRow: { each at: 'name' ifAbsent: [ '' ]. gain } ].
	table addFamilyRow: { 'Family'. sum }.
	resultBox addChild: table

]

{ #category : 'accessing' }
PCBClientElement >> board [
	^ board

]

{ #category : 'private' }
PCBClientElement >> boldText: aString size: aNumber color: aColor [
	^ (aString asString asRopedText)
		fontSize: aNumber;
		bold;
		foreground: aColor;
		yourself

]

{ #category : 'building' }
PCBClientElement >> buildGameBox [
	| header spacer titles content |
	gameBox := self column.
	titles := BlElement new
		layout: (BlLinearLayout vertical cellSpacing: 0; yourself);
		constraintsDo: [ :c |
			c horizontal fitContent.
			c vertical fitContent ];
		yourself.
	titles addChild: self title.
	roleLabel := BlTextElement new.
	titles addChild: roleLabel.
	spacer := BlElement new
		constraintsDo: [ :c |
			c horizontal matchParent.
			c vertical exact: 1.
			c linear weight: 1 ];
		yourself.
	timerLabel := BlTextElement new.
	timerLabel constraintsDo: [ :c | c linear vertical alignCenter ].
	actionButton := PCBButtonElement label: '' action: [ client sendChoice ].
	actionButton constraintsDo: [ :c | c linear vertical alignCenter ].
	header := BlElement new
		layout: (BlLinearLayout horizontal cellSpacing: 16; yourself);
		constraintsDo: [ :c |
			c horizontal matchParent.
			c vertical fitContent ];
		yourself.
	header addChildren: { titles. spacer. timerLabel. actionButton }.
	gameBox addChild: header.
	statusLabel := BlTextElement new.
	instructionsLabel := BlTextElement new.
	trayLabel := BlTextElement new.
	gameBox addChildren: { statusLabel. instructionsLabel. trayLabel }.
	board := BlElement new
		layout: (BlGridLayout horizontal columnCount: PCBClient columns; cellSpacing: 6; yourself);
		constraintsDo: [ :c |
			c horizontal fitContent.
			c vertical fitContent ];
		yourself.
	cellElements := client cells collect: [ :cell |
		(PCBCellElement on: cell)
			addEventHandler: (PCBCellEventListener game: self);
			yourself ].
	board addChildren: cellElements.
	resultBox := BlElement new
		layout: (BlLinearLayout vertical cellSpacing: 4; yourself);
		padding: (BlInsets all: 10);
		constraintsDo: [ :c |
			c horizontal fitContent.
			c vertical fitContent ];
		yourself.
	content := BlElement new
		layout: (BlLinearLayout horizontal cellSpacing: 24; yourself);
		margin: (BlInsets top: 6);
		constraintsDo: [ :c |
			c horizontal fitContent.
			c vertical fitContent ];
		yourself.
	chartBox := BlElement new
		layout: (BlLinearLayout vertical cellSpacing: 10; yourself);
		constraintsDo: [ :c |
			c horizontal fitContent.
			c vertical fitContent ];
		yourself.
	content addChildren: { board. resultBox. chartBox }.
	gameBox addChild: content.
	^ gameBox

]

{ #category : 'building' }
PCBClientElement >> buildLoginBox [
	| form |
	loginBox := self column.
	loginBox addChild: self title.
	loginBox addChild: (BlTextElement new
		text: (self text: 'Enter your name to join' size: 18);
		yourself).
	nameField := PCBTextFieldElement new
		placeholder: 'e.g. alice';
		whenAcceptedDo: [ :aString | client join: aString ];
		yourself.
	nameField constraintsDo: [ :c | c linear vertical alignCenter ].
	form := self row.
	form addChild: nameField.
	form addChild: ((PCBButtonElement label: 'Join' action: [ client join: nameField text ])
		constraintsDo: [ :c | c linear vertical alignCenter ];
		yourself).
	loginBox addChild: form.
	^ loginBox

]

{ #category : 'building' }
PCBClientElement >> buildWaitingBox [
	waitingBox := self column.
	waitingBox addChild: self title.
	waitingLabel := BlTextElement new.
	waitingBox addChild: waitingLabel.
	waitingBox addChild: ((PCBButtonElement label: 'Not you? Change name' action: [ client leave ])
		background: (Color fromHexString: '8A8A8A');
		yourself).
	^ waitingBox

]

{ #category : 'accessing' }
PCBClientElement >> cellElements [
	^ cellElements

]

{ #category : 'results' }
PCBClientElement >> chartTitled: aString rounds: anInteger series: someSeries [
	| x chart element |
	x := (1 to: anInteger) asArray.
	chart := RSCompositeChart new.
	someSeries do: [ :serie |
		chart add: ((RSLinePlot new x: x y: serie third)
			color: serie second;
			yourself) ].
	chart xlabel: 'Round'.
	chart title: aString.
	chart container: RSCanvas new.
	chart container useBlocHost.
	chart build.
	element := chart container host canvasElement.
	element size: 380 @ 240.
	^ element
]

{ #category : 'event handling' }
PCBClientElement >> clickOnCell: aCell [
	client clickOnCell: aCell

]

{ #category : 'accessing' }
PCBClientElement >> client [
	^ client

]

{ #category : 'accessing' }
PCBClientElement >> client: aClient [
	client := aClient.
	client deferBlock: [ :aBlock | self inUIProcessDo: aBlock ].
	client announcer when: PCBClientChanged send: #onClientChanged: to: self.
	bannerLabel := BlTextElement new.
	self addChild: bannerLabel.
	self addChild: self buildLoginBox.
	self addChild: self buildWaitingBox.
	self addChild: self buildGameBox.
	noticeLabel := BlTextElement new.
	self addChild: noticeLabel.
	self refresh

]

{ #category : 'private' }
PCBClientElement >> column [
	^ BlElement new
		layout: (BlLinearLayout vertical cellSpacing: 10; yourself);
		constraintsDo: [ :c |
			c horizontal matchParent.
			c vertical fitContent ];
		yourself

]

{ #category : 'results' }
PCBClientElement >> familyColors [
	^ #( '2A78D6' 'D6552A' '8A3FFC' 'D12771' '009D9A' 'B28600' '5A6872' 'EE538B' ) collect: [ :hex | Color fromHexString: hex ]

]

{ #category : 'accessing' }
PCBClientElement >> gameBox [
	^ gameBox

]

{ #category : 'private' }
PCBClientElement >> inUIProcessDo: aBlock [
	self isAttachedToSceneGraph
		ifTrue: [ self enqueueTask: (BlTaskAction new action: aBlock; yourself) ]
		ifFalse: [ aBlock value ]

]

{ #category : 'initialization' }
PCBClientElement >> initialize [
	super initialize.
	openedCharts := Dictionary new.
	self
		layout: (BlLinearLayout vertical cellSpacing: 10; yourself);
		background: (Color fromHexString: 'F3EFE6');
		padding: (BlInsets all: 24);
		constraintsDo: [ :c |
			c horizontal matchParent.
			c vertical matchParent ]

]

{ #category : 'accessing' }
PCBClientElement >> loginBox [
	^ loginBox

]

{ #category : 'accessing' }
PCBClientElement >> nameField [
	^ nameField

]

{ #category : 'event handling' }
PCBClientElement >> onClientChanged: anAnnouncement [
	self inUIProcessDo: [ self refresh ]

]

{ #category : 'results' }
PCBClientElement >> openCharts: aDictionary [
	| rounds families ranger colors canvases |
	openedCharts == aDictionary ifTrue: [ ^ self ].
	openedCharts := aDictionary.
	rounds := aDictionary at: 'rounds' ifAbsent: [ 0 ].
	rounds = 0 ifTrue: [ ^ self ].
	families := aDictionary at: 'families' ifAbsent: [ #() ].
	ranger := aDictionary at: 'ranger' ifAbsent: [ #() ].
	colors := self familyColors.
	canvases := {
		self
			chartTitled: 'Harvest per family per round'
			rounds: rounds
			series: (families withIndexCollect: [ :family :index |
				{ family at: 'name' ifAbsent: [ '' ].
				colors at: index - 1 \\ colors size + 1.
				self values: (family at: 'gains' ifAbsent: [ #() ]) rounds: rounds } ]).
		self
			chartTitled: 'Newborn birds per round'
			rounds: rounds
			series: { { 'Newborn birds'. Color fromHexString: '008300'. self values: (ranger collect: [ :each | each at: 'newborns' ifAbsent: [ 0 ] ]) rounds: rounds } }.
		self
			chartTitled: 'Biomass on the grid'
			rounds: rounds
			series: { { 'Biomass'. Color fromHexString: '4C7A1F'. self values: (ranger collect: [ :each | each at: 'biomass' ifAbsent: [ each at: 'biomassAfterHarvest' ifAbsent: [ 0 ] ] ]) rounds: rounds } } }.
	UIManager default defer: [ canvases do: [ :canvas | canvas open ] ]

]

{ #category : 'updating' }
PCBClientElement >> refresh [
	loginBox visibility: (self visibleIf: client isLoggingIn).
	waitingBox visibility: (self visibleIf: client isWaiting).
	gameBox visibility: (self visibleIf: client isPlaying).
	bannerLabel
		text: (self boldText: 'Connection lost. Reconnecting...' size: 16 color: (Color fromHexString: 'B00020'));
		visibility: (self visibleIf: (client isLoggingIn not and: [ client isConnected not ])).
	noticeLabel text: (self
		boldText: client notice
		size: 16
		color: (Color fromHexString: (client noticeIsError ifTrue: [ 'B00020' ] ifFalse: [ '006400' ]))).
	waitingLabel text: (self text: client waitingText size: 18).
	client isPlaying ifTrue: [ self refreshGame ].
	self refreshTitle

]

{ #category : 'updating' }
PCBClientElement >> refreshGame [
	roleLabel text: (self text: client roleText size: 18).
	timerLabel text: (self boldText: client timerText size: 24 color: Color black).
	actionButton
		label: client actionLabel;
		visibility: (self visibleIf: client canSend).
	statusLabel text: (self boldText: client statusText size: 16 color: (Color fromHexString: '555555')).
	instructionsLabel text: (self text: client instructionsText size: 16).
	trayLabel
		text: (self text: client trayText size: 14);
		visibility: (self visibleIf: client canMoveHarvesters).
	board visibility: (self visibleIf: client showsBoard).
	cellElements do: [ :each | each showBirds: client showsBirds ].
	self refreshResults

]

{ #category : 'results' }
PCBClientElement >> refreshResults [
	resultBox removeChildren.
	chartBox removeChildren.
	client hasFinalResults ifTrue: [
		self addResults: client finalResults title: 'Final results' withMembers: true.
		^ self addCharts: client finalResults ].
	client showsRoundResult ifTrue: [ self addRoundResult: client roundResult ].
	client hasCharts ifTrue: [ self addCharts: client charts ]

]

{ #category : 'updating' }
PCBClientElement >> refreshTitle [
	self isAttachedToSceneGraph ifFalse: [ ^ self ].
	self space title: (client isPlaying
		ifTrue: [ 'PlanetC - ' , client roleText ]
		ifFalse: [ 'PlanetC Player' ])

]

{ #category : 'accessing' }
PCBClientElement >> resultBox [
	^ resultBox

]

{ #category : 'private' }
PCBClientElement >> row [
	^ BlElement new
		layout: (BlLinearLayout horizontal cellSpacing: 10; yourself);
		constraintsDo: [ :c |
			c horizontal fitContent.
			c vertical fitContent ];
		yourself

]

{ #category : 'event handling' }
PCBClientElement >> secondaryClickOnCell: aCell [
	client secondaryClickOnCell: aCell

]

{ #category : 'private' }
PCBClientElement >> text: aString size: aNumber [
	^ (aString asString asRopedText)
		fontSize: aNumber;
		yourself

]

{ #category : 'private' }
PCBClientElement >> title [
	^ BlTextElement new
		text: (self boldText: 'PlanetC' size: 28 color: (Color fromHexString: '2F6B4F'));
		yourself

]

{ #category : 'results' }
PCBClientElement >> values: aCollection rounds: anInteger [
	^ (1 to: anInteger) collect: [ :index | aCollection at: index ifAbsent: [ 0 ] ]

]

{ #category : 'private' }
PCBClientElement >> visibleIf: aBoolean [
	^ aBoolean
		ifTrue: [ BlVisibility visible ]
		ifFalse: [ BlVisibility gone ]

]
