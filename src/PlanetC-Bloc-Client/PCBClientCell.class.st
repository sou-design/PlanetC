Class {
	#name : 'PCBClientCell',
	#superclass : 'Object',
	#instVars : [
		'id',
		'row',
		'column',
		'biomass',
		'protected',
		'adultBirds',
		'newbornBirds',
		'counts',
		'announcer'
	],
	#category : 'PlanetC-Bloc-Client',
	#package : 'PlanetC-Bloc-Client'
}

{ #category : 'accessing' }
PCBClientCell >> adultBirds [
	^ adultBirds

]

{ #category : 'updating' }
PCBClientCell >> adultBirds: adults newbornBirds: newborns [
	(adultBirds = adults and: [ newbornBirds = newborns ]) ifTrue: [ ^ self ].
	adultBirds := adults.
	newbornBirds := newborns.
	self notifyChanged

]

{ #category : 'accessing' }
PCBClientCell >> announcer [
	^ announcer

]

{ #category : 'accessing' }
PCBClientCell >> biomass [
	^ biomass

]

{ #category : 'accessing' }
PCBClientCell >> column [
	^ column

]

{ #category : 'accessing' }
PCBClientCell >> column: anInteger [
	column := anInteger

]

{ #category : 'accessing' }
PCBClientCell >> countOf: aHousehold [
	^ counts at: aHousehold ifAbsent: [ 0 ]

]

{ #category : 'updating' }
PCBClientCell >> counts: someAssociations [
	| newCounts |
	newCounts := OrderedDictionary new.
	someAssociations do: [ :each |
		each value > 0 ifTrue: [ newCounts at: each key put: each value ] ].
	newCounts = counts ifTrue: [ ^ self ].
	counts := newCounts.
	self notifyChanged

]

{ #category : 'testing' }
PCBClientCell >> hasHarvesters [
	^ counts anySatisfy: [ :each | each > 0 ]

]

{ #category : 'accessing' }
PCBClientCell >> householdsHere [
	^ (counts keys select: [ :each | (counts at: each) > 0 ]) asArray

]

{ #category : 'accessing' }
PCBClientCell >> id [
	^ id

]

{ #category : 'accessing' }
PCBClientCell >> id: anInteger [
	id := anInteger

]

{ #category : 'initialization' }
PCBClientCell >> initialize [
	super initialize.
	id := 0.
	row := 0.
	column := 0.
	biomass := 0.
	protected := false.
	adultBirds := 0.
	newbornBirds := 0.
	counts := OrderedDictionary new.
	announcer := Announcer new

]

{ #category : 'accessing' }
PCBClientCell >> isProtected [
	^ protected

]

{ #category : 'updating' }
PCBClientCell >> level: aNumber [
	| level |
	level := (aNumber rounded max: 0) min: 3.
	biomass = level ifTrue: [ ^ self ].
	biomass := level.
	self notifyChanged

]

{ #category : 'accessing' }
PCBClientCell >> newbornBirds [
	^ newbornBirds

]

{ #category : 'event firing' }
PCBClientCell >> notifyChanged [
	announcer announce: (PCBCellChanged new cell: self; yourself)

]

{ #category : 'updating' }
PCBClientCell >> protected: aBoolean [
	protected = aBoolean ifTrue: [ ^ self ].
	protected := aBoolean.
	self notifyChanged

]

{ #category : 'accessing' }
PCBClientCell >> row [
	^ row

]

{ #category : 'accessing' }
PCBClientCell >> row: anInteger [
	row := anInteger

]
