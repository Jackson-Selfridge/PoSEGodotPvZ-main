class_name LawnMower
extends Area2D

const KILL_DAMAGE:=99999

@export var speed:= 400.0

var _running :=false
var _end_x:=0.0

func _ready()->void:
	area_entered.connect(_on_area_entered)
	set_physics_process(false)
func setup(end_x: float) ->void:
	_end_x=end_x
	
func _physics_process(delta: float)->void:
	position.x += speed*delta

	if global_position.x > _end_x:
		queue_free()

func _on_area_entered(area: Area2D)->void:
	var zombie :=area.get_parent()
	if not zombie.has_method("take_damage"):
		return
	if not _running:
		_running=true
		set_physics_process(true)
		Sfx.play("lawnmower")
	zombie.take_damage(KILL_DAMAGE)
