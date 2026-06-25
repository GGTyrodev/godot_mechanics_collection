extends Node

@export var potion: AdventureItemData

@onready var inventory: AdventureInventory = $AdventureInventory
@export var inventory_panel: Control

func _ready() -> void:
	if potion == null:
		push_warning("Assign potion.tres to the Potion field before running this test scene.")
		return

	inventory.changed.connect(_on_inventory_changed)
	inventory.item_rejected.connect(_on_item_rejected)

	print("Adding potion x1")
	inventory.add_item(potion, 1)

	print("Adding potion x3")
	inventory.add_item(potion, 3)

	print("Adding potion x10")
	inventory.add_item(potion, 10)
	
	if inventory_panel != null:
		inventory_panel.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_inventory") and inventory_panel != null:
		inventory_panel.visible = not inventory_panel.visible
		
func _on_inventory_changed() -> void:
	print("Inventory changed")

	for index in inventory.slots.size():
		var slot := inventory.slots[index]

		if slot.is_empty():
			continue

		print("Slot %d: %s x%d" % [
			index,
			slot.item_data.get_label(),
			slot.quantity
		])


func _on_item_rejected(item_data: AdventureItemData, quantity: int) -> void:
	print("Rejected %s x%d because the inventory has no room." % [
		item_data.get_label(),
		quantity
	])
