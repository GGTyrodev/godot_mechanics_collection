class_name AdventureInventorySlotView
extends Button

signal selected(slot_index: int)
signal hovered(slot_index: int)
signal hover_ended(slot_index: int)

@export var empty_text := ""
@export var slot_index := -1
@export var icon_path: NodePath = NodePath("Icon")
@export var quantity_label_path: NodePath = NodePath("QuantityLabel")

@onready var icon_rect: TextureRect = get_node_or_null(icon_path)
@onready var quantity_label: Label = get_node_or_null(quantity_label_path)

var slot: AdventureInventorySlot


func _ready() -> void:
	pressed.connect(_on_pressed)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	_render()


func set_slot(next_slot: AdventureInventorySlot, next_slot_index: int) -> void:
	slot = next_slot
	slot_index = next_slot_index
	_render()


func _render() -> void:
	if not is_inside_tree():
		return

	var is_slot_empty := slot == null or slot.is_empty()
	disabled = false

	if is_slot_empty:
		text = empty_text

		if icon_rect != null:
			icon_rect.texture = null

		if quantity_label != null:
			quantity_label.text = ""

		return

	text = ""
	tooltip_text = ""

	if icon_rect != null:
		icon_rect.texture = slot.item_data.icon

	if quantity_label != null:
		quantity_label.text = str(slot.quantity) if slot.quantity > 1 else ""


func _on_pressed() -> void:
	selected.emit(slot_index)


func _on_mouse_entered() -> void:
	hovered.emit(slot_index)


func _on_mouse_exited() -> void:
	hover_ended.emit(slot_index)
