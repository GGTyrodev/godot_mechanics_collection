class_name AdventurePlayerInteraction
extends Area2D

signal focused_interactable_changed(interactable: Node)
signal interaction_prompt_changed(prompt: String)

@export var interact_action := "execute_action"
@export var actor_path: NodePath = NodePath("..")

var nearby_interactables: Array[Node] = []
var focused_interactable: Node
var actor: Node


func _ready() -> void:
	actor = get_node_or_null(actor_path)

	if actor == null:
		actor = get_parent()

	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(interact_action):
		interact()


func _physics_process(_delta: float) -> void:
	_sync_current_overlaps()
	nearby_interactables = nearby_interactables.filter(_is_valid_interactable)
	_update_focused_interactable()


func interact() -> bool:
	if not _is_valid_interactable(focused_interactable):
		return false

	return focused_interactable.interact(actor)


func get_prompt() -> String:
	if not _is_valid_interactable(focused_interactable):
		return ""

	if focused_interactable.has_method("get_interaction_label"):
		return focused_interactable.get_interaction_label()

	return "Interact"


func _on_area_entered(area: Area2D) -> void:
	_track_interactable(area)


func _on_area_exited(area: Area2D) -> void:
	_untrack_interactable(area)


func _on_body_entered(body: Node2D) -> void:
	_track_interactable(body)


func _on_body_exited(body: Node2D) -> void:
	_untrack_interactable(body)


func _sync_current_overlaps() -> void:
	for area in get_overlapping_areas():
		_track_interactable(area)

	for body in get_overlapping_bodies():
		_track_interactable(body)


func _track_interactable(node: Node) -> void:
	if not _is_valid_interactable(node) or nearby_interactables.has(node):
		return

	nearby_interactables.append(node)
	_update_focused_interactable()


func _untrack_interactable(node: Node) -> void:
	if not nearby_interactables.has(node):
		return

	nearby_interactables.erase(node)
	_update_focused_interactable()


func _update_focused_interactable() -> void:
	var next_interactable := _get_nearest_interactable()

	if next_interactable == focused_interactable:
		return

	focused_interactable = next_interactable
	focused_interactable_changed.emit(focused_interactable)
	interaction_prompt_changed.emit(get_prompt())


func _get_nearest_interactable() -> Node:
	var nearest: Node
	var nearest_distance := INF

	for interactable in nearby_interactables:
		if not _is_valid_interactable(interactable):
			continue

		var distance := global_position.distance_squared_to(interactable.global_position)

		if distance < nearest_distance:
			nearest = interactable
			nearest_distance = distance

	return nearest


func _is_valid_interactable(node: Node) -> bool:
	return (
		is_instance_valid(node)
		and node.is_in_group("interactable")
		and node.has_method("interact")
	)
