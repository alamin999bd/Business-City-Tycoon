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
- [x] Expanded business catalogue: shop, cafe, office, restaurant, hotel, factory, mall, bank, school, hospital, cinema, logistics hub, supermarket, pharmacy, gas station, car dealership, stadium, amusement park, power plant, farm, university, tech campus, apartment complex and airport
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
- [x] Employee career progression: Worker → Senior Worker → Supervisor → Manager
- [x] Supervisor and Manager roles add management bonuses to assigned business income
- [x] Selected employee status displays role, level and skill
- [x] Procedural city trees and emissive street lights
- [x] GitHub Actions Godot import/headless-run validation workflow

## Validation
- [x] Initial project import and headless run passed (workflow run 4)
- [x] Expanded economy script validation (workflow run 6)
- [x] Full current scene import and headless run (workflow run 7)
- [ ] Gameplay logic tests and bug fixes
- [ ] Validate employee role progression and management income bonuses (latest commit pending CI)
- [x] Godot import and brief headless run passed after 3D building and camera changes (workflow run 21)
- [x] Add modular 3D buildings with windows, roofs and upgrade-level roof detail
- [x] Add isometric camera pan, zoom and mobile pinch-zoom handling
- [x] Add build-plot validation: map bounds, central road clearance and building spacing
- [x] Employee roster popup showing role, level, skill, salary and business assignment; selecting an employee updates staff controls
- [ ] Role reassignment and dedicated manager assignment controls
- [x] Add bilingual city overview popup with locked/unlocked states and direct switching
- [x] Farm → Factory → Supermarket supply-chain income bonus (8% per complete set, capped at 40%) with HUD indicator
- [ ] Traffic and advanced city ambience
- [x] Godot import and brief headless run passed after expanded business catalogue, city overview and supply-chain economy (workflow run 49512541323)
- [x] Android arm64 export preset and automated debug APK workflow with signature verification
- [x] Fixed invalid YAML quoting that caused Android workflow runs to fail before creating any jobs
- [ ] First Android debug APK export and artifact verification (YAML syntax blocker fixed; latest Android workflow run 49514212473 is currently executing; SDK setup is in progress)
- [ ] Dedicated private release keystore and signed Release APK
- [ ] Device testing on Samsung Galaxy M12 / Android 13
- [ ] Source ZIP and final release package

## Current status
This is an early prototype, not a complete game. The camera/building/plot changes passed Godot import and brief headless-run validation (workflow run 21). City trees and street lights passed Godot import and brief headless-run validation (workflow run 49512109390). Employee career-role and management-bonus changes are committed; Godot import and brief run steps completed successfully, final job completion was still pending at last check. The expanded 24-type business catalogue, bilingual city overview popup, and farm/factory/supermarket supply-chain bonus with HUD indicator passed Godot import and brief headless-run validation (workflow run 49512541323). Employee roster popup and Bengali/English employee-role labels are committed; validation is pending. An Android arm64 export preset and CI debug-APK workflow are configured. The initial Godot setup action stalled during template installation, so it was replaced with direct official Godot 4.3 binary and export-template downloads. Subsequent runs failed before creating jobs because two shell commands were incorrectly quoted as YAML scalars; these were corrected in commit 590d1f77d579c2ade0b15673de57d1bf67e0e2d0. The Android workflow run 49514212473 completed SDK setup, Godot template installation, signing-key generation, and project import successfully, but APK export failed because Min SDK and Target SDK were overridden while Gradle export was disabled. This was corrected by enabling `gradle_build/use_gradle_build=true` in export_presets.cfg (commit 25131e373eacfb27b35e8aeb3ea203a958cb9369). The next Android build run must confirm the Gradle export path; no APK has yet been exported, signature-verified, or tested on a phone. The current workflow validates project import and a short headless run; it does not yet perform full interactive gameplay tests or Android export. Do not mark a test complete until its result is verified.
