class_name IsCloseTo
extends Matcher

const Literal := preload("res://addons/gdcrest/core/literal.gd")
const Misfit := preload("res://addons/gdcrest/core/misfit.gd")

var _expected: Variant
var _delta: Variant


func _init(expected: Variant, delta: Variant) -> void:
	_expected = expected
	_delta = delta


func matches(actual: Variant) -> bool:
	return typeof(actual) in [TYPE_INT, TYPE_FLOAT] and _distance(actual) <= _delta


func description() -> String:
	return "a number within %s of %s" % [Literal.new(_delta), Literal.new(_expected)]


func mismatch(actual: Variant) -> String:
	return (
		"was %s, %s away" % [Literal.new(actual), Literal.new(_distance(actual))]
		if typeof(actual) in [TYPE_INT, TYPE_FLOAT]
		else str(Misfit.new(actual))
	)


func _distance(actual: Variant) -> Variant:
	return abs(actual - _expected) if _fits(actual) else absf(float(actual) - float(_expected))


# Two ints of opposite signs can be further apart than the largest int, and their difference wraps.
func _fits(actual: Variant) -> bool:
	var ints: bool = typeof(actual) == TYPE_INT and typeof(_expected) == TYPE_INT
	var low: Variant = min(actual, _expected)
	var high: Variant = max(actual, _expected)
	return not ints or low >= 0 or high <= 9223372036854775807 + low
