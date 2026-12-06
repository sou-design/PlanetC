Class {
	#name : 'BaselineOfPlanetC',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfPlanetC',
	#package : 'BaselineOfPlanetC'
}

{ #category : 'as yet unclassified' }
BaselineOfPlanetC >> baseline: spec
	<baseline>
	spec for: #common do: [
		spec
			package: 'PlanetC-Model';
			package: 'PlanetC-Model-Tests' with: [ spec requires: #('PlanetC-Model') ];
			package: 'PlanetC-Game' with: [ spec requires: #('PlanetC-Model') ] ]
]
