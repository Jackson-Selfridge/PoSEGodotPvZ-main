extends Node

signal wave_started(wave_number: int)
signal wave_completed(wave_number: int)

var zombie_scene = preload("res://zombies/zombie.tscn")

@export var initial_zombies: int = 3
@export var initial_spawn_interval: float = 3.0
@export var initial_zombie_health: float = 100.0
@export var initial_spawn_delay:float=12.0
@export var cone_zombie_scene:PackedScene
@export var bucket_zombie_scene:PackedScene 
@export var newspaper_zombie_scene:PackedScene


var spawn_x: float = 1350.0
var lane_positions = [64.0, 192.0, 320.0, 448.0, 576.0]

var wave_number: int = 0
var zombies_to_spawn: int = 0
var alive_zombies: int = 0
var spawning: bool = false
var game_over: bool = false

@onready var wave_label:Label=get_node("../UI/UIContainer/WaveLabel")
@onready var zombie_label:Label=get_node("../UI/UIContainer/ZombieLabel")

func _ready()->void:
	Music.play_track("game_music")
	wave_started.connect(_on_wave_started)
	$SpawnTimer.wait_time = initial_spawn_interval
	$SpawnTimer.one_shot = false
	update_zombie_label()
	#Wait before spawning the first zombie
	await get_tree().create_timer(initial_spawn_delay).timeout
	$SpawnTimer.start()
	start_next_wave()
	Sfx.play("zombies", 0.1)


func start_next_wave():
	if game_over:
		return
	wave_number += 1
	zombies_to_spawn = initial_zombies + (wave_number - 1) * 2
	spawning = true
	Sfx.play("wave", 0.1)
	print("Starting wave ", wave_number)
	print("Zombies in this wave: ", zombies_to_spawn)

	wave_started.emit(wave_number)
	spawn_zombie()


func _on_spawn_timer_timeout():
	if game_over:
		return
	if spawning and zombies_to_spawn > 0:
		spawn_zombie()

func spawn_zombie():
	if zombies_to_spawn <= 0:
		return

	var zombie
	
	#Decide which type of zombie to spawn:
	var cone_chance=0.10
	var bucket_chance=0.0
	var newspaper_chance=0.0

	if wave_number>= 2:
		cone_chance=0.35
		bucket_chance=0.10
		newspaper_chance=0.15

	if wave_number>=5:
		cone_chance= 0.55
		bucket_chance=0.25
		newspaper_chance=0.35

	if wave_number>=8:
		cone_chance=0.70
		newspaper_chance=0.50
	if wave_number>=10:
		bucket_chance=0.50
		newspaper_chance=0.60
	var random_value=randf()
	if bucket_zombie_scene!=null and random_value<bucket_chance:
		zombie=bucket_zombie_scene.instantiate()
	elif newspaper_zombie_scene!=null and randf()<newspaper_chance:
		zombie=newspaper_zombie_scene.instantiate()
	elif cone_zombie_scene!=null and randf()<cone_chance:
		zombie=cone_zombie_scene.instantiate()
	else:
		zombie= zombie_scene.instantiate()
	#Select a randon lane
	var random_lane= randi_range(0, lane_positions.size() - 1)
	zombie.position =Vector2(spawn_x, lane_positions[random_lane])
	
	#Increase health and speed in each wave
	zombie.max_health = (initial_zombie_health + (wave_number - 1) * 25)*zombie.health_multiplier
	zombie.move_speed=30.0+(wave_number-1)*5.0

	zombie.died.connect(_on_zombie_died)

	get_parent().add_child.call_deferred(zombie)
	
	zombies_to_spawn-=1
	alive_zombies+=1
	update_zombie_label()

	if zombies_to_spawn == 0:
		spawning = false
		$SpawnTimer.stop()


func _on_zombie_died():
	alive_zombies -= 1
	update_zombie_label()

	if alive_zombies <= 0 and zombies_to_spawn == 0:
		complete_wave()


func complete_wave():
	if game_over:
		return
	print("Wave ", wave_number, " completed!")
	wave_completed.emit(wave_number)

	$SpawnTimer.wait_time = max(
		0.5,
		initial_spawn_interval - (wave_number * 0.2)
	)

	$SpawnTimer.start()

	await get_tree().create_timer(3.0).timeout

	start_next_wave()
	
func stop_game():
	if game_over:
		Music.stop_music(2.0)
		return

	game_over = true
	spawning = false
	$SpawnTimer.stop()
	print("Game Over! Zombie spawning stopped.")

func _on_wave_started(new_wave_number:int)->void:
	wave_label.text= "WAVE "+str(new_wave_number)

func update_zombie_label()->void:
	zombie_label.text="ON LAWN: "+str(alive_zombies)+ " | TO SPAWN: "+str(zombies_to_spawn)
