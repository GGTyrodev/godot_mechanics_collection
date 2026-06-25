class_name SimpleInventory
extends Node

signal item_added(item_data: ItemData, quantity: int)

var items: Array[ItemData] = []


func add_item(item_data: ItemData, quantity := 1) -> bool:
	if item_data == null:
		push_warning("Tried to add an empty item to inventory.")
		return false

	if quantity <= 0:
		push_warning("Tried to add an item with a non-positive quantity.")
		return false

	for index in quantity:
		items.append(item_data)

	item_added.emit(item_data, quantity)
	print("Picked up %s x%d" % [item_data.get_label(), quantity])
	return true


func has_item_id(item_id: String) -> bool:
	for item_data in items:
		if item_data != null and item_data.item_id == item_id:
			return true

	return false


func get_item_count(item_id: String) -> int:
	var count := 0

	for item_data in items:
		if item_data != null and item_data.item_id == item_id:
			count += 1

	return count
