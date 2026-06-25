class_name AdventureInventorySlot
extends Resource

@export var item_data: AdventureItemData
@export_range(0, 999) var quantity := 0


func is_empty() -> bool:
	return item_data == null or quantity <= 0


func clear() -> void:
	item_data = null
	quantity = 0


func can_stack_item(next_item_data: AdventureItemData) -> bool:
	if next_item_data == null:
		return false

	if is_empty():
		return true

	return item_data == next_item_data and quantity < item_data.max_stack


func available_space_for(next_item_data: AdventureItemData) -> int:
	if next_item_data == null:
		return 0

	if is_empty():
		return next_item_data.max_stack

	if item_data != next_item_data:
		return 0

	return maxi(item_data.max_stack - quantity, 0)


func add_item(next_item_data: AdventureItemData, amount: int) -> int:
	if amount <= 0 or not can_stack_item(next_item_data):
		return amount

	if is_empty():
		item_data = next_item_data

	var added_amount := mini(amount, available_space_for(next_item_data))
	quantity += added_amount
	return amount - added_amount


func remove_quantity(amount: int) -> int:
	if amount <= 0 or is_empty():
		return 0

	var removed_amount := mini(amount, quantity)
	quantity -= removed_amount

	if quantity <= 0:
		clear()

	return removed_amount
