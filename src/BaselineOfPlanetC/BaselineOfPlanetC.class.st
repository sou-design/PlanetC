Class {
	#name : 'BaselineOfPlanetC',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfPlanetC',
	#package : 'BaselineOfPlanetC'
}

{ #category : 'as yet unclassified' }
BaselineOfPlanetC >> baseline: spec [
	<baseline>
	spec for: #common do: [
		spec
			baseline: 'Cormas'
			with: [ spec repository: 'github://cormas/cormas:8c2602780b232cea1f761953b538d03be991c2fc' ];
			baseline: 'CormasGameServer'
			with: [ spec repository: 'github://cormas/cormas-game-server:dev' ].

		spec
			package: 'PlanetC-Model'
			with: [ spec requires: #('Cormas') ];

			package: 'PlanetC-Model-Tests'
			with: [ spec requires: #('PlanetC-Model') ];

			package: 'PlanetC-Game'
			with: [ spec requires: #('PlanetC-Model' 'CormasGameServer') ] ]
]
