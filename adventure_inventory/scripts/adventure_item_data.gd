class_name AdventureItemData
extends Resource

@export var item_id := ""
@export var display_name := ""
@export_multiline var description := ""
@export var icon: Texture2D
@export var world_texture: Texture2D
@export_range(1, 999) var max_stack := 1


func get_label() -> String:
	if display_name.is_empty():
		return item_id

	return display_name
