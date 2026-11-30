# untitled-roguelike

## A multi-week project for [#terra](terra.hackclub.com)
## Made by myself and [2shine](https://github.com/2shineman)

##
A 2d game made in godot, for Linux and Windows. 

### Features :
```Bn = Added by bananya; 2s = added by 2shine```
```Most assets made by 2shine, a few sprites by me```
* A basic state machine movement system with acceleration and a dash ```Bn```
* A basic enemy template with pathfinding, and attacking ```Bn```
* A stat and leveling system (latter not fully utilized yet) ```Bn```
* A **working** dungeon layout generator ```2s, the size of scripts he made for this scare me ngl```
* A minimap and rooms which close off when entered ```2s```
* Stamina (something something rollslop) ```Bn```
* Items and inventory, that can theoretically be used by almost anything (for now just the player) ```Bn```
* A (quite fugly looking 😭) inventory display ```Bn```
* Combat (heavy attacks are broken right now, however under the hood, works quite differently from the previous weeks) ```Bn```
* An option to switch between the test room and the dungeon (Options/ Spawn in dungeon) ```Bn```
* Buffs and status effects (Currently the only one in use is a tier 3 heal which gets applied when loading the level) ```Bn```
* A dialogue system and a basic npc ```2s```

```Week 6 is...a bit better than week 5, most of my hours came from me fighting the animation tree (with probably enough commits and screenshots to not get my hours deflated again :( ), but hey, comabat looks and feels nicer!```

### Controls:
* W/A/S/D for movement
* Shift to dash
* Left click to attack
* Tab to toggle inventory
* Left click to select item in inventory
* Q to use item / hold weapon from inventory
* ESC to pause/unpause
* M to toggle fullscreen minimap (if loaded in dungeon)
* F to interact with dialogue-having objects (yet again, in the dungeon. Also only works if you are facing them (you can see what direction you are facing in on the minimap) )
  
#### To use your weapon: Open the inventory, select it with left click, take it from the inventory with Q, left click to attack

### Debug controls:
* 1: Add 10 hp
* 2: Remove 10 hp
* 3: Toggle fps counter

### How to install:

For Windows and linux, download the version for your system from the releases page, extract and run the provided executable. For MacOS specific instructions, please refer to [this link](https://docs.godotengine.org/en/latest/tutorials/export/running_on_macos.html#app-is-signed-including-ad-hoc-signatures-but-not-notarized)



### Screenshots:


<img width="1848" height="1043" alt="Screenshot from 2026-11-30 17-59-58" src="https://github.com/user-attachments/assets/88e447fd-9610-4387-a5dc-1888b3f82a3e" />
<img width="1857" height="1046" alt="Screenshot from 2026-11-30 18-01-05" src="https://github.com/user-attachments/assets/c167db5e-ec2c-40d9-9df7-72c334a06c46" />
<img width="1857" height="1046" alt="Screenshot from 2026-11-30 18-00-53" src="https://github.com/user-attachments/assets/42a1f4ae-c8a1-4561-abe9-b6855aa8e472" />


#### Plugins used:
[@icons](https://store.godotengine.org/asset/voxy/at-icons/)
[Godot Super Wakatime](https://store.godotengine.org/asset/bartoszb/godot-super-wakatime/)

