accessing
players
	^ self clients reject: [ :c | c role = PCGameMasterRole or: [ self isProjection: c ] ]