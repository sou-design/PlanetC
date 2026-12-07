Class {
	#name : 'PCBTableElement',
	#superclass : 'BlElement',
	#instVars : [
		'columnCount',
		'columnWidth'
	],
	#category : 'PlanetC-Bloc-Client',
	#package : 'PlanetC-Bloc-Client'
}

{ #category : 'instance creation' }
PCBTableElement class >> headers: anArray [
	^ self new
		headers: anArray;
		yourself

]

{ #category : 'building' }
PCBTableElement >> addCell: anObject kind: aKind highlighted: aBoolean [
	| rope cell |
	rope := (anObject isString
		ifTrue: [ anObject ]
		ifFalse: [ anObject printString ]) asRopedText.
	aKind = #header ifTrue: [ rope fontSize: 13; bold; foreground: Color gray ].
	aKind = #family ifTrue: [ rope fontSize: 16; bold ].
	aKind = #member ifTrue: [ rope fontSize: 14 ].
	cell := BlTextElement new
		text: rope;
		padding: (BlInsets top: 6 left: 12 bottom: 6 right: 12);
		constraintsDo: [ :c | c horizontal exact: columnWidth ];
		yourself.
	aBoolean ifTrue: [ cell background: ((Color fromHexString: '2A78D6') alpha: 0.15) ].
	self addChild: cell

]

{ #category : 'building' }
PCBTableElement >> addFamilyRow: anArray [
	^ self addFamilyRow: anArray highlighted: false

]

{ #category : 'building' }
PCBTableElement >> addFamilyRow: anArray highlighted: aBoolean [
	self addLine.
	self addRow: anArray kind: #family highlighted: aBoolean

]

{ #category : 'building' }
PCBTableElement >> addLine [
	columnCount timesRepeat: [
		self addChild: (BlElement new
			background: (Color fromHexString: 'D8D0BF');
			margin: (BlInsets top: 4 bottom: 4);
			constraintsDo: [ :c |
				c horizontal exact: columnWidth.
				c vertical exact: 1 ];
			yourself) ]

]

{ #category : 'building' }
PCBTableElement >> addMemberRow: anArray [
	self addRow: anArray kind: #member highlighted: false

]

{ #category : 'building' }
PCBTableElement >> addRow: anArray kind: aKind highlighted: aBoolean [
	1 to: columnCount do: [ :i |
		self
			addCell: (anArray at: i ifAbsent: [ '' ])
			kind: aKind
			highlighted: aBoolean ]

]

{ #category : 'accessing' }
PCBTableElement >> columnCount [
	^ columnCount

]

{ #category : 'accessing' }
PCBTableElement >> columnWidth: aNumber [
	columnWidth := aNumber

]

{ #category : 'building' }
PCBTableElement >> headers: anArray [
	columnCount := anArray size max: 1.
	self layout: (BlGridLayout horizontal columnCount: columnCount; yourself).
	anArray do: [ :each | self addCell: each kind: #header highlighted: false ]

]

{ #category : 'initialization' }
PCBTableElement >> initialize [
	super initialize.
	columnCount := 1.
	columnWidth := 110.
	self
		background: Color transparent;
		border: (BlBorder paint: (Color fromHexString: 'D8D0BF') width: 1);
		geometry: (BlRoundedRectangleGeometry cornerRadius: 8);
		padding: (BlInsets all: 8);
		margin: (BlInsets top: 8 bottom: 8);
		constraintsDo: [ :c |
			c horizontal fitContent.
			c vertical fitContent ]

]
