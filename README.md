# untitled-roguelike

## A multi-week project for [#terra](terra.hackclub.com)
## Made by myself and [2shine](https://github.com/2shineman)

A 2d game made in godot, for Linux, Windows and MacOS. 

### Features :
```Bn = Added by bananya; 2s = added by 2shine```
```Most assets made by 2shine, a few sprites by me```
* A basic state machine movement system with acceleration and a dash ```Bn```
* A basic enemy template with pathfinding ```Bn```
* A stat and leveling system (latter not fully utilized yet) ```Bn```
* A **working** dungeon layout generator ```2s, the size of scripts he made for this scare me ngl```
* A minimap and rooms which close off when entered ```2s```
* Stamina (something something rollslop) ```Bn```
* Items and inventory, that can theoretically be used by almost anything (for now just the player) ```Bn```
* A (quite fugly looking 😭) inventory display ```Bn```
* Combat ```Bn```
* An option to switch between the test room and the dungeon (Options/ Spawn in dungeon) ```Bn```
* Buffs and status effects (Currently the only one in use is a tier 3 heal which gets applied when loading the level) ```Bn```
* Dialogue and interactions `2s`
* Multiple attack types `Bn`

```I was really hard stuck this week ngl, spent a lot of time getting the animation tree and state machines to work nicely```

### Controls:
* W/A/S/D for movement
* Shift to dash
* Left click to attack
* Right click to heavy attack. Hold it to charge
* Tab to toggle inventory
* Left click to select item in inventory
* Q to use item / hold weapon from inventory
* ESC to pause/unpause
* M to toggle fullscreen minimap (if loaded in dungeon)
* F to interact with a dialogue having object
#### To use your weapon: Open the inventory, select it with left click, take it from the inventory with Q, left/right click to attack

### Debug controls:
* 1: Add 10 hp
* 2: Remove 10 hp
* 3: Toggle fps counter

### How to install:
For Linux and Windows, download the version for your system from the releases page, extract and run the provided executable. No further setup needed :D

For MacOS, please refer to [this page in the godot docs](https://docs.godotengine.org/en/latest/tutorials/export/running_on_macos.html#app-is-signed-including-ad-hoc-signatures-but-not-notarized)

### Screenshots:
<img width="1840" height="1045" alt="image" src="https://github.com/user-attachments/assets/d57a5a1c-dcd4-4f95-9cc4-b390251c0e12" />
<img width="1840" height="1045" alt="image" src="https://github.com/user-attachments/assets/ce16d288-41fb-4e35-91f9-6bf7d6e63b17" />
<img width="1840" height="1045" alt="image" src="https://github.com/user-attachments/assets/1a0c1d9b-4b34-4ce0-8df3-19a560df452e" />

