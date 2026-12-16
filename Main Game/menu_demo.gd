extends Node2D

@export var peashooter_scene: PackedScene
@export var cabbage_scene: PackedScene
@export var walnut_scene: PackedScene
@export var zombie_scene: PackedScene
@export var cone_scene: PackedScene
@export var bucket_scene: PackedScene

const LOOP_LENGTH := 30.0   
const SPAWN_X := 1350.0    
const ZOMBIE_SPEED := 45.0 

@onready var lawn: Lawn = $Lawn

var stage: Node2D
var _time := 0.0
var _next_event := 0
var _events: Array = []

func _ready() -> void:
	_events = [
		[2.0, 1, zombie_scene],
		[4.0, 3, zombie_scene],
		[6.5, 2, cone_scene],
		[9.0, 0, zombie_scene],
		[11.0, 4, bucket_scene],
		[13.0, 1, cone_scene],
		[15.0, 3, zombie_scene],
		[17.0, 2, zombie_scene],
	]
	_start_loop()

func _start_loop() -> void:
	if stage:
		stage.queue_free()
	stage = Node2D.new()
	add_child(stage)   
	_time = 0.0
	_next_event = 0
	_place_plants()

const MAX_COLUMN := 5 

func _place_plants() -> void:
	var layout := [
		[peashooter_scene, 0],
		[cabbage_scene, 1],
		[peashooter_scene, 2],
		[peashooter_scene, 3],
		[cabbage_scene, 4],
		[walnut_scene, 1],
		[walnut_scene, 3],
		[walnut_scene, 4],
	]
	
	var used := {} 
	for entry in layout:
		if entry[0] == null:
			continue
		var row: int = entry[1]
		var cell := Vector2i(randi_range(0, MAX_COLUMN), row)
		
		var tries := 0
		while used.has(cell) and tries < 20:
			cell.x = randi_range(0, MAX_COLUMN)
			tries += 1
		if used.has(cell):
			continue
		
		used[cell] = true
		_plant(entry[0], cell)

func _plant(scene: PackedScene, cell: Vector2i) -> void:
	var plant := scene.instantiate()
	stage.add_child(plant)
	plant.global_position = lawn.grid_to_world(cell)
	if plant.has_method("setup"):
		plant.setup(cell, lawn)

func _spawn_zombie(scene: PackedScene, row: int) -> void:
	var zombie := scene.instantiate()
	
	zombie.move_speed = ZOMBIE_SPEED
	zombie.max_health = 100.0 * zombie.health_multiplier  
	stage.add_child(zombie)
	zombie.global_position = Vector2(SPAWN_X, lawn.grid_to_world(Vector2i(0, row)).y)

func _process(delta: float) -> void:
	_time += delta
	while _next_event < _events.size() and _time >= _events[_next_event][0]:
		var event: Array = _events[_next_event]
		_spawn_zombie(event[2], event[1])
		_next_event += 1
	if _time >= LOOP_LENGTH:
		_start_loop()
