Class {
	#name : 'PCBChartElement',
	#superclass : 'BlElement',
	#category : 'PlanetC-Bloc-Client',
	#package : 'PlanetC-Bloc-Client'
}

{ #category : 'instance creation' }
PCBChartElement class >> title: aString rounds: anInteger series: someSeries [
	^ self new
		title: aString rounds: anInteger series: someSeries;
		yourself

]

{ #category : 'building' }
PCBChartElement >> drawSerie: aSerie on: aPlot rounds: anInteger max: aMax [

	| points |
	points := aSerie third withIndexCollect: [ :value :index |
		          (self xOf: index rounds: anInteger)
		          @ (self yOf: value max: aMax) ].
	points size > 1 ifTrue: [
			aPlot addChild: (BlElement new
					 geometry: (BlPolylineGeometry vertices: points);
					 border: (BlBorder paint: aSerie second width: 2);
					 extent: self plotWidth @ self plotHeight;
					 yourself) ].
	points do: [ :point |
			aPlot addChild: (BlElement new
					 geometry: BlCircleGeometry new;
					 background: aSerie second;
					 extent: 8 @ 8;
					 position: point - (4 @ 4);
					 yourself) ]
]

{ #category : 'initialization' }
PCBChartElement >> initialize [
	super initialize.
	self
		layout: (BlLinearLayout vertical cellSpacing: 6; yourself);
		padding: (BlInsets all: 10);
		background: Color white;
		geometry: (BlRoundedRectangleGeometry cornerRadius: 8);
		border: (BlBorder paint: (Color fromHexString: 'D8D0BF') width: 1);
		constraintsDo: [ :c |
			c horizontal fitContent.
			c vertical fitContent ]

]

{ #category : 'building' }
PCBChartElement >> label: aString size: aNumber color: aColor [
	^ BlTextElement new
		text: (aString asRopedText
			fontSize: aNumber;
			foreground: aColor;
			yourself);
		yourself

]

{ #category : 'building' }
PCBChartElement >> maxOf: someSeries [
	^ someSeries inject: 0 into: [ :max :each |
		each third inject: max into: [ :m :value | m max: value ] ]

]

{ #category : 'accessing' }
PCBChartElement >> plotHeight [
	^ 150

]

{ #category : 'accessing' }
PCBChartElement >> plotWidth [
	^ 340

]

{ #category : 'building' }
PCBChartElement >> title: aString rounds: anInteger series: someSeries [

	| max plot legend |
	max := self maxOf: someSeries.
	self addChild: ((self label: aString size: 15 color: Color black)
			 text: (aString asRopedText
					  fontSize: 15;
					  bold;
					  yourself);
			 yourself).
	plot := BlElement new
		        extent: self plotWidth @ self plotHeight;
		        background: (Color fromHexString: 'FCFCFB');
		        yourself.
	plot addChild: (BlElement new
			 geometry: (BlPolylineGeometry vertices: {
							  (16 @ (self yOf: 0 max: max)).
							  (self plotWidth - 16 @ (self yOf: 0 max: max)) });
			 border: (BlBorder paint: (Color fromHexString: 'D8D0BF') width: 1);
			 extent: self plotWidth @ self plotHeight;
			 yourself).
	someSeries do: [ :serie |
			self
				drawSerie: serie
				on: plot
				rounds: anInteger
				max: max ].
	plot addChild:
		((self label: max printString size: 11 color: Color gray)
			 position: 0 @ 0;
			 yourself).
	self addChild: plot.
	self addChild: (self
			 label:
			 ('   ' join:
				  ((1 to: anInteger) collect: [ :i | 'R' , i printString ]))
			 size: 11
			 color: Color gray).
	legend := BlElement new
		          layout: (BlLinearLayout horizontal
				           cellSpacing: 12;
				           yourself);
		          constraintsDo: [ :c |
				          c horizontal fitContent.
				          c vertical fitContent ];
		          yourself.
	someSeries do: [ :serie |
			legend addChild:
				(self label: serie first size: 12 color: serie second) ].
	self addChild: legend
]

{ #category : 'building' }
PCBChartElement >> xOf: anIndex rounds: anInteger [
	^ (16 + ((anIndex - 1) * (self plotWidth - 32) / ((anInteger - 1) max: 1))) asFloat

]

{ #category : 'building' }
PCBChartElement >> yOf: aNumber max: aMax [
	^ (self plotHeight - 12 - (aNumber * (self plotHeight - 24) / (aMax max: 1))) asFloat

]
