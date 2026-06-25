# Topdown World Item Action

This mechanic lets a top-down player detect an item in the world, interact with it, add it to a simple inventory, and remove the item from the map.

## Main Scenes

- `scenes/GameWorld.tscn`
  - Test world for the mechanic.
  - Instances the playable character.
  - Adds `SimpleInventory` and `PlayerInteraction` to the player instance.
  - Instances `WorldItem.tscn` for a pickup item.

- `scenes/WorldItem.tscn`
  - Reusable pickup scene.
  - Root node is an `Area2D`.
  - Has a `Sprite2D` for rendering the item.
  - Must have a `CollisionShape2D`; this is mandatory for detection.

## Scripts

- `scripts/item_data.gd`
  - Resource data for an item.
  - Holds `item_id`, `display_name`, `description`, `icon`, `world_texture`, and `max_stack`.

- `scripts/world_item.gd`
  - Attached to `WorldItem.tscn`.
  - Adds the item to the `interactable` group.
  - Renders the item using `item_data.world_texture`.
  - Falls back to `item_data.icon` when `world_texture` is empty.
  - On interaction, adds the item to the actor inventory and removes itself.

- `scripts/simple_inventory.gd`
  - Minimal inventory node.
  - Stores picked-up `ItemData` resources in an array.
  - Emits `item_added` when an item is added.

- `scripts/player_interaction.gd`
  - Attached to the player's `PlayerInteraction` `Area2D`.
  - Tracks nearby interactables.
  - Chooses the nearest valid interactable.
  - Calls `interact(actor)` when the interact action is pressed.
  - Uses `actor_path`, defaulting to the parent node, so the actor is the player instead of the scene owner.

- `scripts/playable_character.gd`
  - Base movement script for this mechanic.
  - Tracks the player's last non-zero movement direction.
  - Moves `PlayerInteraction` in front of the player.
  - Can rotate the interaction area for rectangle-shaped directional detection.

## Node Setup

The player should have this structure:

```text
playable_character
- AnimatedSprite2D
- CollisionShape2D
- SimpleInventory
- PlayerInteraction
  - CollisionShape2D
```

The world item should have this structure:

```text
WorldItem
- Sprite2D
- CollisionShape2D
```

Keep both `Sprite2D` and `CollisionShape2D` centered at the `WorldItem` origin by default. Place the item by moving the `WorldItem` root node, not by offsetting its child sprite or child collision shape.

## Interaction Flow

1. `WorldItem` enters the player's `PlayerInteraction` area.
2. `PlayerInteraction` stores it as a nearby interactable.
3. The player presses `execute_action`.
4. `PlayerInteraction` calls `WorldItem.interact(actor)`.
5. `WorldItem` finds `SimpleInventory` under the actor.
6. The item is added to inventory.
7. The world item frees itself.

## Directional Interaction Area

`playable_character.gd` updates the interaction detector with:

```gdscript
interaction_area.position = interaction_origin + facing_direction * interaction_reach
```

When `rotate_interaction_area` is enabled, it also rotates the detector:

```gdscript
interaction_area.rotation = Vector2.DOWN.angle_to(facing_direction)
```

The interaction area is authored facing down/south. South therefore uses `0` rotation, east/west/north rotate relative to that default.

For a directional pickup detector, use a `RectangleShape2D`. A circle works better for "anything nearby", while a rectangle works better for "the thing in front of the player".

## Debugging

To see collision shapes while playing:

```text
Debug > Visible Collision Shapes
```

Common issues:

- If the world item does not render, make sure the placed item is an instance of `WorldItem.tscn` or has a `Sprite2D` child.
- If a placed item feels off-center, reset the child `Sprite2D` and `CollisionShape2D` positions to `(0, 0)` and move the `WorldItem` root instead.
- If pickup says no inventory was found, make sure `PlayerInteraction.actor_path` points to the player and the player has a `SimpleInventory` child.
- If interaction feels too short or too far, tune `interaction_origin` and `interaction_reach` on the player.
- If the detector shape looks wrong, check the `CollisionShape2D` under `PlayerInteraction`.
