class_name SmokeInputDriver
extends Node

## Deterministic pre-player input schedule for the 35-second M1 smoke.

var tick: int = 0


func _ready() -> void:
	process_physics_priority = -200


func _physics_process(_delta: float) -> void:
	tick += 1
	if tick == 1:
		Input.action_press(&"move_down")
	elif tick == 25:
		Input.action_release(&"move_down")
		Input.action_press(&"ink_strike")
	elif tick == 26:
		Input.action_release(&"ink_strike")


func release_actions() -> void:
	Input.action_release(&"move_down")
	Input.action_release(&"ink_strike")
