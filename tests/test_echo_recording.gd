class_name EchoRecordingTests
extends "res://tests/test_suite_base.gd"


func run() -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	var recording: EchoRecording = EchoRecording.new()
	var all_added: bool = true
	for index: int in range(GameplayConstants.EXPECTED_SAMPLES_PER_SEGMENT):
		var sample_time: float = float(index) / float(GameplayConstants.RECORDING_RATE)
		all_added = recording.add_frame(
			sample_time,
			Vector2(float(index), 0.0),
			Vector2.RIGHT
		) and all_added

	var monotonic: bool = all_added
	var previous_time: float = -1.0
	for frame: EchoFrame in recording.get_frames_copy():
		monotonic = monotonic and frame.time_offset() > previous_time
		previous_time = frame.time_offset()
	results.append(result(
		"recording timestamps are monotonic",
		monotonic,
		"Every scheduled frame must be strictly newer than the prior frame."
	))

	results.append(result(
		"eight seconds at 30 Hz stays near 240 bounded samples",
		recording.frame_count() == GameplayConstants.EXPECTED_SAMPLES_PER_SEGMENT
			and recording.frame_count() <= GameplayConstants.MAX_RECORDING_FRAMES,
		"Observed %d samples; expected %d." % [
			recording.frame_count(), GameplayConstants.EXPECTED_SAMPLES_PER_SEGMENT
		]
	))

	recording.complete()
	var completed_count: int = recording.frame_count()
	var rejected_mutation: bool = not recording.add_frame(
		GameplayConstants.ECHO_SEGMENT_DURATION,
		Vector2(999.0, 999.0),
		Vector2.DOWN
	)
	var next_segment: EchoRecording = EchoRecording.new()
	next_segment.add_frame(0.0, Vector2(40.0, 50.0), Vector2.DOWN)
	results.append(result(
		"completed recording remains immutable when next segment begins",
		rejected_mutation
			and recording.frame_count() == completed_count
			and next_segment.frame_count() == 1,
		"Completed data must reject append operations and remain independent."
	))
	return results
