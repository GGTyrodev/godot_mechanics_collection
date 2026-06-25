extends Node2D

@export var inventory_panel: Control


func _ready() -> void:
	if inventory_panel != null:
		inventory_panel.visible = true


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_inventory") and inventory_panel != null:
		inventory_panel.visible = not inventory_panel.visible
