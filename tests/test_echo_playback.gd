class_name EchoPlaybackTests
extends "res://tests/test_suite_base.gd"


func run() -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	var recording: EchoRecording = EchoRecording.new(1.0)
	recording.add_frame(0.0, Vector2.ZERO, Vector2.RIGHT)
	recording.add_frame(1.0, Vector2(100.0, 40.0), Vector2.DOWN)
	recording.add_ink_strike_event(0.5, Vector2.UP)
	recording.complete()

	var interpolated: Vector2 = recording.evaluate_position(0.5)
	results.append(result(
		"playback interpolates between neighboring samples",
		interpolated.is_equal_approx(Vector2(50.0, 20.0)),
		"Midpoint was %s." % interpolated
	))

	var before_events: Array[EchoRecording.ActionEvent] = recording.get_action_events_between(-0.001, 0.49)
	var crossing_events: Array[EchoRecording.ActionEvent] = recording.get_action_events_between(0.49, 0.51)
	var after_events: Array[EchoRecording.ActionEvent] = recording.get_action_events_between(0.51, 1.0)
	var correct_event: bool = (
		crossing_events.size() == 1
		and crossing_events[0].action() == EchoRecording.ACTION_INK_STRIKE
		and crossing_events[0].facing().is_equal_approx(Vector2.UP)
	)
	results.append(result(
		"recorded action activates once in its crossing interval",
		before_events.is_empty() and correct_event and after_events.is_empty(),
		"Interval counts were %d, %d, %d." % [
			before_events.size(), crossing_events.size(), after_events.size()
		]
	))

	var boundary_recording: EchoRecording = EchoRecording.new(1.0)
	boundary_recording.add_frame(0.0, Vector2.ZERO, Vector2.RIGHT)
	boundary_recording.add_frame(1.0, Vector2.ZERO, Vector2.RIGHT)
	boundary_recording.add_ink_strike_event(0.0, Vector2.LEFT)
	boundary_recording.complete()
	var spawn_events: Array[EchoRecording.ActionEvent] = (
		boundary_recording.get_action_events_between(-0.001, 0.0)
	)
	var duplicate_events: Array[EchoRecording.ActionEvent] = (
		boundary_recording.get_action_events_between(0.0, 0.1)
	)
	var next_loop_events: Array[EchoRecording.ActionEvent] = (
		boundary_recording.get_action_events_between(-0.001, 0.0)
	)
	results.append(result(
		"boundary action is eligible at spawn and once on each loop",
		spawn_events.size() == 1
			and duplicate_events.is_empty()
			and next_loop_events.size() == 1,
		"The (previous, current] cursor must include t=0 only after a cursor reset."
	))
	return results
