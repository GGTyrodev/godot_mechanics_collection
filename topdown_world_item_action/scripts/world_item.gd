@tool
class_name WorldItem
extends Area2D

signal picked_up(item_data: ItemData, quantity: int, picker: Node)

@export var item_data: ItemData:
	set(value):
		_item_data = value
		_refresh_sprite()
	get:
		return _item_data
@export_range(1, 999) var quantity := 1
@export var action_text := "Pick up"
@export var fallback_to_icon := true

@onready var sprite: Sprite2D = get_node_or_null("Sprite2D")

var _item_data: ItemData
var is_available := true


func _ready() -> void:
	add_to_group("interactable")
	_refresh_sprite()


func _notification(what: int) -> void:
	if what == NOTIFICATION_CHILD_ORDER_CHANGED:
		sprite = get_node_or_null("Sprite2D")
		_refresh_sprite()


func _refresh_sprite() -> void:
	if not is_inside_tree():
		return

	sprite = get_node_or_null("Sprite2D")

	if sprite == null:
		return

	sprite.texture = _get_world_texture()


func _get_world_texture() -> Texture2D:
	if item_data == null:
		return null

	if item_data.world_texture != null:
		return item_data.world_texture

	if fallback_to_icon:
		return item_data.icon

	return null


func get_interaction_label() -> String:
	var item_label := "item"

	if item_data != null:
		item_label = item_data.get_label()

	return "%s %s" % [action_text, item_label]


func interact(actor: Node) -> bool:
	if not is_available:
		return false

	if item_data == null:
		push_warning("%s has no ItemData assigned." % name)
		return false

	var inventory := _find_inventory(actor)

	if inventory == null:
		push_warning("%s cannot pick up %s because no SimpleInventory was found." % [_get_actor_label(actor), item_data.get_label()])
		return false

	if not inventory.add_item(item_data, quantity):
		return false

	is_available = false
	picked_up.emit(item_data, quantity, actor)
	queue_free()
	return true


func _find_inventory(actor: Node) -> SimpleInventory:
	if actor == null:
		return null

	if actor is SimpleInventory:
		return actor

	for child in actor.get_children():
		if child is SimpleInventory:
			return child

	return null


func _get_actor_label(actor: Node) -> String:
	if actor == null:
		return "Unknown actor"

	return actor.name
