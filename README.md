# godot_mechanics_collection

A collection of small Godot mechanics projects. Each folder is meant to capture one focused gameplay step with its own scenes, scripts, and assets, so the progression from basic movement to item interaction and inventory behavior stays easy to inspect.

## Projects

### 8-direction walk

This project demonstrates a top-down `CharacterBody2D` player that can move in eight directions using Godot input actions. It includes idle and directional run animations, speed switching between walking and running, and direction tracking so the character keeps a consistent facing state when movement stops. This is the base movement layer used by later mechanics in the collection.

Main scene:

```text
8-direction walk/scenes/8dw_world.tscn
```

### topdown_world_item_action

This project adds world item interaction on top of the movement foundation. It introduces reusable item data, world pickup items, a player interaction `Area2D` that follows the player's facing direction, and a simple inventory node that receives picked-up items. The goal of this step is to prove the loop of placing an item in the world, detecting it as an interactable, pressing the interact action, adding it to inventory data, and removing the world item.

Main scene:

```text
topdown_world_item_action/scenes/GameWorld.tscn
```

### adventure_inventory

This project evolves the pickup mechanic into a more complete inventory experience. It includes slot-based inventory storage, stacking rules, item resources, a skinned inventory grid, hover details, inventory toggling, world pickups that add items to the bag, and scenario areas that consume required inventory items. This folder focuses mainly on inventory UI and interactions involving items already contained in the player's inventory.

Main scene:

```text
adventure_inventory/scene/AdventureInventoryWorld.tscn
```
### basic_platforming

This project demonstrate a simple platforming movement inspired by classic retro video game "Megaman"

Main scene:

```text
basic_platforming/scenes/level.tscn
```

### grid-based 4-direction movement

This project demonstrate a 4-directional movement based on grid. It includes classic 4-directional movement that checks up the next tile if it is walkable or not. So, collision is done by comparing coordinates for each tiles and get the properties of is_walkable. The tiles is generated with a script that instantiate wall tile prefab to a layout that already predefined in the script.

Main scene:

```text
grid-based-4-direction-movement/scenes/main.tscn
```
