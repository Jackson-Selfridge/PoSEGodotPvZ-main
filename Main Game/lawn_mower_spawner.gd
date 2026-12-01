extends Node

@export var mower_scene: PackedScene

func _ready()->void:
	var lawn:=get_tree().get_first_node_in_group("lawn") as Lawn

	if lawn ==null:
		push_error("LawnMowerSpawner: no node in group 'lawn'")
		return

	var end_x:=lawn.grid_to_world(Vector2i(lawn.COLS, 0)).x+150.0

	for row in range(lawn.ROWS):
		var mower:LawnMower=mower_scene.instantiate()
		get_parent().add_child.call_deferred(mower)
		mower.global_position = lawn.grid_to_world(Vector2i(-1, row))
		mower.setup(end_x)
