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
- [x] Enabled Gradle export in Android preset to support Min SDK and Target SDK settings
- [x] Godot import and brief headless run passed on latest validation workflow run 49514485520
- [ ] First Android debug APK export and artifact verification (latest failure: Godot's headless `--install-android-build-template` step timed out after 8 minutes; workflow changed to use the standard Android export template and skip the hanging custom Gradle-template install)
- [ ] Dedicated private release keystore and signed Release APK
- [ ] Device testing on Android 13 phone
- [ ] Source ZIP and final release package

## Current status
This remains an early prototype, not a complete game. Godot import and a brief headless run passed in workflow run 49514485520. The Android build pipeline now successfully completes SDK setup, downloads Godot 4.3 and matching export templates, creates a temporary debug key, and imports the project. The first Gradle-based APK export then failed because the per-project Android build template was not installed. This was diagnosed from the export log and corrected in commit 18cbc241373e4ec91c1dd41cef2b66236c557769 by invoking Godot's documented `--install-android-build-template` option alongside the Android export command. The new Android workflow run must still confirm template installation, APK export, signature verification and artifact upload. No APK has yet been verified or tested on a phone. The current validation workflow checks project import and a short headless run; it does not perform full interactive gameplay testing.


## Android build recovery update — 2026-12-15
- Latest failed Android run: 49536749445.
- Exact failure from job log: the "Install Godot Android build template" step timed out after 8 minutes; Android SDK setup, Godot/template downloads, debug-key creation and project import all succeeded.
- Fix committed in 73283f82c8e9442451b69c5be58e8468dc29952d: remove the hanging template-install command, switch the CI export to Godot's standard Android template by setting `gradle_build/use_gradle_build=false` for the CI export, and bound APK export to 30 minutes.
- New Android run 49541164511 was confirmed in progress; at the last check it was setting up Android SDK. APK export, signature verification and artifact upload remain unverified.
- The repository's normal export preset is unchanged; the CI job applies the standard-template setting only in its runner workspace.


## Complete Android build failure audit — 2026-12-15
The Android Actions history was reviewed, including earlier failed attempts. These failures were caused by successive CI workflow/configuration issues rather than a confirmed game-script failure:

- Runs 49512855550, 49512954603 and 49513004251: early Android workflow setup attempts failed before a usable APK export; run/job records were checked.
- Run 49513096363: Android export rejected the Min SDK and Target SDK overrides because Gradle export was disabled.
- Runs 49514212473 and 49514465753: same Gradle-only SDK override incompatibility / missing Android Gradle build template was encountered during the early export setup.
- Run 49515263773: export reported that the Android build template was not installed.
- Runs 49536721993 and 49536749445: the explicit Android build-template installation command timed out after 8 minutes.
- Run 49541164511: after switching away from the hanging template installer, export still rejected Min/Target SDK overrides with Gradle export disabled.
- Run 49541466015: multi-line keytool command passed literal backslash characters to keytool ("Illegal option").
- Run 49542408649: sed expression used to rewrite export_presets.cfg was malformed.
- Run 49542824011: the Python replacement wrote literal backslash-n text instead of actual line breaks, corrupting the temporary preset so Godot could not find preset.0/platform or the Android preset.

Consolidated correction:
- Keep the repository's real export_presets.cfg unchanged.
- In the CI runner copy only, set gradle_build/use_gradle_build=false and remove the Gradle-only min_sdk and target_sdk options.
- Use a one-line keytool invocation.
- Use Python to rewrite the temporary preset with actual newline characters (path.write_text("\\n".join(updated) + "\\n")).
- The hanging Android template installer is removed; the current export uses Godot's downloaded standard Android export template.

Latest correction commit: e05cfd401979a11fa959c70a4e1564189f0440ef.
New Android workflow run: 49544250288 (queued at last check). Godot project check: 49544250269 (in progress at last check).
No APK has been verified yet. Continue from the latest run and inspect export, signature verification and artifact upload before declaring the Android build successful.


## Android export follow-up — 2026-12-15
Run 49544659271 failed at Export Android debug APK after SDK setup, Godot/template download, debug key creation and project import succeeded. Godot emitted only the generic Android preset configuration error in the captured CLI log; no specific validation reason was emitted.

The CI export strategy has now been changed to use Godot Gradle export with the explicit android_source.zip from the downloaded matching Godot 4.3 export-template package. The workflow checks for android_debug.apk, android_release.apk, android_source.zip and version.txt before exporting. It enables Gradle export in the temporary CI preset and points gradle_build/android_source_template to the downloaded source ZIP. The repository's main export_presets.cfg remains unchanged by this temporary rewrite.

Correction commit: de44fbe92be42bc0696348dd4af9bc0132dabd7e.
New Android run: 49545107117 (queued at last check).
Godot project check: 49545107118 (queued at last check).
No APK has been verified yet. Inspect Gradle export, signature verification and artifact upload before declaring success.


## Android build-template failure correction — 2026-12-15
Screenshot from run 49545491899 showed the explicit error: 'Android build template not installed in the project.' The previous CI workflow incorrectly enabled Gradle export, which requires a project-local Android Gradle build template under android/build. The CI had downloaded the global export templates but had not installed the project-local Gradle template. Rather than repeat the previously hanging template-install command, CI now uses Godot's standard prebuilt Android APK template path: Gradle export is disabled in the temporary CI copy of export_presets.cfg, Gradle-only min_sdk/target_sdk and android_source_template overrides are removed, and the generated debug keystore path/alias/password are written into the temporary preset. The repo's committed export_presets.cfg is not modified. The workflow asserts the Android preset exists and that standard APK export is selected before exporting.
Correction commit: 7ca443df75dde8e28b9903e5523f1629e0210021.
Await the new Android run, then inspect export, APK signature verification and artifact upload. No APK has yet been confirmed.


## Android export root-cause fix — 2026-12-15
Investigated the repeated blank Android preset configuration error using the Godot 4.3 export behavior and upstream issue reports. The likely root cause was confirmed: ETC2/ASTC texture import was not enabled in project.godot. Godot 4.3 Android export requires ETC2/ASTC texture compression; on headless Linux the engine can emit a blank 'configuration errors' message when this setting is false/missing. Enabled `textures/vram_compression/import_etc2_astc=true` under [rendering] in project.godot. This is a project setting change, not another keystore/template workaround. The current CI workflow still uses standard prebuilt Android APK templates with Gradle disabled in its temporary preset.
Fix commit: ed86ca33808a9ad920ad5e333d08e2d2d4db8e4c.
The push should trigger both Godot project validation and Android debug APK build. Verify their outcomes; do not claim an APK exists until export, apksigner verification and artifact upload all succeed.


## Verified Android debug build and release packaging — 2026-12-15
- Android debug workflow run 49546491792 completed successfully.
- All 11 substantive steps succeeded, including Godot import, Android debug APK export, APK signature verification and artifact upload.
- Artifact: Business-City-Tycoon-Android-Debug-APK (artifact ID 16881508662; 23,924,478 bytes; expires 2026-12-29).
- Godot project validation run 49546509438 completed successfully.
- This is a CI-generated debug-signed APK, not the final private-key-signed Release APK, and it has not been tested on a physical Android device.
- Added .github/workflows/android-release.yml to package a clean source ZIP and export a signed Release APK.
- Release workflow expects four private repository secrets: BCT_RELEASE_KEYSTORE_BASE64, BCT_RELEASE_KEYSTORE_PASSWORD, BCT_RELEASE_KEY_ALIAS and BCT_RELEASE_KEY_PASSWORD. These are not assumed to exist; the release job checks for them and fails with an explicit missing-secret message if they have not been configured.
- Source ZIP packaging is independent of release signing and uploads as a separate artifact.
- Release workflow commits: 2000abb31ba4cd2854b46836e4d581bbef815a9c and 20a4004c0527679b6539b743b9ed87019f1c8ba5.
- Remaining: configure the private signing-key secrets, run/verify signed Release APK, download and verify Source ZIP, perform on-device gameplay testing, and continue incomplete gameplay systems (role reassignment/dedicated manager assignment and traffic/advanced ambience).

## Visual and mobile UI overhaul — 2026-12-15
- Reviewed both user-provided gameplay videos. The current prototype is visibly far below the colorful, detailed isometric office/city-management reference.
- Commit d55b3eac47edc715a194a3e9faae297f105dcc25 replaces the fixed desktop-style HUD with a responsive anchored mobile HUD, a compact 4-column action dock, a collapsible business catalogue, and clearer cash/income/level/city indicators.
- Godot import and brief headless project run passed for the UI commit (workflow run 49553556044). This validates project loading only, not touch layout or gameplay on a phone.
- Commit f258d8ab00a04903b384dda4c8deeb18c0e28cc3 adds wider paved avenues, sidewalks, lane markings, crosswalks, pocket parks and more distinct storefront details/signage for different business categories.
- Godot validation run 49553720057 is in progress; Android debug build run 49553720334 is queued. Do not treat either as passed until their final results are checked.
- This is an incremental visual improvement, not yet equivalent to the reference game. Still needed: more detailed unique building models/interiors, animated citizens and vehicles, richer city activity, polished onboarding/tutorial, complete employee/manager controls, and actual device gameplay testing.

## City ambience validation — 2026-12-15
- Commit 0c741368fe27f9df25cf341b0dd0dc3182ef5f4a adds 10 low-poly animated pedestrians and 4 moving cars to the central avenues. This is simple looping ambient movement, not full pedestrian/vehicle pathfinding.
- Godot validation run 49554480584 passed: project import and brief headless run succeeded.
- Android debug build run 49554480894 passed: Android export, APK signature verification and artifact upload all succeeded.
- Debug APK artifact ID: 16886020970 (23,932,759 bytes; expires 2026-12-29). It is debug-signed and has not been tested on a physical phone.
- Release workflow run 49554476692 failed before creating any jobs (jobs endpoint returned total_count=0). The workflow YAML is present on main; investigate the GitHub Actions workflow configuration/validation separately. Do not treat the signed Release APK or source ZIP as available yet.
- Remaining gameplay work includes direct employee role/manager assignment controls, deeper gameplay testing, visual polish and Android device testing.

## Employee role reassignment — 2026-12-15
- Added a role-change action to the staff action dock. The selected employee can cycle through roles they qualify for: Worker, Senior Worker (level 2+), Supervisor (level 3+) and Manager (level 5+).
- Role changes have an in-game cost, update salary-independent management bonuses, recalculate business income and save locally.
- Commits: ed66cb511ad58b745f716989d1bfea5df8dc1589 (GameState role-change logic), ce70ebf57ceda296f745409d886a14a4b429d50a (UI control).
- This change is pending Godot validation and Android debug APK build; do not treat it as tested until CI finishes.

## Employee dismissal and release packaging — 2026-12-15
- Added a Dismiss action to the mobile action dock. Dismissing an employee updates assigned business staff counts and recalculates income; selected employee index is kept valid after removal.
- Added a separate streamlined workflow at `.github/workflows/release.yml` for a clean Source ZIP and signed Android Release APK. It now triggers on every push to main and supports manual dispatch.
- Updated README.md to distinguish implemented prototype features from unfinished systems and to state that physical Android gameplay QA is still pending.
- Commits: a642c9cbb71452855f27f01927ce607631202079 (safe employee selection after dismissal), e965a46e935a9b97db77255e16b14accd99e94b8 (dismissal UI), 94abe04f907bdbb740e5de9565e7f8c93634ab22 (README status), f9f968f87b1f39c471aeafd6106b15dd1490dd6b and 0d41feb1e3da52d16ec022ed5d780c4cb347ea60 (release packaging workflow).
- Recent employee role UI commit ce70ebf57ceda296f745409d886a14a4b429d50a passed Godot project validation and Android Debug APK build (run 49555096100 and run 49555096109). The APK was signed and uploaded by the workflow.
- Release APK still depends on four repository Actions secrets: BCT_RELEASE_KEYSTORE_BASE64, BCT_RELEASE_KEYSTORE_PASSWORD, BCT_RELEASE_KEY_ALIAS, BCT_RELEASE_KEY_PASSWORD. The workflow must be allowed to run and source artifact verified before calling release packaging complete.

## Save-data integrity and current validation — 2026-12-15
- Added load-time normalization for saved business/employee records: invalid business types and malformed entries are discarded, invalid employee assignments are reset, levels/skills/salaries are bounded, role names are validated, and per-business staff counts are rebuilt from employee assignments. Commit 915258b7405adbf87305886f9553a08c93a00cda.
- Added a Source ZIP packaging job to the established Android build workflow. Source archive job on run 49556479242 is currently running; earlier source packaging job on run 49556089292 succeeded and uploaded artifact 16886997208, but that archive predates the latest save-data normalization commit.
- Restored the previously validated Android debug workflow after an attempted Release-job insertion produced a zero-job workflow failure. The standalone release workflows currently fail before creating jobs; signed Release APK is not yet available.
- Latest project validation and Android Debug APK build for the current commit 9ff502f99c1911dd8f8ec9ac83655e32150494e0 are still running. Verify their final results before marking this commit validated.
- Physical Android gameplay/touch testing remains outstanding. No Release APK should be described as complete until signing secrets are configured and the signed artifact is verified.


## Staff capacity and dedicated manager controls — 2026-12-15
- Added per-business employee capacity: base capacity is 3 staff at level 1, increases with each business level, and is capped at 12.
- A business can have only one assigned Manager. The same employee cannot be assigned twice to the same business.
- Assignment now checks capacity before moving an employee, preserving the old assignment when the target business is full.
- Mobile UI feedback now reports current staff/capacity and explains full-capacity or existing-manager cases.
- Commits: 5b584fba346a68d3cf6183bd249c5b458cfe4f87 (GameState rules), e645869b34ccdbed16d83b7133cd2d547f3a5c51 (UI feedback).
- Validation for these latest commits is pending; trigger and inspect Godot import plus Android Debug APK build before marking them passed.


## Employee performance system — 2026-12-15
- New hires receive a baseline performance rating of 50%.
- Training increases employee performance by 5 points (capped at 100) in addition to the existing skill increase.
- Promotion increases performance by 3 points (capped at 100).
- Employee performance contributes to the employee skill bonus used in business income calculations.
- Employee roster now displays performance percentage.
- Automated baseline-performance assertion added to the employee rules test.
- Commits: d59bd7a932dfd88196a43cd3613d289eb4ae90f9 (performance model), 7320d4233021dd6249074ad04c880750016256fc (roster display), fa1cf0a503d764c6a03f4bca58fea6451fb4a0a0 (test assertion).
- Godot and Android validation for the newest commits is running; results must be checked before marking passed.


## Release workflow repair — 2026-12-15 (latest)
- The old standalone release workflows were being recognized by GitHub but created zero jobs. A minimal diagnostic workflow was added temporarily and passed, proving that GitHub Actions itself can parse and execute a workflow in this repository.
- Replaced `.github/workflows/release.yml` with a single-job signed Release pipeline. The new run 49560354592 created a real job, successfully packaged and uploaded the Source ZIP, then stopped at the explicit signing-secret check.
- Source artifact from run 49560354592: `Business-City-Tycoon-Source`, artifact ID 16889481781, 32,709 bytes. It contains the source at commit f164e91e5e840f99138a80c4e6be4644fbff6e65; it is not the latest commit after the small signing-alias hardening change.
- The remaining Release blocker is now confirmed: the four private repository Actions secrets are not configured or are empty. Required names: `BCT_RELEASE_KEYSTORE_BASE64`, `BCT_RELEASE_KEYSTORE_PASSWORD`, `BCT_RELEASE_KEY_ALIAS`, and `BCT_RELEASE_KEY_PASSWORD`. The workflow intentionally does not expose or print their values.
- Hardened the signing step to pass the key alias through an environment variable rather than interpolating it directly into a shell command. Commit: 12959de546ecd150ac09c858f80691e65fdaf374.
- Removed the superseded broken `.github/workflows/android-release.yml` and the temporary diagnostic workflow after confirming the diagnostic passed. The maintained release pipeline is now `.github/workflows/release.yml`.
- Godot project validation passed on commit f164e91e5e840f99138a80c4e6be4644fbff6e65 (run 49560354416). Workflow-only cleanup commits have fresh Godot checks running; inspect their final results.
- Latest confirmed Android Debug APK remains from commit 4bfe5814145e1365af8eb05b704d6d305e055716: run 49559038070; Android export and APK signature verification passed. Artifact ID 16888790485. This is a Debug APK, not a signed Release APK, and has not been tested on a physical phone.
- Current blockers before final delivery: configure the four signing secrets privately in GitHub Settings → Secrets and variables → Actions; rerun and verify the signed Release APK; then perform Android device gameplay/touch testing. The game remains an early playable prototype, not yet equivalent to the visual reference.

- Follow-up signed Release workflow run 49560551266 on commit 12959de546ecd150ac09c858f80691e65fdaf374 confirms the repaired workflow parses and creates a job. Source ZIP upload succeeded; artifact ID 16888906817 (30,521 bytes). The job then stopped exactly at the missing/empty signing-secrets check, so no Release APK was produced.
- Latest Godot validation run 49560550823 passed, including project import, brief headless run, and employee assignment/staff-capacity rules tests. The subsequent documentation-only commit has its own validation queued as run 49560600618.
