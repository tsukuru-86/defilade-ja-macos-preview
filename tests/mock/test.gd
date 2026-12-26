extends SceneTree
const Mod = preload("res://mod.gd")
const Lang = preload("res://scripts/ui/language.gd")
const Voice = preload("res://scripts/fx/coach_voice.gd")
class Api:
	func log_info(msg): print(msg)
var fails := 0
func check(ok: bool, title: String):
	if ok:
		print("PASS: ", title)
	else:
		printerr("FAIL: ", title)
		fails += 1
func _initialize():
	run.call_deferred()
func run():
	var dir := "user://mods/defilade_ja_mac"
	DirAccess.make_dir_recursive_absolute(dir)
	var f := FileAccess.open(dir.path_join("ja.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify({"messages":{"Test menu":"テスト画面","Test caption":"字幕テストです。"}}))
	f.close()
	DirAccess.copy_absolute("/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc", dir.path_join("japanese.ttf"))
	var voice = Voice.new()
	root.add_child(voice)
	var m = Mod.new()
	root.add_child(m)
	m._mod_init(Api.new())
	for i in 6:
		await process_frame
	check(Lang.current == "ja", "language activated")
	check(m.tr("Test menu") == "テスト画面", "translation lookup")
	check(m.tr("TEST MENU") == "テスト画面", "uppercase lookup")
	check(Lang.base.fallbacks.size() == 1, "font fallback")
	check(Dossier.lang_on and Dossier.lang.has("Test menu"), "dossier map")
	check(voice.words[0]["w"] == "字幕テストです。", "caption converted")
	m._mod_unload()
	check(Lang.current == "en", "language restored")
	check(Lang.base.fallbacks.is_empty(), "font restored")
	check(voice.words[0]["w"] == "Test" and voice.chunks == [[0,1]], "caption restored")
	m.queue_free()
	f = FileAccess.open(dir.path_join("ja.json"), FileAccess.WRITE)
	f.store_string("{}")
	f.close()
	var bad = Mod.new()
	root.add_child(bad)
	bad._mod_init(Api.new())
	for i in 6:
		await process_frame
	check(Lang.current == "en" and not bad._active, "invalid data fails closed")
	bad.queue_free()
	voice.queue_free()
	await process_frame
	quit(1 if fails else 0)
