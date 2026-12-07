Class {
	#name : 'PCBHousehold',
	#superclass : 'Object',
	#instVars : [
		'color',
		'index'
	],
	#category : 'PlanetC-Bloc-Client',
	#package : 'PlanetC-Bloc-Client'
}

{ #category : 'accessing' }
PCBHousehold >> color [
	^ color

]

{ #category : 'accessing' }
PCBHousehold >> color: aColor [
	color := aColor

]

{ #category : 'accessing' }
PCBHousehold >> index [
	^ index

]

{ #category : 'accessing' }
PCBHousehold >> index: anInteger [
	index := anInteger

]

{ #category : 'initialization' }
PCBHousehold >> initialize [
	super initialize.
	color := Color black.
	index := 0

]
