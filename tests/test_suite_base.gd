class_name TestSuiteBase
extends RefCounted

## Minimal shared interface for the dependency-free headless test runner.


func run() -> Array[Dictionary]:
	return []


func result(name: String, passed: bool, detail: String = "") -> Dictionary:
	return {
		"name": name,
		"passed": passed,
		"detail": detail,
	}
