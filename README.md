# PlanetC

This is the `dev` branch of Planet C, for **Cormas dev** and the generic Cormas game server. For Cormas master, use the release tag `2026-12-04` (see the `main` branch).

## Install

1. In a new Pharo 13 image, load Cormas and the game server:

```smalltalk
Metacello new
	baseline: 'Cormas';
	repository: 'github://cormas/cormas:8c2602780b232cea1f761953b538d03be991c2fc';
	load.
Metacello new
	baseline: 'CormasGameServer';
	repository: 'github://cormas/cormas-game-server:dev';
	onConflict: [ :e | e useIncoming ];
	onUpgrade: [ :e | e useIncoming ];
	load.
```

2. Clone Planet C into the `Models` folder of your Cormas workspace:


```bash
cd ~/Cormas/Models
git clone -b dev https://github.com/sou-design/PlanetC.git
```