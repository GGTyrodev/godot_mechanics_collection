# Adventure Inventory Plan

This project builds the inventory system that sits after the world item pickup mechanic.

The goal is to make inventory behavior work first with simple Godot UI, then apply final UI assets later when the right free pack is found.

## 1. Inventory Data Model

Replace the temporary array-style inventory with a slot-based inventory.

Each inventory has:

- a fixed number of slots
- empty slots
- item stacks
- signals when inventory changes

Each slot should hold:

```text
item_data
quantity
```

This gives predictable UI rendering and supports stacking.

## 2. Inventory Slot Logic

Create a slot class or resource that can answer:

- is this slot empty?
- can this item stack here?
- how much quantity can be added?
- should this slot be cleared?

This should keep stack math out of the UI.

## 3. Add And Stack Items

Pickup should add items through inventory rules:

1. Try to fill existing matching stacks.
2. Put remaining quantity into empty slots.
3. Reject the pickup if there is no space.
4. Only remove the world item if the inventory accepted it.

`ItemData.max_stack` should control stack size.

## 4. Plain Inventory UI

Build a placeholder UI before final art.

Suggested structure:

```text
InventoryPanel
- GridContainer
  - InventorySlotView
  - InventorySlotView
  - InventorySlotView
```

Each slot view should show:

- item icon
- quantity
- empty state
- hover/selected state

The first UI can be plain controls and simple colors.

## 5. UI Data Binding

Inventory should emit signals:

```gdscript
signal changed
signal slot_changed(index: int)
```

The UI listens to inventory changes and refreshes the slot views.

## 6. Open And Close Inventory

Add an input action:

```text
toggle_inventory
```

Possible keys:

- `Tab`
- `I`

First version:

```text
Press key -> inventory panel toggles visible/hidden
```

Decide later whether opening inventory pauses player movement.

## 7. Slot Selection

Once the grid renders correctly, add selection.

Selecting a slot can show:

- item name
- description
- quantity
- possible actions

Start with inspect-only behavior.

## 8. Use Inventory Items On World Scenarios

Add scenario areas to the world that require a specific inventory item.

Suggested structure:

```text
AdventureInventoryWorld
- Scenarios
  - TapeScenario
  - BulbScenario
  - LighterScenario
```

Each scenario is an `Area2D` interactable and exports:

```gdscript
required_item: AdventureItemData
required_quantity: int
success_text: String
missing_text: String
consume_on_success: bool
```

Flow:

1. Player picks up items from the world.
2. Player walks to a scenario area.
3. Player presses the interact action.
4. Scenario checks the player's `AdventureInventory`.
5. If the required item exists, it removes the quantity and marks itself completed.
6. If the item is missing, it stays incomplete and prints/shows the missing state.

Inventory needs item-level removal, not only slot-index removal:

```gdscript
get_item_count(item_data)
has_item(item_data, quantity)
remove_item(item_data, quantity)
```

First milestone:

```text
Pick up Tape x5
Interact with TapeScenario
Tape decreases to x4
TapeScenario becomes completed
Interact again
Tape stays x4
```

Repeat the same test for bulb and lighter.

## 9. Drop Item

Dropping reconnects inventory to the world item mechanic.

Flow:

1. Select item in inventory.
2. Choose drop.
3. Remove one item or one stack from inventory.
4. Spawn a `WorldItem` near the player.
5. Assign the same `ItemData`.

## 10. Use Item From Inventory UI

After world scenario usage works, add direct item use from the inventory UI.

Possible first pass:

- consumable item prints a debug message
- item quantity decreases
- empty slot clears

Do not overbuild item effects until the inventory UI is stable.

## 11. Final UI Assets

When a suitable free asset pack is found, skin the existing UI.

Assets should map to:

- inventory panel background
- slot frame
- hover frame
- selected frame
- item icons
- optional category tabs

The art should replace styling, not change the inventory logic.

## Recommended Build Order

1. Slot-based inventory data.
2. Add and stack logic.
3. Plain inventory grid UI.
4. Pickup updates visible inventory.
5. Toggle inventory open and closed.
6. Slot selection and item details.
7. Use inventory items on world scenarios.
8. Drop item back into world.
9. Basic direct-use item behavior.
10. Apply final UI assets.

## Current Design Principle

Build the system with plain UI first.

The inventory should work before it looks final.
