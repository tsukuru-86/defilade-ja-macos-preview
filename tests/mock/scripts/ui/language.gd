extends RefCounted
static var current := "en"
static var _tr: Translation
static var _font: FontFile
static var base := FontVariation.new()
static func _off() -> void:
	if _tr:
		TranslationServer.remove_translation(_tr)
	_tr = null
	base.fallbacks = []
	_font = null
	Dossier.lang = {}
	Dossier.lang_on = false
static func _compile(_map: Dictionary) -> void:
	pass
static func _bases() -> Array[Font]:
	return [base]
static func use(id: String) -> void:
	_off()
	current = id
	TranslationServer.set_locale(id)
