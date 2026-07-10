class_name EchoLimitTests
extends "res://tests/test_suite_base.gd"


func run() -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	var manager: EchoManager = EchoManager.new()
	var echoes: Array[Node] = []
	for index: int in range(4):
		var echo: Node = Node.new()
		echo.name = "MockEcho%d" % (index + 1)
		echoes.append(echo)
		manager.track_echo(echo)

	var active: Array[Node] = manager.active_echoes()
	var order_is_correct: bool = (
		active.size() == GameplayConstants.MAX_ACTIVE_ECHOES
		and active[0] == echoes[1]
		and active[1] == echoes[2]
		and active[2] == echoes[3]
	)
	results.append(result(
		"adding a fourth echo removes the oldest and leaves three",
		manager.active_count() == 3 and not is_instance_valid(echoes[0]) and order_is_correct,
		"Active bookkeeping count was %d." % manager.active_count()
	))

	manager.reset_echoes()
	results.append(result(
		"echo reset clears active bookkeeping",
		manager.active_count() == 0,
		"Active bookkeeping count after reset was %d." % manager.active_count()
	))
	manager.free()
	return results
