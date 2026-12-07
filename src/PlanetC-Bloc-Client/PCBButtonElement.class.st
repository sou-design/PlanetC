Class {
	#name : 'PCBButtonElement',
	#superclass : 'BlElement',
	#instVars : [
		'action',
		'labelElement',
		'label'
	],
	#category : 'PlanetC-Bloc-Client',
	#package : 'PlanetC-Bloc-Client'
}

{ #category : 'as yet unclassified' }
PCBButtonElement class >> label: aString action: aBlock [
	^ self new label: aString; action: aBlock; yourself

]

{ #category : 'accessing' }
PCBButtonElement >> action: aBlock [
	action := aBlock

]

{ #category : 'accessing' }
PCBButtonElement >> click [
	action value

]

{ #category : 'initialization' }
PCBButtonElement >> initialize [
	super initialize.
	action := [ ].
	labelElement := BlTextElement new.
	labelElement preventMouseEvents.
	self
		layout: BlLinearLayout horizontal;
		padding: (BlInsets top: 9 left: 16 bottom: 9 right: 16);
		geometry: (BlRoundedRectangleGeometry cornerRadius: 7);
		background: (Color fromHexString: '2F6B4F');
		constraintsDo: [ :c | c horizontal fitContent. c vertical fitContent ].
	self addChild: labelElement.
	self addEventHandlerOn: BlPrimaryClickEvent do: [ :anEvent |
		anEvent consumed: true.
		self click ].
		self addEventHandlerOn: BlMouseEnterEvent do: [ :anEvent |
		self transformDo: [ :t | t scaleBy: 1.08 ] ].
	self addEventHandlerOn: BlMouseLeaveEvent do: [ :anEvent |
		self transformDo: [ :t | t scaleBy: 1 ] ]

]

{ #category : 'accessing' }
PCBButtonElement >> label [
	^ label

]

{ #category : 'accessing' }
PCBButtonElement >> label: aString [
	labelElement text: (aString asRopedText
		fontSize: 14;
		bold;
		foreground: Color white;
		yourself).
		label := aString.

]
