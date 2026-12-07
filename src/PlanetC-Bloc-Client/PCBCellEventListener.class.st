Class {
	#name : 'PCBCellEventListener',
	#superclass : 'BlEventListener',
	#instVars : [
		'game'
	],
	#category : 'PlanetC-Bloc-Client',
	#package : 'PlanetC-Bloc-Client'
}

{ #category : 'accessing' }
PCBCellEventListener class >> game: aGame [
	^ self new game: aGame; yourself

]

{ #category : 'accessing' }
PCBCellEventListener >> clickEvent: anEvent [
	| cell |
	cell := anEvent currentTarget cell.
	anEvent consumed: true.
	((anEvent isKindOf: BlSecondaryClickEvent) or: [ anEvent modifiers isShift ])
		ifTrue: [ game secondaryClickOnCell: cell ]
		ifFalse: [ game clickOnCell: cell ]

]

{ #category : 'accessing' }
PCBCellEventListener >> game: aGame [
	game := aGame

]
