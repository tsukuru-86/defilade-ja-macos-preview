extends Node
# Derived from mesopie/defilade-ja v1.1.1, MIT (see LICENSE.upstream).
# macOS adapter: DefiladeSE lifecycle, user:// data, Mac fonts, no preference writes.
const ID := "ja"
const DATA := "user://mods/defilade_ja_mac/ja.json"
const CAP_CHARS := 30
const FONTS := [
	"/System/Library/Fonts/ヒラギノ角ゴシック W3.ttc",
	"/System/Library/Fonts/ヒラギノ角ゴシック W6.ttc",
	"/System/Library/Fonts/Hiragino Sans W3.ttc",
	"/System/Library/Fonts/Hiragino Sans GB.ttc",
	"/Library/Fonts/NotoSansJP-Regular.ttf",
]
var L: GDScript
var font: FontFile
var _voices: Array[Node] = []
var _caption_original := {}
var _active := false
var _previous := ""
var _api
var _generation := 0

func _mod_init(api) -> void:
	_api = api
	_generation += 1
	_activate.call_deferred(_generation)

func _activate(generation: int) -> void:
	if not is_inside_tree() or generation != _generation:
		return
	await get_tree().process_frame
	if not is_inside_tree() or generation != _generation:
		return
	L = load("res://scripts/ui/language.gd") as GDScript
	if L == null or not L.has_method("_off") or not L.has_method("_compile") or not L.has_method("_bases") or not L.has_method("use"):
		push_warning("[ja_mac] incompatible Language API")
		return
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA))
	if not doc is Dictionary or not doc.get("messages") is Dictionary or doc["messages"].is_empty():
		push_warning("[ja_mac] invalid or missing ja.json")
		return
	var msgs: Dictionary = doc["messages"]
	for key in msgs:
		if not key is String or not msgs[key] is String:
			push_warning("[ja_mac] invalid message value")
			return
	font = _load_font()
	if font == null:
		push_warning("[ja_mac] Japanese font not found; no changes made")
		return
	var tr_script := load("res://scripts/ui/lang_translation.gd") as GDScript
	if tr_script == null:
		push_warning("[ja_mac] missing translation script")
		return
	_previous = String(L.current)
	if _previous == ID:
		push_warning("[ja_mac] another Japanese translation is active; restart without it")
		return
	var map := msgs.duplicate()
	for en: String in msgs:
		var up := en.to_upper()
		if not map.has(up):
			map[up] = msgs[en]
	var t: Translation = tr_script.new()
	t.locale = ID
	for key: String in map:
		t.add_message(key, map[key])
	L._off()
	L._tr = t
	TranslationServer.add_translation(t)
	L._font = font
	for base: Font in L._bases():
		var fb := base.fallbacks.duplicate()
		if not fb.has(font):
			fb.append(font)
			base.fallbacks = fb
	Dossier.lang = map
	L._compile(map)
	Dossier.lang_on = true
	TranslationServer.set_locale(ID)
	L.current = ID
	_active = true
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 1000
	get_tree().node_added.connect(_on_node_added)
	_scan(get_tree().root)
	LanguageRow._redraw(get_tree().root)
	_api.log_info("[ja_mac] loaded %d source messages" % msgs.size())

func _load_font() -> FontFile:
	var paths := FONTS.duplicate()
	# Optional local override. Font binaries are never supplied by this project.
	paths.push_front("user://mods/defilade_ja_mac/japanese.ttf")
	for p: String in paths:
		if FileAccess.file_exists(p):
			var f := FontFile.new()
			if f.load_dynamic_font(p) == OK and f.has_char(0x65e5) and f.has_char(0x3042) and f.has_char(0x30a2):
				return f
	return null

func _scan(n: Node) -> void:
	_on_node_added(n)
	for child in n.get_children():
		_scan(child)

func _on_node_added(n: Node) -> void:
	var sc := n.get_script() as Script
	if sc != null and sc.resource_path.ends_with("fx/coach_voice.gd") and "words" in n and "chunks" in n and not _voices.has(n):
		_voices.append(n)

func _restore_captions() -> void:
	for key in _caption_original.keys():
		var rec: Dictionary = _caption_original[key]
		var v = rec["node"].get_ref()
		if is_instance_valid(v) and v.get("words") == rec["new_words"] and v.get("chunks") == rec["new_chunks"]:
			v.set("words", rec["words"])
			v.set("chunks", rec["chunks"])
	_caption_original.clear()

func _mod_unload() -> void:
	_generation += 1
	if not _active:
		return
	_active = false
	_restore_captions()
	_voices.clear()
	if is_inside_tree() and get_tree().node_added.is_connected(_on_node_added):
		get_tree().node_added.disconnect(_on_node_added)
	if L != null and L.current == ID:
		L.use(_previous)
		if is_inside_tree():
			LanguageRow._redraw(get_tree().root)
	L = null

func _exit_tree() -> void:
	_mod_unload()

# --- 教官の字幕 ---

func _process(_dt: float) -> void:
	if not _active or _voices.is_empty() or L == null or L.current != ID:
		_restore_captions()
		return
	for key in _caption_original.keys():
		if not is_instance_valid(_caption_original[key]["node"].get_ref()):
			_caption_original.erase(key)
	for v: Node in _voices.duplicate():
		if not is_instance_valid(v):
			_voices.erase(v)
		else:
			_voice_caption(v)

func _voice_caption(v: Node) -> void:
	var words: Array = v.get("words")
	var key := v.get_instance_id()
	if words.is_empty():
		_caption_original.erase(key)
		return
	if _caption_original.has(key) and words == _caption_original[key]["new_words"]:
		return
	_caption_original.erase(key)
	var en := []
	for w: Dictionary in words:
		en.append(String(w.get("w", "")))
	var line := " ".join(en)
	var ja := String(tr(line))
	if ja == line or ja.is_empty():
		return
	# 日本語のかたまりは、英文の同じ割合の位置にある語の時刻に出す(声に合わせる)
	var chunks: Array = v.get("chunks")
	var at: Array[float] = []
	var total := 0
	for w: String in en:
		at.append(float(total))
		total += w.length() + 1
	var pieces := _ja_pieces(ja)
	if pieces.is_empty():
		return
	var nw := words.duplicate()
	nw.clear()
	var nc := chunks.duplicate()
	nc.clear()
	var done := 0
	for i in pieces.size():
		var want := float(done) / ja.length() * total
		var k := 0
		while k + 1 < at.size() and at[k + 1] <= want:
			k += 1
		var t := float(words[k].get("t", 0.0))
		if not nw.is_empty():
			t = maxf(t, float(nw[-1]["t"]) + 0.05)
		# 1つのかたまりは、英文で次のかたまりが始まる語の手前まで出し続ける
		var nxt := float(done + pieces[i].length()) / ja.length() * total
		var k2 := k
		while k2 + 1 < at.size() and at[k2 + 1] < nxt:
			k2 += 1
		var last: Dictionary = words[k2]
		var d := maxf(0.07, float(last.get("t", t)) + float(last.get("d", 0.07)) - t)
		nw.append({"w": pieces[i], "t": t, "d": d})
		done += pieces[i].length()
		if not chunks.is_empty() and chunks[0] is PackedInt32Array:
			nc.append(PackedInt32Array([i]))
		else:
			nc.append([i])
	_caption_original[key] = {"node": weakref(v), "words": words, "chunks": chunks, "new_words": nw, "new_chunks": nc}
	v.set("words", nw)
	v.set("chunks", nc)

# 訳文を句読点で、1つが CAP_CHARS 文字以内のかたまりに分ける(日本語は語の間に空白が無いので、かたまり1つを1語として渡す)。
# 句読点の間が長すぎる時は、真ん中に近い助詞の後ろで切る
func _ja_pieces(s: String) -> Array[String]:
	var parts: Array[String] = []
	var cur := ""
	for ch in s:
		cur += ch
		if ch in "、。!?！？":
			parts.append(cur)
			cur = ""
	if cur != "":
		parts.append(cur)
	var small: Array[String] = []
	for p in parts:
		_ja_cut(p, small)
	var out: Array[String] = []
	var acc := ""
	for p in small:
		if acc != "" and acc.length() + p.length() > CAP_CHARS:
			out.append(acc)
			acc = ""
		acc += p
	if acc.strip_edges() != "":
		out.append(acc.strip_edges())
	return out

func _ja_cut(p: String, out: Array[String]) -> void:
	if p.length() <= CAP_CHARS:
		out.append(p)
		return
	var best := -1
	for i in range(2, p.length() - 2):
		if p[i - 1] in "をにがはでとものへ" and not (p[i] in "、。ぁぃぅぇぉっゃゅょーをにがはでとも"):
			if best < 0 or absi(i - p.length() / 2) < absi(best - p.length() / 2):
				best = i
	if best < 0:
		best = p.length() / 2
	_ja_cut(p.substr(0, best), out)
	_ja_cut(p.substr(best), out)

