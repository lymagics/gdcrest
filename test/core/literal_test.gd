extends GdUnitTestSuite

const Literal := preload("res://addons/gdcrest/core/literal.gd")


func test_quotes_text_and_escapes_quotes_tabs_and_newlines() -> void:
	(
		assert_str(str(Literal.new('idle "the\tfirst"\nframe')))
		. override_failure_message(
			"Literal must quote text and escape its quotes, tabs and newlines"
		)
		. is_equal('"idle \\"the\\tfirst\\"\\nframe"')
	)


func test_escapes_backslashes_in_text() -> void:
	(
		assert_str(str(Literal.new("C:\\save")))
		. override_failure_message(
			"Literal must escape a backslash so the text reads unambiguously"
		)
		. is_equal('"C:\\\\save"')
	)


func test_keeps_unicode_text_as_is() -> void:
	(
		assert_str(str(Literal.new("Київ ☕")))
		. override_failure_message("Literal must keep Unicode characters untouched")
		. is_equal('"Київ ☕"')
	)


func test_prefixes_a_string_name_with_ampersand() -> void:
	(
		assert_str(str(Literal.new(&"idle")))
		. override_failure_message("Literal must render a StringName with the & prefix")
		. is_equal('&"idle"')
	)


func test_renders_the_largest_int_as_is() -> void:
	(
		assert_str(str(Literal.new(9223372036854775807)))
		. override_failure_message("Literal must render the int64 maximum digit for digit")
		. is_equal("9223372036854775807")
	)


func test_renders_a_whole_float_with_a_decimal_point() -> void:
	(
		assert_str(str(Literal.new(3.0)))
		. override_failure_message("Literal must render a whole float with a decimal point")
		. is_equal("3.0")
	)


func test_renders_a_float_in_its_shortest_round_trip_form() -> void:
	(
		assert_str(str(Literal.new(1.0 / 3.0)))
		. override_failure_message("Literal must render a third with every round-trip digit")
		. is_equal("0.3333333333333333")
	)


func test_renders_nan_in_capitals() -> void:
	(
		assert_str(str(Literal.new(NAN)))
		. override_failure_message("Literal must render NAN as NAN")
		. is_equal("NAN")
	)


func test_renders_negative_infinity() -> void:
	(
		assert_str(str(Literal.new(-INF)))
		. override_failure_message("Literal must render negative infinity as -INF")
		. is_equal("-INF")
	)


func test_keeps_the_sign_of_negative_zero() -> void:
	(
		assert_str(str(Literal.new(-0.0)))
		. override_failure_message("Literal must keep the minus sign of negative zero")
		. is_equal("-0.0")
	)


func test_adds_a_decimal_point_to_a_float_in_scientific_form() -> void:
	(
		assert_str(str(Literal.new(1e22)))
		. override_failure_message("Literal must give a float in scientific form a decimal point")
		. is_equal("1.0e+22")
	)


func test_renders_null_as_null() -> void:
	(
		assert_str(str(Literal.new(null)))
		. override_failure_message("Literal must render null as the word null")
		. is_equal("null")
	)


func test_renders_nested_arrays_with_literal_items() -> void:
	(
		assert_str(str(Literal.new([1, ["run", 2.5], false])))
		. override_failure_message("Literal must render nested array items with their own forms")
		. is_equal('[1, ["run", 2.5], false]')
	)


func test_cuts_an_array_after_twenty_items() -> void:
	(
		assert_str(str(Literal.new(range(68))))
		. override_failure_message("Literal must show twenty items and count the rest")
		. ends_with("18, 19, ... (48 more)]")
	)


func test_renders_a_packed_array_like_an_array() -> void:
	(
		assert_str(str(Literal.new(PackedFloat32Array([0.5, -2.0]))))
		. override_failure_message("Literal must render a packed float array like an array")
		. is_equal("[0.5, -2.0]")
	)


func test_renders_a_dictionary_with_literal_keys_and_values() -> void:
	(
		assert_str(str(Literal.new({"health": 3.0, 7: &"tag"})))
		. override_failure_message("Literal must render dictionary keys and values as literals")
		. is_equal('{"health": 3.0, 7: &"tag"}')
	)


func test_renders_a_vector_with_godot_text() -> void:
	(
		assert_str(str(Literal.new(Vector3(1, 0, 0.25))))
		. override_failure_message("Literal must render a vector the way Godot prints it")
		. is_equal("(1.0, 0.0, 0.25)")
	)


func test_uses_the_text_of_an_object_that_defines_one() -> void:
	(
		assert_str(str(Literal.new(FakeTag.new("jump"))))
		. override_failure_message("Literal must use the _to_string() text of an object")
		. is_equal("tag jump")
	)


func test_names_the_class_of_an_object_without_text() -> void:
	(
		assert_str(str(Literal.new(FakeCircle.new(4.5))))
		. override_failure_message("Literal must name the class of an object with no text")
		. starts_with("<FakeCircle#")
	)


func test_cuts_long_text_to_two_hundred_characters() -> void:
	(
		assert_int(str(Literal.new("x".repeat(5000))).length())
		. override_failure_message("Literal must cut a huge text down to 200 characters")
		. is_equal(200)
	)


func test_marks_the_cut_in_the_middle_of_long_text() -> void:
	(
		assert_str(str(Literal.new("a".repeat(150) + "b".repeat(150))))
		. override_failure_message("Literal must mark the middle of a cut text with an ellipsis")
		. contains("aaa...bbb")
	)


func test_renders_vector_components_apart_from_their_rounded_neighbours() -> void:
	(
		assert_str(str(Literal.new(Vector2(0.1000001, -7.5))))
		. override_failure_message(
			"Literal must not round a vector so far that it reads like a different vector"
		)
		. is_not_equal("(0.1, -7.5)")
	)


func test_renders_a_tiny_vector_component_without_rounding_it_to_zero() -> void:
	(
		assert_str(str(Literal.new([Vector3(-3.25, 1e-9, 64.0)])))
		. override_failure_message("Literal must keep a tiny vector component inside a list")
		. is_equal("[(-3.25, 1.0e-09, 64.0)]")
	)


func test_renders_every_digit_of_each_component_of_a_tuple(
	value: Variant,
	text: String,
	_test_parameters := [
		[Color(0.5000001, 0.0, 0.75, 0.125), "(0.5000001, 0.0, 0.75, 0.125)"],
		[Quaternion(0, -0.7071068, 0, 0.7071068), "(0.0, -0.7071068, 0.0, 0.7071068)"],
		[Vector4(1e6, -0.0, 2.0000002, -33), "(1000000.0, -0.0, 2.0000002, -33.0)"],
	]
) -> void:
	(
		assert_str(str(Literal.new(value)))
		. override_failure_message("Literal must render each component with every digit")
		. is_equal(text)
	)


func test_renders_every_digit_of_each_part_of_a_compound_value(
	value: Variant,
	text: String,
	_test_parameters := [
		[Rect2(0.2000001, -8, 16, 0.375), "[P: (0.2000001, -8.0), S: (16.0, 0.375)]"],
		[
			AABB(Vector3(-0.0078125, 5, 2), Vector3(1, 11, 0.6000001)),
			"[P: (-0.0078125, 5.0, 2.0), S: (1.0, 11.0, 0.6000001)]",
		],
		[Plane(0, 0, -1, 1.0000001), "[N: (0.0, 0.0, -1.0), D: 1.0000001]"],
		[
			Basis(Vector3(0.7000001, 0, 0), Vector3(0, -3, 0), Vector3(0, 0, 1e-7)),
			"[X: (0.7000001, 0.0, 0.0), Y: (0.0, -3.0, 0.0), Z: (0.0, 0.0, 1.0e-07)]",
		],
		[
			Transform2D(Vector2(0.9000001, 0), Vector2(0, 2.5), Vector2(-640, 360)),
			"[X: (0.9000001, 0.0), Y: (0.0, 2.5), O: (-640.0, 360.0)]",
		],
		[
			Transform3D(
				Basis(Vector3(0.3000001, 0, -2), Vector3(0, 9, 0), Vector3(0, 0, -0.5)),
				Vector3(-17, 4096, 0.0625)
			),
			(
				"[X: (0.3000001, 0.0, -2.0), Y: (0.0, 9.0, 0.0), Z: (0.0, 0.0, -0.5),"
				+ " O: (-17.0, 4096.0, 0.0625)]"
			),
		],
		[
			Projection(
				Vector4(1.0000001, 0, 0, 0),
				Vector4(0, 7, 0, 0),
				Vector4(0, 0, -1.25, -1),
				Vector4(0, 0, -0.1, 0)
			),
			(
				"[X: (1.0000001, 0.0, 0.0, 0.0), Y: (0.0, 7.0, 0.0, 0.0),"
				+ " Z: (0.0, 0.0, -1.25, -1.0), W: (0.0, 0.0, -0.1, 0.0)]"
			),
		],
	]
) -> void:
	(
		assert_str(str(Literal.new(value)))
		. override_failure_message("Literal must render each part with every digit")
		. is_equal(text)
	)
