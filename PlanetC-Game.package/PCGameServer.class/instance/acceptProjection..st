projection
acceptProjection: aClient
	(self isProjection: aClient) ifFalse: [ ^ self ].
	aClient sendMessage: (Dictionary new
		at: 'type' put: 'gmAccepted';
		at: 'addresses' put: self localNetworkAddresses;
		at: 'port' put: self portNumber;
		yourself)