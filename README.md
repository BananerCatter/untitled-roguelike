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
* A ranged enemy `Bn`
* A line of sight system `Bn`
* An item preview when hovering in the inventory `Bn`
* Improvements to the key and currency systems `2s`
* Ranged combat `Bn`
* Very cowardly ranged enemies `Bn`
* Weapon enchantments and status applications `Bn`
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
* Hold left click to charge bow
* Release left click to release bow
* 4 to toggle the stat display (off by default)
#### To use your weapon: Open the inventory, select it with left click, take it from the inventory with Q, left/right click to attack

### Debug controls:
* 1: Add 10 hp
* 2: Remove 10 hp
* 3: Toggle fps counter

### How to install:
For Linux and Windows, download the version for your system from the releases page, extract and run the provided executable. No further setup needed :D

For MacOS, please refer to [this page in the godot docs](https://docs.godotengine.org/en/latest/tutorials/export/running_on_macos.html#app-is-signed-including-ad-hoc-signatures-but-not-notarized)
* Also, as advised by a reviewer, I should include that you need to remove the quarantine attribute using xattr and then run codesign (the last step in the Godot tutorial), along with a ready-to-use command.

### Screenshots:
<img width="1842" height="1041" alt="Screenshot from 2026-12-21 03-11-18" src="https://github.com/user-attachments/assets/fea4cd49-56ba-45a3-a0ac-2190d480a508" />
<img width="1842" height="1041" alt="Screenshot from 2026-12-21 03-14-22" src="https://github.com/user-attachments/assets/26d89301-d1a3-43df-83c3-85ed64821ab8" />
<img width="1842" height="1041" alt="Screenshot from 2026-12-21 03-14-27" src="https://github.com/user-attachments/assets/061e89eb-6df5-4de4-99ce-01929127f4a4" />
<img width="1842" height="1041" alt="Screenshot from 2026-12-21 03-14-36" src="https://github.com/user-attachments/assets/ac4a42ff-a091-4b95-9212-4001560ddf7b" />



