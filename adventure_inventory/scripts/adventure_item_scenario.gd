class_name AdventureItemScenario
extends Area2D

@export var required_item: AdventureItemData
@export_range(1, 999) var required_quantity := 1
@export var scenario_name := "Scenario"
@export var waiting_text := "Needs item"
@export var success_text := "Item used"
@export var missing_text := "Missing item"
@export var completed_text := "Completed"
@export var consume_on_success := true

@onready var label: Label = get_node_or_null("Label")

var is_completed := false


func _ready() -> void:
	add_to_group("interactable")
	_refresh_label(waiting_text)


func get_interaction_label() -> String:
	if is_completed:
		return completed_text

	if required_item == null:
		return scenario_name

	return "%s: use %s" % [scenario_name, required_item.get_label()]


func interact(actor: Node) -> bool:
	if is_completed:
		_refresh_label(completed_text)
		print("%s is already completed." % scenario_name)
		return true

	if required_item == null:
		push_warning("%s has no required item assigned." % name)
		return false

	var inventory := _find_inventory(actor)

	if inventory == null:
		push_warning("%s cannot use %s because no AdventureInventory was found." % [_get_actor_label(actor), required_item.get_label()])
		return false

	if not inventory.has_item(required_item, required_quantity):
		_refresh_label(missing_text)
		print("%s needs %s x%d." % [scenario_name, required_item.get_label(), required_quantity])
		return false

	if consume_on_success and not inventory.remove_item(required_item, required_quantity):
		return false

	is_completed = true
	_refresh_label(success_text)
	print("%s completed with %s x%d." % [scenario_name, required_item.get_label(), required_quantity])
	return true


func _refresh_label(next_text: String) -> void:
	if label == null:
		return

	label.text = next_text


func _find_inventory(actor: Node) -> AdventureInventory:
	if actor == null:
		return null

	if actor is AdventureInventory:
		return actor

	for child in actor.get_children():
		if child is AdventureInventory:
			return child

	return null


func _get_actor_label(actor: Node) -> String:
	if actor == null:
		return "Unknown actor"

	return actor.name
