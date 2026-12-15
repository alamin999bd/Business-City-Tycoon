# Business City Tycoon

An offline-first isometric 3D business and city-management game for Android, built with Godot 4.3.

## Current project status

This repository contains an evolving playable prototype. It is **not yet a finished, fully QA-tested commercial-quality game**. Godot headless validation and Android Debug APK export have passed for recent commits, but physical-device gameplay testing has not yet been completed.

## Implemented prototype systems

- Isometric 3D city scene with roads, sidewalks, crosswalks, pocket parks, trees and street lights.
- Procedural business buildings with storefront details and upgrade-level visuals.
- Simple animated pedestrians and moving cars on looping city routes.
- 24 business categories, construction placement checks and upgrade progression.
- Cash, income, experience, levels, local JSON saves and capped offline earnings.
- Employee hiring, assignment, training, promotion, role reassignment and dismissal.
- Employee skill and management bonuses, plus a basic farm/factory/supermarket supply-chain bonus.
- Five cities with progressive unlocks and revisiting unlocked cities.
- Bengali and English interface labels.
- Isometric camera controls and responsive mobile HUD.

## Not yet complete / not yet verified

- Full-depth employee scheduling, shift systems, staff needs and advanced manager delegation.
- Richer unique 3D models and animations for all business categories.
- Advanced traffic routing, pedestrian navigation and city simulation.
- Full gameplay QA and touch-layout verification on physical Android devices.
- Signed Release APK and final packaged source deliverables.

## Build and validation

The GitHub Actions workflows under `.github/workflows/` validate the Godot project and export an Android Debug APK. Debug builds are for testing and are not the final signed Release APK.

A signed Release APK requires the repository Actions secrets listed in `PROGRESS.md`. Never publish or paste keystore passwords or private signing material into chat or source control.

## Open in Godot

1. Install Godot 4.3 and the matching export templates.
2. Download/clone this repository.
3. Open the folder containing `project.godot`.
4. Press Play to run the prototype.

See [PROGRESS.md](PROGRESS.md) for verified progress and [docs/GAME_DESIGN.md](docs/GAME_DESIGN.md) for the intended scope.
