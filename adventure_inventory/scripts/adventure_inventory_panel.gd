class_name AdventureInventoryPanel
extends Control

signal slot_selected(slot_index: int, slot: AdventureInventorySlot)
signal slot_hovered(slot_index: int, slot: AdventureInventorySlot)

@export var inventory_path: NodePath
@export var grid_path: NodePath = NodePath("GridContainer")
@export var details_panel_path: NodePath = NodePath("DetailsPanel")
@export var slot_view_scene: PackedScene
@export var show_details_on_hover := true
@export var clear_details_when_hover_ends := false

@onready var grid: Control = get_node_or_null(grid_path)
@onready var details_panel: AdventureInventoryDetailsPanel = get_node_or_null(details_panel_path)

var inventory: AdventureInventory
var hovered_slot_index := -1
var selected_slot_index := -1


func _ready() -> void:
	inventory = get_node_or_null(inventory_path)

	if inventory != null:
		inventory.changed.connect(refresh)
		inventory.slot_changed.connect(_refresh_slot)

	if details_panel != null:
		details_panel.clear_slot()

	refresh()


func refresh() -> void:
	if inventory == null or grid == null:
		return

	_ensure_slot_views()

	for index in inventory.slots.size():
		_refresh_slot(index)


func _ensure_slot_views() -> void:
	if slot_view_scene == null:
		return

	while grid.get_child_count() > inventory.slots.size():
		var extra_slot_view := grid.get_child(grid.get_child_count() - 1)
		grid.remove_child(extra_slot_view)
		extra_slot_view.queue_free()

	while grid.get_child_count() < inventory.slots.size():
		var slot_view := slot_view_scene.instantiate()
		grid.add_child(slot_view)

		if slot_view is AdventureInventorySlotView:
			slot_view.selected.connect(_on_slot_view_selected)
			slot_view.hovered.connect(_on_slot_view_hovered)
			slot_view.hover_ended.connect(_on_slot_view_hover_ended)


func _refresh_slot(slot_index: int) -> void:
	if inventory == null or grid == null:
		return

	if slot_index < 0 or slot_index >= grid.get_child_count():
		return

	var child := grid.get_child(slot_index)

	if child is AdventureInventorySlotView:
		child.set_slot(inventory.get_slot(slot_index), slot_index)


func _on_slot_view_selected(slot_index: int) -> void:
	if inventory == null:
		return

	var slot := inventory.get_slot(slot_index)
	selected_slot_index = slot_index

	if details_panel != null:
		details_panel.show_slot(slot)

	slot_selected.emit(slot_index, slot)


func _on_slot_view_hovered(slot_index: int) -> void:
	if inventory == null:
		return

	if hovered_slot_index == slot_index:
		return

	var slot := inventory.get_slot(slot_index)
	hovered_slot_index = slot_index

	if show_details_on_hover and details_panel != null:
		_show_details_or_selected(slot)

	slot_hovered.emit(slot_index, slot)


func _on_slot_view_hover_ended(slot_index: int) -> void:
	if hovered_slot_index != slot_index:
		return

	call_deferred("_clear_hover_if_still_exited", slot_index)


func _clear_hover_if_still_exited(slot_index: int) -> void:
	if hovered_slot_index != slot_index:
		return

	hovered_slot_index = -1

	if not clear_details_when_hover_ends or details_panel == null:
		return

	_show_selected_details()


func _show_details_or_selected(slot: AdventureInventorySlot) -> void:
	if details_panel == null:
		return

	if slot != null and not slot.is_empty():
		details_panel.show_slot(slot)
		return

	_show_selected_details()


func _show_selected_details() -> void:
	if details_panel == null:
		return

	var selected_slot := inventory.get_slot(selected_slot_index)

	if selected_slot != null and not selected_slot.is_empty():
		details_panel.show_slot(selected_slot)
		return

	details_panel.clear_slot()
