class_name AdventureInventoryDetailsPanel
extends PanelContainer

@export var item_name_label_path: NodePath = NodePath("MarginContainer/VBoxContainer/ItemNameLabel")
@export var item_description_label_path: NodePath = NodePath("MarginContainer/VBoxContainer/ItemDescriptionLabel")
@export var item_quantity_label_path: NodePath = NodePath("MarginContainer/VBoxContainer/ItemQuantityLabel")
@export var hide_when_empty := true

@onready var item_name_label: Label = get_node_or_null(item_name_label_path)
@onready var item_description_label: Label = get_node_or_null(item_description_label_path)
@onready var item_quantity_label: Label = get_node_or_null(item_quantity_label_path)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_set_children_mouse_filter(self, Control.MOUSE_FILTER_IGNORE)
	clear_slot()


func show_slot(slot: AdventureInventorySlot) -> void:
	if slot == null or slot.is_empty():
		clear_slot()
		return

	visible = true

	if item_name_label != null:
		item_name_label.text = slot.item_data.get_label()

	if item_description_label != null:
		item_description_label.text = slot.item_data.description

	if item_quantity_label != null:
		item_quantity_label.text = "Quantity: %d" % slot.quantity


func clear_slot() -> void:
	if item_name_label != null:
		item_name_label.text = ""

	if item_description_label != null:
		item_description_label.text = ""

	if item_quantity_label != null:
		item_quantity_label.text = ""

	visible = not hide_when_empty


func _set_children_mouse_filter(node: Node, next_mouse_filter: MouseFilter) -> void:
	for child in node.get_children():
		if child is Control:
			child.mouse_filter = next_mouse_filter

		_set_children_mouse_filter(child, next_mouse_filter)
