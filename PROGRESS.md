# Project Progress

## Confirmed requirements
- Godot 4; Android target; original isometric 3D city tycoon
- Offline-first play, local save and capped offline earnings
- Bengali and English interface
- Fast early progression with rising upgrade costs
- Broad business catalogue and multiple unlockable cities
- Employee hiring, assignment, training and promotion
- No required ads, purchases or online connection

## Implemented in repository
- [x] Public GitHub repository and Godot 4 project foundation
- [x] Main 3D scene with camera, lighting, ground and road grid
- [x] Initial business catalogue: shop, cafe, office, restaurant, hotel, factory, mall, bank, school, hospital, cinema and logistics hub
- [x] Money, income, XP and level progression
- [x] Business construction and upgrade cost scaling
- [x] Employee hiring, assignment, training and promotion logic
- [x] Five staged cities with level and cash unlock requirements
- [x] Bengali/English text switching for core HUD and business menu
- [x] JSON local save, periodic autosave and capped offline earnings
- [x] Tap-to-place buildings with saved grid coordinates
- [x] Select owned businesses for upgrades and staff assignment
- [x] Revisit previously unlocked cities without paying again to unlock already-open cities
- [x] Employee selection and dismissal controls
- [x] Employee skill bonus applied to assigned business income
- [x] GitHub Actions Godot import/headless-run validation workflow

## Validation
- [x] Initial project import and headless run passed (workflow run 4)
- [x] Expanded economy script validation (workflow run 6)
- [x] Full current scene import and headless run (workflow run 7)
- [ ] Gameplay logic tests and bug fixes
- [ ] Improve visuals, camera interaction, placement collision/road rules
- [ ] Full employee management interface, roles and manager system
- [ ] Add city map overview and better city-switching interface
- [ ] More business types, production chains, traffic and city ambience
- [ ] Android export preset, SDK/JDK and signed Release APK
- [ ] Device testing on Samsung Galaxy M12 / Android 13
- [ ] Source ZIP and final release package

## Current status
This is an early prototype, not a complete game. No APK has been built or tested on a phone. The current workflow validates project import and a short headless run; it does not yet perform full interactive gameplay tests or Android export. Do not mark a test complete until its result is verified.
