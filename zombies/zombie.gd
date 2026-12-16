extends CharacterBody2D

signal died

@export var move_speed: float = 30.0
@export var max_health: float = 100.0
@export var attack_damage:float=25.0
@export var health_multiplier:float=1.0
@export var broken_armor_texture: Texture2D 
@export var dead_zombie_texture: Texture2D
@export var enrages_at_base_health := false   # tick this ONLY on the newspaper zombie scene
@export var rage_speed_multiplier := 2.0
@export var rage_color := Color(1.0, 0.45, 0.45)

var enraged := false
var slow_multiplier := 1.0
var _base_color := Color.WHITE

var armor_broken := false
var dead_zombie := false

var current_health: float
var is_dead: bool = false
var current_target: Node=null
var game_over: bool = false
var original_move_speed:float
var slow_timer:Timer


func _ready():
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	current_health = max_health
	original_move_speed=move_speed
	add_to_group("zombies")
	
	slow_timer=Timer.new()
	slow_timer.one_shot=true
	add_child(slow_timer)
	slow_timer.timeout.connect(_on_slow_timer_timeout)


func _physics_process(_delta):
	if is_dead or game_over:
		velocity = Vector2.ZERO
		return

	# No valid target? Look at everything currently touching the attack area
	if not is_instance_valid(current_target):
		current_target = _find_target()
		if current_target != null and $AttackTimer.is_stopped():
			$AttackTimer.start()

	if is_instance_valid(current_target):
		velocity = Vector2.ZERO
	else:
		velocity = Vector2.LEFT * move_speed

	move_and_slide()
	
func apply_slow(multiplier: float, duration: float) -> void:
	if is_dead:
		return

	slow_multiplier = multiplier
	move_speed = original_move_speed * slow_multiplier
	modulate = Color(0.55, 0.75, 1.0)   # blue while slowed
	slow_timer.start(duration)
	Sfx.play("slow", 0.1)

func _on_slow_timer_timeout() -> void:
	slow_multiplier = 1.0
	move_speed = original_move_speed
	modulate = _base_color    

func _enrage() -> void:
	enraged = true
	original_move_speed *= rage_speed_multiplier
	move_speed = original_move_speed * slow_multiplier   # keeps an active slow applied on top
	_base_color = rage_color
	if slow_timer.is_stopped():
		modulate = _base_color
	Sfx.play("angry", 0.1)
	
func take_damage(amount: float):
	if is_dead:
		return

	current_health -= amount
	print("Zombie health: ", current_health)
	if not armor_broken and broken_armor_texture != null and current_health <= 100:
		_break_armor()
	if enrages_at_base_health and not enraged and current_health <= 100:
		_enrage()

	if current_health <= 0:
		_dead_sprite()
		var fall := create_tween()
		fall.tween_property(self, "rotation_degrees", -90.0, 0.4) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		die()

func _break_armor() -> void:
	armor_broken = true
	$Sprite2D.texture = broken_armor_texture
	
func _dead_sprite() -> void:
	dead_zombie = true
	$Sprite2D.texture = dead_zombie_texture

func die():
	if is_dead:
		return

	is_dead = true
	died.emit()
	await get_tree().create_timer(2.0).timeout
	queue_free()


func _on_attack_area_body_entered(area: Node2D):
	var plant = area.get_parent()
	if plant.is_in_group("plants"):
		current_target = plant
	if $AttackTime.is_stopped():
		$AttackTimer.start()
		#Add it to plants group


func _on_attack_area_body_exited(body: Node2D):
	if body == current_target:
		current_target = null
		$AttackTimer.stop()

func _on_attack_area_area_entered(area: Area2D) -> void:
	var plant = area.get_parent()
	
	if plant.is_in_group("plants"):
		current_target = plant
	if $AttackTimer.is_stopped():
		$AttackTimer.start()
	
	
	
	
func _on_attack_area_area_exited(area:Area2D)-> void:
	var plant = area.get_parent()
	if plant == current_target:
		current_target = null
		$AttackTimer.stop()

func _on_attack_timer_timeout():
	if not is_instance_valid(current_target):
		$AttackTimer.stop()
		return
	if current_target.has_method("take_damage"):
		current_target.take_damage(attack_damage)
		Sfx.play("eat", 0.15, -6.0)
		$AttackTimer.start()
	else:
		$AttackTimer.stop()
		
func _find_target() -> Node:
	var best: Node2D = null
	var best_dist := INF
	for area in $AttackArea.get_overlapping_areas():
		var plant := area.get_parent() as Node2D
		if plant == null or not plant.is_in_group("plants"):
			continue
		var dist := global_position.distance_to(plant.global_position)
		if dist < best_dist:
			best_dist = dist
			best = plant
	return best
