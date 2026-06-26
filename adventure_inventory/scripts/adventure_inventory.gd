class_name AdventureInventory
extends Node

signal changed
signal slot_changed(index: int)
signal item_rejected(item_data: AdventureItemData, quantity: int)

@export_range(1, 120) var slot_count := 24:
	set(value):
		_slot_count = value
		_resize_slots()
	get:
		return _slot_count

var _slot_count := 24
var slots: Array[AdventureInventorySlot] = []


func _ready() -> void:
	_resize_slots()


func add_item(item_data: AdventureItemData, quantity := 1) -> bool:
	if item_data == null or quantity <= 0:
		return false

	if get_available_space_for(item_data) < quantity:
		item_rejected.emit(item_data, quantity)
		return false

	var remaining_quantity := quantity
	remaining_quantity = _add_to_existing_stacks(item_data, remaining_quantity)
	remaining_quantity = _add_to_empty_slots(item_data, remaining_quantity)

	var did_add_everything := remaining_quantity == 0

	if did_add_everything:
		changed.emit()

	return did_add_everything


func remove_from_slot(slot_index: int, quantity := 1) -> AdventureItemData:
	var slot := get_slot(slot_index)

	if slot == null or slot.is_empty():
		return null

	var removed_item := slot.item_data
	var removed_quantity := slot.remove_quantity(quantity)

	if removed_quantity > 0:
		slot_changed.emit(slot_index)
		changed.emit()

	return removed_item


func get_item_count(item_data: AdventureItemData) -> int:
	if item_data == null:
		return 0

	var total_quantity := 0

	for slot in slots:
		if slot.is_empty() or slot.item_data != item_data:
			continue

		total_quantity += slot.quantity

	return total_quantity


func has_item(item_data: AdventureItemData, quantity := 1) -> bool:
	if item_data == null or quantity <= 0:
		return false

	return get_item_count(item_data) >= quantity


func remove_item(item_data: AdventureItemData, quantity := 1) -> bool:
	if item_data == null or quantity <= 0:
		return false

	if not has_item(item_data, quantity):
		return false

	var remaining_quantity := quantity

	for index in slots.size():
		var slot := slots[index]

		if slot.is_empty() or slot.item_data != item_data:
			continue

		var removed_quantity := slot.remove_quantity(remaining_quantity)

		if removed_quantity > 0:
			remaining_quantity -= removed_quantity
			slot_changed.emit(index)

		if remaining_quantity <= 0:
			changed.emit()
			return true

	return false


func get_slot(slot_index: int) -> AdventureInventorySlot:
	if slot_index < 0 or slot_index >= slots.size():
		return null

	return slots[slot_index]


func get_available_space_for(item_data: AdventureItemData) -> int:
	if item_data == null:
		return 0

	var available_space := 0

	for slot in slots:
		available_space += slot.available_space_for(item_data)

	return available_space


func is_full_for(item_data: AdventureItemData) -> bool:
	return get_available_space_for(item_data) <= 0


func _resize_slots() -> void:
	if slots == null:
		return

	while slots.size() < _slot_count:
		slots.append(AdventureInventorySlot.new())

	while slots.size() > _slot_count:
		slots.pop_back()


func _add_to_existing_stacks(item_data: AdventureItemData, quantity: int) -> int:
	var remaining_quantity := quantity

	for index in slots.size():
		var slot := slots[index]

		if slot.is_empty() or slot.item_data != item_data:
			continue

		var before_quantity := slot.quantity
		remaining_quantity = slot.add_item(item_data, remaining_quantity)

		if slot.quantity != before_quantity:
			slot_changed.emit(index)

		if remaining_quantity <= 0:
			return 0

	return remaining_quantity


func _add_to_empty_slots(item_data: AdventureItemData, quantity: int) -> int:
	var remaining_quantity := quantity

	for index in slots.size():
		var slot := slots[index]

		if not slot.is_empty():
			continue

		remaining_quantity = slot.add_item(item_data, remaining_quantity)
		slot_changed.emit(index)

		if remaining_quantity <= 0:
			return 0

	return remaining_quantity
