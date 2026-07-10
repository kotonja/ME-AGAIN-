extends SceneTree

## Usage: godot --headless --path . --script res://tests/run_tests.gd

const ECHO_RECORDING_TESTS_SCRIPT: Script = preload("res://tests/test_echo_recording.gd")
const ECHO_PLAYBACK_TESTS_SCRIPT: Script = preload("res://tests/test_echo_playback.gd")
const ECHO_LIMIT_TESTS_SCRIPT: Script = preload("res://tests/test_echo_limit.gd")
const ECHO_RESET_AND_LOAD_TESTS_SCRIPT: Script = preload("res://tests/test_reset_and_load.gd")

var _passed: int = 0
var _failed: int = 0


func _init() -> void:
	call_deferred(&"_run_all")


func _run_all() -> void:
	print("ME, AGAIN! M1 HEADLESS TESTS")
	var suites: Array[RefCounted] = [
		ECHO_RECORDING_TESTS_SCRIPT.new() as RefCounted,
		ECHO_PLAYBACK_TESTS_SCRIPT.new() as RefCounted,
		ECHO_LIMIT_TESTS_SCRIPT.new() as RefCounted,
		ECHO_RESET_AND_LOAD_TESTS_SCRIPT.new() as RefCounted,
	]
	for suite: RefCounted in suites:
		_run_suite(suite)

	print("TEST TOTAL: %d passed, %d failed, %d total" % [
		_passed, _failed, _passed + _failed
	])
	quit(0 if _failed == 0 else 1)


func _run_suite(suite: RefCounted) -> void:
	var raw_results: Variant = suite.call(&"run")
	if not raw_results is Array:
		_record_result({
			"name": "test suite returned an Array",
			"passed": false,
			"detail": "Suite %s returned %s." % [suite, typeof(raw_results)],
		})
		return
	for raw_result: Variant in raw_results:
		if raw_result is Dictionary:
			_record_result(raw_result)
		else:
			_record_result({
				"name": "test result is a Dictionary",
				"passed": false,
				"detail": "Suite %s returned malformed result %s." % [suite, raw_result],
			})


func _record_result(test_result: Dictionary) -> void:
	var name: String = String(test_result.get("name", "unnamed test"))
	var passed: bool = bool(test_result.get("passed", false))
	var detail: String = String(test_result.get("detail", ""))
	if passed:
		_passed += 1
		print("PASS: %s" % name)
	else:
		_failed += 1
		push_error("FAIL: %s -- %s" % [name, detail])
