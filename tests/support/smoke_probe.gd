class_name SmokeProbe
extends Node

## Runs after Main (priority 100) and signals only after the exact final tick.

signal simulation_finished()

var target_ticks: int = 2100
var tick: int = 0


func _ready() -> void:
	process_physics_priority = 200


func _physics_process(_delta: float) -> void:
	tick += 1
	if tick >= target_ticks:
		set_physics_process(false)
		simulation_finished.emit()
