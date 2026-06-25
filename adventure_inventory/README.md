# Adventure Inventory

This project step focuses on inventory UI and interactions involving items contained in the player's inventory.

It builds on the previous world item pickup mechanic, but keeps local copies of the required scripts and scenes so this folder remains a self-contained evolution step.

## Focus

- Slot-based inventory data.
- Stacking item quantities.
- Inventory grid UI.
- Hover details for item name, description, and quantity.
- Picking up world items into the inventory.
- Using inventory items on world scenario areas.

## Main Scene

Run:

```text
adventure_inventory/scene/AdventureInventoryWorld.tscn
```

The scene contains:

```text
AdventureInventoryWorld
- playable_character
  - AdventureInventory
  - PlayerInteraction
- AdventureWorldItem instances
- Scenarios
  - TapeScenario
  - BulbScenario
  - LighterScenario
- CanvasLayer
  - InventoryPanel
```

## Interaction Loop

1. Move the player with the movement keys.
2. Walk to a world item.
3. Press the interact action.
4. The item is added to `AdventureInventory`.
5. The inventory panel updates.
6. Walk to a matching scenario area.
7. Press the interact action again.
8. The scenario consumes the required item from the inventory and marks itself completed.

## Inventory Rules

`AdventureInventory` is the source of truth.

It owns:

- slot count
- item stacks
- item add logic
- item removal logic
- change signals for the UI

The UI only displays inventory data. World items and scenario areas interact with the inventory through methods such as:

```gdscript
add_item(item_data, quantity)
has_item(item_data, quantity)
remove_item(item_data, quantity)
```

## Scenario Rules

`AdventureItemScenario` is an interactable `Area2D`.

Each scenario requires:

```text
required_item
required_quantity
```

If the player has the item, the scenario consumes it and completes. If not, it stays incomplete.

Completed scenarios do not consume items again.

## Current Test Items

The integrated scene currently uses:

- Tape
- Bulb
- Lighter

Two tape pickups exist so stacking can be checked before using tape on a scenario.
