Class {
	#name : 'PCBird',
	#superclass : 'CMAgent',
	#instVars : [
		'state'
	],
	#category : 'PlanetC-Model',
	#package : 'PlanetC-Model'
}

{ #category : 'aspects' }
PCBird >> aspectDefault: look [
	<aspect>
	state = #adult
		ifTrue: [ look image: 'bird'; size: 0.4 ]
		ifFalse: [ look image: 'poussin'; size: 0.2 ]
]

{ #category : 'initialization' }
PCBird >> initialize [ 
	super initialize.
	state := #adult
]

{ #category : 'accessing' }
PCBird >> state [

	^ state
]

{ #category : 'accessing' }
PCBird >> state: anObject [

	state := anObject
]
