extends GdUnitTestSuite

const Misfit := preload("res://addons/gdcrest/core/misfit.gd")


func test_names_the_type_and_value() -> void:
	(
		assert_str(str(Misfit.new("3")))
		. override_failure_message("Misfit must give the type and value of a wrong value")
		. is_equal('was a String: "3"')
	)


func test_uses_an_before_a_vowel() -> void:
	(
		assert_str(str(Misfit.new(AABB())))
		. override_failure_message("Misfit must use an before a type name starting with a vowel")
		. starts_with("was an AABB: ")
	)


func test_reports_null_plainly() -> void:
	(
		assert_str(str(Misfit.new(null)))
		. override_failure_message("Misfit must report null without a type")
		. is_equal("was null")
	)


func test_names_a_freed_object_instead_of_null() -> void:
	var timer: Timer = Timer.new()
	timer.free()
	(
		assert_str(str(Misfit.new(timer)))
		. override_failure_message("Misfit must say an object was freed, not that it was null")
		. contains("freed Object")
	)


func test_puts_an_article_before_a_freed_object() -> void:
	var thing: Object = Object.new()
	thing.free()
	(
		assert_str(str(Misfit.new(thing)))
		. override_failure_message("Misfit must name a freed object with an article, like a type")
		. starts_with("was a freed Object: ")
	)
