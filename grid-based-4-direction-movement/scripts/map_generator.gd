extends Node2D

@export var wall_prefab: PackedScene
var tile_size := 64
var map_layout := [
	"##################",
	"#...#####.....####",
	"#...#.#.#####..###",
	"#.#...#...#.....##",
	"###.#.#.#.#.#....#",
	"#...#...#...#....#",
	"#...#......##....#",
	"#.#.#.#..#....#..#",
	"#.#...#.....#....#",
	"##################",
]


func _ready() -> void:
	generate_map()

func generate_map() -> void:
	for y in range(map_layout.size()):
		var row = map_layout[y]
		for x in range(row.length()):
			var symbol = row[x]
			var tile = null
			
			match symbol:
				"#":
					tile = wall_prefab.instantiate()
				".":
					continue
					
			add_child(tile)
			tile.global_position = Vector2(x * tile_size, y * tile_size)
