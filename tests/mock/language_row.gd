class_name LanguageRow
extends RefCounted
static var redraws := 0
static func _redraw(_node: Node) -> void:
	redraws += 1
