class_name ContainsInAnyOrder
extends Matcher

const Expectation := preload("res://addons/gdcrest/core/expectation.gd")
const Items := preload("res://addons/gdcrest/core/items.gd")
const Literal := preload("res://addons/gdcrest/core/literal.gd")
const Misfit := preload("res://addons/gdcrest/core/misfit.gd")

var _items: Array


func _init(items: Array) -> void:
	_items = items


func matches(actual: Variant) -> bool:
	return (
		Items.new(actual).sequential()
		and Items.new(actual).array().size() == _items.size()
		and not _owners(Items.new(actual).array()).has(-1)
	)


func description() -> String:
	var texts: Array = _items.map(
		func(item: Variant) -> String: return Expectation.new(item).description()
	)
	return "exactly [%s], in any order" % ", ".join(PackedStringArray(texts))


func mismatch(actual: Variant) -> String:
	return (
		_difference(Items.new(actual).array())
		if Items.new(actual).sequential()
		else str(Misfit.new(actual))
	)


func _difference(list: Array) -> String:
	var owners: Array[int] = _owners(list)
	var strangers: Array = range(list.size()).filter(
		func(item: int) -> bool: return not owners.has(item)
	)
	var pending: Array = range(_items.size()).filter(
		func(index: int) -> bool: return owners[index] == -1
	)
	return (
		"%s was not expected" % Literal.new(list[strangers[0]])
		if not strangers.is_empty()
		else (
			"%s was missing" % Expectation.new(_items[pending[0]]).description()
			if not pending.is_empty()
			else "matched"
		)
	)


func _owners(list: Array) -> Array[int]:
	var fits: Array = _fits(list)
	var owners: Array[int] = []
	owners.resize(_items.size())
	owners.fill(-1)
	for item: int in list.size():
		var visited: Array[bool] = []
		visited.resize(_items.size())
		_paired(item, fits, owners, visited)
	return owners


func _paired(item: int, fits: Array, owners: Array[int], visited: Array[bool]) -> bool:
	var found: bool = false
	for index: int in _items.size():
		if not found and not visited[index] and fits[item][index]:
			visited[index] = true
			found = owners[index] == -1 or _paired(owners[index], fits, owners, visited)
			if found:
				owners[index] = item
	return found


func _fits(list: Array) -> Array:
	var expectations: Array = _items.map(
		func(item: Variant) -> Matcher: return Expectation.new(item)
	)
	return list.map(
		func(item: Variant) -> Array:
			return expectations.map(func(matcher: Matcher) -> bool: return matcher.matches(item))
	)
