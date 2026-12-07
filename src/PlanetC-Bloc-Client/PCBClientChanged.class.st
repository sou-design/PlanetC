Class {
	#name : 'PCBClientChanged',
	#superclass : 'Announcement',
	#instVars : [
		'client'
	],
	#category : 'PlanetC-Bloc-Client',
	#package : 'PlanetC-Bloc-Client'
}

{ #category : 'accessing' }
PCBClientChanged >> client [
	^ client

]

{ #category : 'accessing' }
PCBClientChanged >> client: aClient [
	client := aClient

]
