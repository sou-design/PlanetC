Class {
	#name : 'PCBCellChanged',
	#superclass : 'Announcement',
	#instVars : [
		'cell'
	],
	#category : 'PlanetC-Bloc-Client',
	#package : 'PlanetC-Bloc-Client'
}

{ #category : 'accessing' }
PCBCellChanged >> cell [
	^ cell

]

{ #category : 'accessing' }
PCBCellChanged >> cell: aCell [
	cell := aCell

]
