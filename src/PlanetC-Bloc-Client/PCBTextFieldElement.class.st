Class {
	#name : 'PCBTextFieldElement',
	#superclass : 'BlElement',
	#instVars : [
		'text',
		'placeholder',
		'textElement',
		'maxSize',
		'acceptAction'
	],
	#category : 'PlanetC-Bloc-Client',
	#package : 'PlanetC-Bloc-Client'
}

{ #category : 'actions' }
PCBTextFieldElement >> accept [
	acceptAction value: text

]

{ #category : 'initialization' }
PCBTextFieldElement >> initialize [
	super initialize.
	text := ''.
	placeholder := ''.
	maxSize := 24.
	acceptAction := [ :aString | ].
	textElement := BlTextElement new.
	textElement preventMouseEvents.
	self
		layout: BlLinearLayout horizontal;
		padding: (BlInsets top: 9 left: 12 bottom: 9 right: 12);
		geometry: (BlRoundedRectangleGeometry cornerRadius: 7);
		background: Color white;
		constraintsDo: [ :c |
			c horizontal exact: 260.
			c vertical fitContent ].
	self addChild: textElement.
	self addEventHandlerOn: BlPrimaryClickEvent do: [ :anEvent |
		anEvent consumed: true.
		self requestFocus ].
	self addEventHandlerOn: BlFocusEvent do: [ :anEvent | self updateText ].
	self addEventHandlerOn: BlBlurEvent do: [ :anEvent | self updateText ].
	self addEventHandlerOn: BlTextInputEvent do: [ :anEvent |
		anEvent consumed: true.
		self insert: anEvent text ].
	self addEventHandlerOn: BlKeyDownEvent do: [ :anEvent | self keyDown: anEvent ].
	self updateText

]

{ #category : 'event handling' }
PCBTextFieldElement >> insert: aString [
	| allowed |
	allowed := aString select: [ :each | each isLetter or: [ each isDigit or: [ ' -_.' includes: each ] ] ].
	allowed ifEmpty: [ ^ self ].
	self text: text , allowed

]

{ #category : 'event handling' }
PCBTextFieldElement >> isEnterKey: aKey [
	^ #( #enter #return #keypadEnter ) anySatisfy: [ :each |
		(KeyboardKey respondsTo: each) and: [ aKey = (KeyboardKey perform: each) ] ]

]

{ #category : 'event handling' }
PCBTextFieldElement >> keyDown: anEvent [
	anEvent key = KeyboardKey backspace ifTrue: [
		anEvent consumed: true.
		^ self text: text allButLast ].
	(self isEnterKey: anEvent key) ifTrue: [
		anEvent consumed: true.
		self accept ]

]

{ #category : 'accessing' }
PCBTextFieldElement >> maxSize: anInteger [
	maxSize := anInteger

]

{ #category : 'accessing' }
PCBTextFieldElement >> placeholder: aString [
	placeholder := aString.
	self updateText

]

{ #category : 'accessing' }
PCBTextFieldElement >> text [
	^ text

]

{ #category : 'accessing' }
PCBTextFieldElement >> text: aString [
	text := aString first: (aString size min: maxSize).
	self updateText

]

{ #category : 'updating' }
PCBTextFieldElement >> updateText [
	| focused rope |
	focused := self isFocused.
	self border: (BlBorder
		paint: (Color fromHexString: (focused ifTrue: [ '2F6B4F' ] ifFalse: [ 'BDB5A3' ]))
		width: (focused ifTrue: [ 2 ] ifFalse: [ 1 ])).
	rope := (text isEmpty and: [ focused not ])
		ifTrue: [ placeholder asRopedText foreground: Color gray; yourself ]
		ifFalse: [ (text , (focused ifTrue: [ '|' ] ifFalse: [ '' ])) asRopedText ].
	textElement text: (rope fontSize: 16; yourself)

]

{ #category : 'accessing' }
PCBTextFieldElement >> whenAcceptedDo: aBlock [
	acceptAction := aBlock

]
