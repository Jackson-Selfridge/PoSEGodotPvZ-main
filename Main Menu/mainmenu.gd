extends Control

func _ready() -> void:
	Music.play_track("main_menu")

func _on_start_button_button_down() -> void:
	get_tree().change_scene_to_file("res://Main Game/pvzgame.tscn")
	Sfx.play("start", 0.1)
	Sfx.play("laugh", 0.1)
	

func _on_quit_button_button_down() -> void:
	get_tree().quit()
