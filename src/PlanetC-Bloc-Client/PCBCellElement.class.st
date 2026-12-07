Class {
	#name : 'PCBCellElement',
	#superclass : 'BlElement',
	#instVars : [
		'cell',
		'cellId',
		'chipsBox',
		'birdsBox',
		'showBirds'
	],
	#category : 'PlanetC-Bloc-Client',
	#package : 'PlanetC-Bloc-Client'
}

{ #category : 'as yet unclassified' }
PCBCellElement class >> birdIconData [
	^ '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'

]

{ #category : 'instance creation' }
PCBCellElement class >> on: aCell [
	^ self new setCell: aCell; yourself

]

{ #category : 'accessing' }
PCBCellElement >> biomassColors [
	^ #( 'EFE9DC' 'C8E6C9' '81C784' '388E3C' ) collect: [ :hex | Color fromHexString: hex ]

]

{ #category : 'as yet unclassified' }
PCBCellElement >> birdImage [
	| form |
	form := (Form fromBinaryStream: self class birdIconData base64Decoded readStream)
		scaledToSize: 24 @ 24.
	^ BlElement new
		extent: 24 @ 24;
		background: form;
		yourself

]

{ #category : 'accessing' }
PCBCellElement >> cell [
	^ cell

]

{ #category : 'as yet unclassified' }
PCBCellElement >> chipFor: aHousehold count: aNumber [
	| chip dot |
	chip := BlElement new
		layout: (BlLinearLayout horizontal cellSpacing: 3; yourself);
		padding: (BlInsets top: 2 left: 5 bottom: 2 right: 6);
		margin: (BlInsets all: 1);
		geometry: (BlRoundedRectangleGeometry cornerRadius: 9);
		background: (Color white alpha: 0.9);
		constraintsDo: [ :c | c horizontal fitContent. c vertical fitContent ];
		yourself.
	dot := BlElement new
		extent: 12 @ 12;
		geometry: BlCircleGeometry new;
		background: aHousehold color;
		yourself.
	chip addChild: dot.
	chip addChild: (BlTextElement new
		text: (aNumber printString asRopedText fontSize: 12; bold; yourself);
		yourself).
	^ chip

]

{ #category : 'as yet unclassified' }
PCBCellElement >> dot: aColor size: aNumber [
	^ BlElement new
		extent: aNumber @ aNumber;
		geometry: BlCircleGeometry new;
		background: aColor;
		yourself

]

{ #category : 'initialization' }
PCBCellElement >> initialize [
	super initialize.
	showBirds := false.
	self
		layout: (BlLinearLayout vertical cellSpacing: 1; yourself);
		extent: 112 @ 112;
		padding: (BlInsets all: 6);
		geometry: (BlRoundedRectangleGeometry cornerRadius: 1).
	cellId := BlTextElement new.
	chipsBox := BlElement new
		layout: (BlLinearLayout horizontal cellSpacing: 4; yourself);
		constraintsDo: [ :c |
			c horizontal fitContent.
			c vertical fitContent ];
		yourself.
	birdsBox := BlElement new
		layout: (BlLinearLayout horizontal cellSpacing: 4; yourself);
		constraintsDo: [ :c |
			c horizontal fitContent.
			c vertical fitContent ];
		yourself.
	cellId preventMeAndChildrenMouseEvents.
	chipsBox preventMeAndChildrenMouseEvents.
	birdsBox preventMeAndChildrenMouseEvents.
	self addChild: cellId.
	self addChild: chipsBox.
	self addChild: birdsBox

]

{ #category : 'accessing' }
PCBCellElement >> onCellChanged: anAnnouncement [
	self update

]

{ #category : 'initialization' }
PCBCellElement >> setCell: aCell [
	cell := aCell.
	cell announcer when: PCBCellChanged send: #onCellChanged: to: self.
	self update

]

{ #category : 'as yet unclassified' }
PCBCellElement >> showBirds: aBoolean [
	showBirds := aBoolean.
	self updateBirds

]

{ #category : 'accessing' }
PCBCellElement >> update [
	self background: (self biomassColors at: cell biomass + 1).
	self border: (cell isProtected
		ifTrue: [ BlBorder paint: (Color fromHexString: 'C0392B') width: 4 ]
		ifFalse: [ BlBorder paint: (Color fromHexString: 'BDB5A3') width: 1 ]).
	cellId text: (cell id printString asRopedText fontSize: 12; yourself).
	chipsBox removeChildren.
	cell householdsHere do: [ :household |
		chipsBox addChild: (self chipFor: household count: (cell countOf: household)) ].
	self updateBirds

]

{ #category : 'as yet unclassified' }
PCBCellElement >> updateBirds [
	birdsBox removeChildren.
	showBirds ifFalse: [ ^ self ].
	cell adultBirds timesRepeat: [
		birdsBox addChild: self birdImage ].
	cell newbornBirds timesRepeat: [
		birdsBox addChild: (self dot: Color yellow size: 10) ]

]
