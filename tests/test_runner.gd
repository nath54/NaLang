extends Node

# Minimal headless test runner (no external dependency such as GUT).
# Run with:
#   godot --headless --path . res://tests/test_runner.tscn

var _passed: int = 0
var _failed: int = 0
var _checks: int = 0
var _current: String = ""
var _captured_attempted_sheets: Array[String] = []

const QUIZ_RESULT_SCENE: PackedScene = preload("res://pages/menu_principal/Quiz/Quiz_result.tscn")
const SETTINGS_SCENE: PackedScene = preload("res://pages/menu_principal/Parametres/MainSettings.tscn")
const MAIN_MENU_SCENE: PackedScene = preload("res://pages/menu_principal/MainMenu.tscn")
const EXERCISE_SESSION_SCENE: PackedScene = preload("res://pages/menu_principal/Exercices/ExerciceSession.tscn")
const COURSE_SCENE: PackedScene = preload("res://pages/menu_principal/NotionsImportantes/Cours.tscn")
const FICHE_SCENE: PackedScene = preload("res://pages/menu_principal/FichesCustom/Fiche.tscn")
const LICENSE_SCENE: PackedScene = preload("res://pages/menu_principal/Parametres/LicensePage.tscn")


func _ready() -> void:
	_run("traite_txt", _test_traite_txt)
	_run("levenshtein", _test_levenshtein)
	_run("uuid / sheet id", _test_uuid_and_sheet_id)
	_run("load_file", _test_load_file)
	_run("fiche accessors", _test_fiche_accessors)
	_run("dictionary sheets", _test_dictionary_sheets)
	_run("sheet search", _test_sheet_search)
	_run("sheet pagination", _test_sheet_pagination)
	_run("element importance", _test_importance)
	_run("tracking: record_answer", _test_tracking_record)
	_run("tracking: rebuild_state", _test_tracking_rebuild)
	_run("tracking: delete_sheet", _test_tracking_delete)
	_run("tracking: mastery", _test_tracking_mastery)
	_run("quiz: current pair", _test_quiz_pair)
	_run("quiz: selection", _test_quiz_selection)
	_run("quiz: init variables", _test_init_quiz_variables)
	_run("quiz: sheet mastery", _test_sheet_mastery)
	_run("mastery rules module", _test_mastery_rules)
	_run("exercise module", _test_exercise_module)
	_run("quiz module", _test_quiz_module)
	_run("sheet builder module", _test_sheet_builder)
	_run("course progress", _test_course_progress)
	_run("mcq choice order", _test_mcq_choice_order)
	_run("cloze translation", _test_cloze_translation)
	_run("course view state", _test_course_view_state)
	_run("curriculum paths", _test_curriculum_paths)
	_run("lesson sheets", _test_lesson_sheets)
	_run("attempted lesson sheets", _test_attempted_lesson_sheets)
	_run("discussions", _test_discussions)
	_run("quiz result display", _test_quiz_result)
	_run("settings lib", _test_settings_lib)
	_run("theme variations", _test_theme_variations)
	_run("backup export/import", _test_backup_lib)
	_run("settings page", _test_settings_page)
	_run("license page", _test_license_page)
	_run("static translations", _test_static_translations)

	Tracking.flush()
	CourseProgress.flush()

	print("")
	print("--- %d tests, %d checks, %d failure(s) ---" % [_passed + _failed, _checks, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


# ---------------------------------------------------------------------------
# Mini framework
# ---------------------------------------------------------------------------

func _run(name: String, fn: Callable) -> void:
	_current = name
	var before: int = _failed
	fn.call()
	if _failed == before:
		_passed += 1
		print("PASS  " + name)
	else:
		print("FAIL  " + name)


func _check(condition: bool, message: String) -> void:
	_checks += 1
	if not condition:
		_failed += 1
		printerr("  -> %s: %s" % [_current, message])


func _eq(actual: Variant, expected: Variant, message: String) -> void:
	_check(actual == expected, "%s (got %s, expected %s)" % [message, actual, expected])


func _approx(actual: float, expected: float, message: String) -> void:
	_check(absf(actual - expected) < 0.0001, "%s (got %f, expected %f)" % [message, actual, expected])


func _tmp_sheet(sheet_id: String, elements: Dictionary) -> String:
	var path: String = Global.dir_custom_fiches + sheet_id + ".json"
	var data: Dictionary = {
		"schema": 2,
		"id": sheet_id,
		"name": {"fr": sheet_id},
		"langs": ["fr", "de"],
		"elements": elements,
	}
	Lib.save_json_file(path, data)
	Lib.forget_fiche(path)
	return path


func _remove_sheet(path: String) -> void:
	Lib.forget_fiche(path)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


# ---------------------------------------------------------------------------
# Lib: text normalization and distance
# ---------------------------------------------------------------------------

func _test_traite_txt() -> void:
	_eq(Lib.traite_txt("Bonne journée, 42!"), "bonnejournee42", "accents, digits, punctuation")
	_eq(Lib.traite_txt("Ça va ?"), "cava", "spaces and question mark")
	_eq(Lib.traite_txt("  HéLLo---World  "), "helloworld", "case and dashes")
	_eq(Lib.traite_txt("123"), "123", "digits are kept")
	_eq(Lib.traite_txt(""), "", "empty input")
	_eq(Lib.traite_txt("der Mann (nominatif)"), "dermann", "parenthesised context is ignored")
	_eq(Lib.traite_txt("l'homme (sujet)"), "lhomme", "context with apostrophe is ignored")
	_eq(Lib.traite_txt("a (b (c)) d"), "ad", "nested parentheses are ignored")
	_eq(Lib.traite_txt("(seulement)"), "", "only parenthesised content")
	_eq(Lib.traite_txt("der Mann (nominatif"), "dermann", "unclosed parenthesis is ignored")
	_eq(Lib.traite_txt("der Mann )"), "dermann", "unmatched closing parenthesis is removed")
	_eq(Lib.traite_txt("Straße"), "strasse", "eszett becomes ss")
	_eq(Lib.traite_txt("Fußball"), "fussball", "eszett inside a word becomes ss")
	_eq(Lib.traite_txt("ẞ"), "ss", "capital eszett becomes ss")


func _test_levenshtein() -> void:
	_eq(Lib.levenshtein_distance("kitten", "sitting"), 3, "kitten/sitting")
	_eq(Lib.levenshtein_distance("", "abc"), 3, "empty/abc")
	_approx(Lib.normalized_levenshtein_distance("abc", "abc"), 0.0, "identical strings")
	_approx(Lib.normalized_levenshtein_distance("bonjour", "bonjur"), 1.0 / 7.0, "one deletion")
	_approx(Lib.normalized_levenshtein_distance("a", "b"), 1.0, "one substitution")
	_approx(Lib.normalized_levenshtein_distance("", "abc"), 1.0, "empty input is max distance")
	_approx(Lib.normalized_levenshtein_distance("abc", ""), 1.0, "empty solution is max distance")
	_approx(
		Lib.normalized_levenshtein_distance("bonjour", "bonjur"),
		Lib.normalized_levenshtein_distance("bonjur", "bonjour"),
		"distance is symmetric"
	)


func _test_uuid_and_sheet_id() -> void:
	var uuid: String = Lib.generate_uuid()
	_eq(uuid.length(), 32, "uuid length")
	_check(uuid != Lib.generate_uuid(), "uuid must be unique")

	var slug: String = Lib.make_sheet_id("Les Animaux !")
	_check(slug.begins_with("les_animaux_"), "slug prefix: " + slug)
	_check(not slug.contains(" "), "slug has no space")
	_eq(Lib.get_element_key("s", "e"), "s:e", "element key format")

	_check(Lib.is_custom_fiche(Global.dir_custom_fiches + "x.json"), "user:// sheet is custom")
	_check(not Lib.is_custom_fiche("res://data/fiches/x.json"), "res:// sheet is not custom")


# ---------------------------------------------------------------------------
# Lib: file loading and fiche accessors
# ---------------------------------------------------------------------------

func _test_load_file() -> void:
	_eq(Lib.load_file("res://data/fiches/__missing__.json"), {}, "missing file -> empty dict")

	var bad_path: String = Global.dir_custom_fiches + "__bad_test.json"
	var f: FileAccess = FileAccess.open(bad_path, FileAccess.WRITE)
	f.store_string("")
	f.close()
	_eq(Lib.load_file(bad_path), {}, "empty file -> empty dict")
	DirAccess.remove_absolute(bad_path)

	f = FileAccess.open(bad_path, FileAccess.WRITE)
	f.store_string("[1, 2, 3]")
	f.close()
	_eq(Lib.load_file(bad_path), {}, "array json -> empty dict")
	DirAccess.remove_absolute(bad_path)


func _test_fiche_accessors() -> void:
	var fiches: Array[String] = Lib.get_fiches()
	_check(not fiches.is_empty(), "at least one shipped fiche")
	if fiches.is_empty():
		return

	var path: String = fiches[0]
	_check(Lib.charge_fiche(path), "charge_fiche(" + path + ")")
	_check(not Lib.get_fiche_id(path).is_empty(), "fiche id")
	_check(not Lib.get_fiche_langs(path).is_empty(), "fiche langs")
	_check(not Lib.get_fiche_elements(path).is_empty(), "fiche elements")
	_check(not Lib.get_fiche_nom(path).is_empty(), "fiche name")

	Lib.forget_fiche(path)
	_check(Lib.charge_fiche(path), "charge_fiche after forget")

	var missing: String = "res://data/fiches/__missing__.json"
	_check(not Lib.charge_fiche(missing), "missing fiche is rejected")
	_eq(Lib.get_fiche_id(missing), missing, "missing fiche id falls back to path")
	_check(Lib.get_fiche_langs(missing).is_empty(), "missing fiche langs")
	_check(Lib.get_fiche_elements(missing).is_empty(), "missing fiche elements")
	_eq(Lib.get_fiche_nom(missing), "__missing__", "missing fiche name falls back to file name")


func _test_dictionary_sheets() -> void:
	var paths: Array[String] = []
	for pair in ["en_fr", "fr_en", "fr_de", "de_fr"]:
		for chunk in range(1, 11):
			var path: String = "res://data/fiches/dictionary_%s_%02d.json" % [pair, chunk]
			_check(FileAccess.file_exists(path), "dictionary sheet exists: " + path.get_file())
			paths.append(path)
	_eq(paths.size(), 40, "four directions x ten chunks")
	#
	var first: String = paths[0]
	_check(Lib.charge_fiche(first), "dictionary sheet loads")
	var elements: Dictionary = Lib.get_fiche_elements(first)
	_check(elements.size() > 0 and elements.size() <= 1000, "dictionary sheet has at most 1000 elements")
	_eq(Lib.get_fiche_id(first), "dictionary_en_fr_01", "dictionary sheet id")
	var langs: Array[String] = Lib.get_fiche_langs(first)
	_check(langs.size() == 2 and langs[0] == "en" and langs[1] == "fr",
			"dictionary sheet languages")
	_check(not Lib.get_fiche_nom(first).is_empty(), "dictionary sheet label")
	Lib.forget_fiche(first)


func _test_sheet_search() -> void:
	var old_src: String = Global.current_lang_src
	var old_dst: String = Global.current_lang_dst
	Global.current_lang_src = "en"
	Global.current_lang_dst = "fr"
	#
	var scene: Control = load("res://pages/menu_principal/FichesCustom/ListeFiches.tscn").instantiate()
	add_child(scene)
	#
	var list: VBoxContainer = scene.get_node("%ListeFiches")
	var dictionary_count: int = 0
	for child in list.get_children():
		if child is ButtonFiche and str(child.get_meta("sheet_path", "")).get_file().begins_with(
				"dictionary_"
			):
			dictionary_count += 1
	_check(dictionary_count >= 10, "dictionary sheets visible for en -> fr")
	#
	var search: LineEdit = scene.get_node("%SearchBar")
	search.text = "dictionary en fr part 1"
	scene.call("_on_search_text_changed", search.text)
	var visible_dictionary_count: int = 0
	for child in list.get_children():
		if child is ButtonFiche and child.visible:
			var path: String = str(child.get_meta("sheet_path", ""))
			if path.get_file().begins_with("dictionary_"):
				visible_dictionary_count += 1
				_eq(path.get_file(), "dictionary_en_fr_01.json", "search keeps en_fr part 1")
	_eq(visible_dictionary_count, 1, "search keeps one dictionary sheet visible")
	#
	search.text = "zzzz-no-match"
	scene.call("_on_search_text_changed", search.text)
	var visible_after: int = 0
	for child in list.get_children():
		if child is ButtonFiche and child.visible:
			visible_after += 1
	_eq(visible_after, 0, "search hides all sheets when nothing matches")
	_eq(
		TextLib.make_search_key("Dictionnaire → EN"),
		" dictionnaire en ",
		"search key normalizes and pads words"
	);
	_eq(TextLib.make_search_key("   "), "", "empty search key");
	#
	remove_child(scene)
	scene.queue_free()
	Global.current_lang_src = old_src
	Global.current_lang_dst = old_dst


func _test_sheet_pagination() -> void:
	var old_src: String = Global.current_lang_src
	var old_dst: String = Global.current_lang_dst
	Global.current_lang_src = "en"
	Global.current_lang_dst = "fr"
	#
	var path: String = "res://data/fiches/dictionary_en_fr_01.json"
	Global.ouverture_fiche = path
	Global.ouverture_fiche_readonly = true
	var scene: Control = FICHE_SCENE.instantiate()
	add_child(scene)
	#
	var list: VBoxContainer = scene.get_node("%Elts_Container")
	_eq(list.get_child_count(), 100, "first page renders 100 elements")
	var controls: HBoxContainer = scene.get_node("%PageControls")
	_check(controls.visible, "pagination controls are visible")
	var spin: SpinBox = scene.get_node("%PageSpinBox")
	_eq(int(spin.max_value), 10, "dictionary sheet has 10 pages")
	_eq(int(spin.value), 1, "pagination starts on page 1")
	#
	scene.call("_on_bt_next_pressed")
	_eq(int(spin.value), 2, "next page updates the spinbox")
	_eq(list.get_child_count(), 100, "next page renders 100 elements")
	#
	scene.call("_on_page_spinbox_value_changed", 10.0)
	_eq(int(spin.value), 10, "page jump updates the spinbox")
	_eq(list.get_child_count(), 100, "last page renders the remaining elements")
	#
	remove_child(scene)
	scene.queue_free()
	Lib.forget_fiche(path)
	Global.current_lang_src = old_src
	Global.current_lang_dst = old_dst


func _test_importance() -> void:
	var per_lang: Dictionary = {"importance": {"default": 0.5, "de": 0.8}}
	_approx(Lib.get_element_importance(per_lang, "de"), 0.8, "per-language importance")
	_approx(Lib.get_element_importance(per_lang, "fr"), 0.5, "default importance")
	_approx(Lib.get_element_importance({"importance": 0.3}, "fr"), 0.3, "scalar importance")
	_approx(
		Lib.get_element_importance({}, "fr"),
		Global.DEFAULT_IMPORTANCE,
		"missing importance falls back to default"
	)
	_approx(
		Lib.get_element_importance({"importance": {"es": 0.9}}, "fr"),
		Global.DEFAULT_IMPORTANCE,
		"unknown language falls back to default"
	)


# ---------------------------------------------------------------------------
# Tracking
# ---------------------------------------------------------------------------

func _test_tracking_record() -> void:
	var sheet: String = "__test_record"
	Tracking.delete_sheet(sheet)

	Tracking.record_answer(sheet, "e1", "fr", "de", "input", 1.0, 100)
	_approx(Tracking.get_score(sheet, "e1", "fr", "de"), 1.0, "first score")
	_eq(Tracking.get_tries(sheet, "e1", "fr", "de"), 1, "first tries")

	Tracking.record_answer(sheet, "e1", "fr", "de", "input", 0.0, 100)
	_approx(Tracking.get_score(sheet, "e1", "fr", "de"), 0.7, "weighted average 1.0 -> 0.0")
	_eq(Tracking.get_tries(sheet, "e1", "fr", "de"), 2, "second tries")

	Tracking.record_answer(sheet, "e1", "fr", "de", "input", 1.0, 100)
	_approx(Tracking.get_score(sheet, "e1", "fr", "de"), 0.79, "weighted average 0.7 -> 1.0")

	# last_n truncation
	for i in range(10):
		Tracking.record_answer(sheet, "e1", "fr", "de", "input", 1.0, 50)
	var item: Dictionary = Tracking.get_item_state(sheet, "e1", "fr", "de")
	var last_n: int = int(Tracking.get_config()["score"]["last_n"])
	_eq(item.get("last", []).size(), last_n, "last answers are capped to last_n")

	# Scores are clamped to [0, 1].
	Tracking.record_answer(sheet, "e1", "fr", "de", "input", 2.0, 0)
	var clamped: float = Tracking.get_score(sheet, "e1", "fr", "de")
	_check(clamped >= 0.0 and clamped <= 1.0, "score is clamped")

	Tracking.delete_sheet(sheet)


func _test_tracking_rebuild() -> void:
	var sheet: String = "__test_rebuild"
	Tracking.delete_sheet(sheet)

	for value in [1.0, 0.5, 0.0]:
		Tracking.record_answer(sheet, "e1", "fr", "de", "input", value, 100)

	var incremental: float = Tracking.get_score(sheet, "e1", "fr", "de")
	var tries: int = Tracking.get_tries(sheet, "e1", "fr", "de")
	var last: Array = Tracking.get_item_state(sheet, "e1", "fr", "de").get("last", [])

	Tracking.rebuild_state(sheet, "fr", "de")

	_approx(Tracking.get_score(sheet, "e1", "fr", "de"), incremental, "rebuilt score")
	_eq(Tracking.get_tries(sheet, "e1", "fr", "de"), tries, "rebuilt tries")
	_eq(Tracking.get_item_state(sheet, "e1", "fr", "de").get("last", []).size(), last.size(),
		"rebuilt last size")

	Tracking.delete_sheet(sheet)


func _test_tracking_delete() -> void:
	var sheet: String = "__test_delete"
	Tracking.delete_sheet(sheet)
	Tracking.record_answer(sheet, "e1", "fr", "de", "input", 1.0, 0)

	var history: String = "user://tracking/history/" + sheet + ".jsonl"
	_check(FileAccess.file_exists(history), "history file exists")

	Tracking.delete_sheet(sheet)
	_check(not FileAccess.file_exists(history), "history file is removed")
	_approx(Tracking.get_score(sheet, "e1", "fr", "de"), 0.0, "score is cleared")
	_eq(Tracking.get_tries(sheet, "e1", "fr", "de"), 0, "tries are cleared")


func _test_tracking_mastery() -> void:
	_approx(Tracking.get_score("__test_none", "e1", "fr", "de"), 0.0, "unknown score is 0")
	_eq(Tracking.get_tries("__test_none", "e1", "fr", "de"), 0, "unknown tries are 0")
	_check(Tracking.get_mastery_status(0.0, false) == "Not started", "mastery: not started")
	_check(Tracking.get_mastery_status(0.1, true) == "Needs work", "mastery: needs work")
	_check(Tracking.get_mastery_status(0.5, true) == "In progress", "mastery: in progress")
	_check(Tracking.get_mastery_status(0.9, true) == "Mastered", "mastery: mastered")


# ---------------------------------------------------------------------------
# Quiz
# ---------------------------------------------------------------------------

func _test_quiz_pair() -> void:
	var old_src: String = Global.current_lang_src
	var old_dst: String = Global.current_lang_dst
	var old_sens: int = Global.current_quiz_question_sens

	Global.current_lang_src = "fr"
	Global.current_lang_dst = "de"
	Global.current_quiz_question_sens = Global.QUIZ_SENS_SRC_DST
	var pair: Array[String] = Lib.get_current_quiz_pair()
	_eq(pair[0], "fr", "src -> dst pair[0]")
	_eq(pair[1], "de", "src -> dst pair[1]")

	Global.current_quiz_question_sens = Global.QUIZ_SENS_DST_SRC
	pair = Lib.get_current_quiz_pair()
	_eq(pair[0], "de", "dst -> src pair[0]")
	_eq(pair[1], "fr", "dst -> src pair[1]")

	Global.current_lang_src = old_src
	Global.current_lang_dst = old_dst
	Global.current_quiz_question_sens = old_sens


func _test_quiz_selection() -> void:
	var old_src: String = Global.current_lang_src
	var old_dst: String = Global.current_lang_dst
	var old_repetitions: bool = Global.current_quiz_allow_repetitions
	var old_elements: Dictionary = Global.quiz_all_elements
	var old_refs: Dictionary = Global.quiz_all_element_refs
	var old_available: Array[String] = Global.current_quiz_availables_elements

	Global.current_lang_src = "fr"
	Global.current_lang_dst = "de"
	Global.quiz_all_elements = {
		"s:a": {"importance": {"de": 0.9}, "fr": ["a"], "de": ["A"]},
		"s:b": {"importance": {"de": 0.1}, "fr": ["b"], "de": ["B"]},
	}
	Global.quiz_all_element_refs = {
		"s:a": {"sheet": "__test_none", "element": "a"},
		"s:b": {"sheet": "__test_none", "element": "b"},
	}

	Global.current_quiz_allow_repetitions = false
	Global.current_quiz_availables_elements = ["s:a", "s:b"]
	var first: String = Lib.select_quiz_next_question()
	var second: String = Lib.select_quiz_next_question()
	_check(not first.is_empty() and not second.is_empty(), "two elements are picked")
	_check(first != second, "no repetition without replacement")
	_eq(Lib.select_quiz_next_question(), "", "no element left")

	Global.current_quiz_allow_repetitions = true
	var repeated: String = Lib.select_quiz_next_question()
	_check(repeated in Global.quiz_all_elements, "repetition mode picks a valid element")

	Global.current_quiz_allow_repetitions = false
	Global.current_quiz_availables_elements = ["s:a", "s:b"]
	var weight_high: float = Lib.get_quiz_weight("s:a")
	var weight_low: float = Lib.get_quiz_weight("s:b")
	_check(weight_high > weight_low, "higher importance yields a higher weight")
	_check(weight_low > 0.0, "weights are positive")

	# A mastered element should weigh less than an unknown one.
	Tracking.record_answer("__test_selection", "a", "fr", "de", "input", 1.0, 0)
	Global.quiz_all_element_refs["s:a"] = {"sheet": "__test_selection", "element": "a"}
	var weight_mastered: float = Lib.get_quiz_weight("s:a")
	_check(weight_mastered < weight_high, "mastered element weighs less")
	Tracking.delete_sheet("__test_selection")

	Global.current_lang_src = old_src
	Global.current_lang_dst = old_dst
	Global.current_quiz_allow_repetitions = old_repetitions
	Global.quiz_all_elements = old_elements
	Global.quiz_all_element_refs = old_refs
	Global.current_quiz_availables_elements = old_available


func _test_init_quiz_variables() -> void:
	var old_src: String = Global.current_lang_src
	var old_dst: String = Global.current_lang_dst
	var old_selected: Array[String] = Global.quiz_selected_fiches
	var old_repetitions: bool = Global.current_quiz_allow_repetitions

	var path: String = _tmp_sheet("__test_quiz", {
		"e_fr_de": {"importance": {"default": 0.5}, "fr": ["chat"], "de": ["Katze"]},
		"e_fr_only": {"importance": {"default": 0.5}, "fr": ["chien"]},
		"e_de_only": {"importance": {"default": 0.5}, "de": ["Hund"]},
	})

	Global.current_lang_src = "fr"
	Global.current_lang_dst = "de"
	Global.current_quiz_allow_repetitions = false
	Global.quiz_selected_fiches = [path]
	Lib.init_quiz_variables()

	_eq(Global.quiz_all_elements.size(), 1, "only elements with both languages are kept")
	_check(Global.quiz_all_elements.has("__test_quiz:e_fr_de"), "element key is sheet:element")
	_eq(Global.quiz_nb_current_questions, 0, "question counter reset")
	_eq(Global.quiz_nb_answers, 0, "answer counter reset")

	_remove_sheet(path)
	Global.current_lang_src = old_src
	Global.current_lang_dst = old_dst
	Global.quiz_selected_fiches = old_selected
	Global.current_quiz_allow_repetitions = old_repetitions
	Lib.init_quiz_variables()


func _test_sheet_mastery() -> void:
	var path: String = _tmp_sheet("__test_mastery", {
		"e1": {"importance": {"default": 0.5}, "fr": ["un"], "de": ["eins"]},
		"e2": {"importance": {"default": 0.5}, "fr": ["deux"], "de": ["zwei"]},
	})

	var mastery: Dictionary = Lib.get_sheet_mastery(path, "fr", "de")
	_eq(int(mastery["total"]), 2, "mastery total")
	_approx(float(mastery["score"]), 0.0, "mastery score without data")
	_approx(float(mastery["coverage"]), 0.0, "mastery coverage without data")
	_check(not bool(mastery["has_data"]), "mastery has no data")

	Tracking.record_answer("__test_mastery", "e1", "fr", "de", "input", 1.0, 0)
	mastery = Lib.get_sheet_mastery(path, "fr", "de")
	_approx(float(mastery["score"]), 0.5, "mastery score with one perfect element")
	_approx(float(mastery["coverage"]), 0.5, "mastery coverage with one element")
	_check(bool(mastery["has_data"]), "mastery has data")

	Tracking.delete_sheet("__test_mastery")
	_remove_sheet(path)


# ---------------------------------------------------------------------------
# Course progress
# ---------------------------------------------------------------------------

func _test_course_progress() -> void:
	var lesson: String = "__test_lesson"
	var src: String = "xx"
	var dst: String = "yy"
	var subtopics: Array = [{"id": "s1", "exercises": [{"id": "e1"}]}]

	CourseProgress.delete_lesson(lesson, src, dst)

	CourseProgress.record_exercise(lesson, "s1", "e1", src, dst, 1.0, 100)
	var mastery: Dictionary = CourseProgress.get_lesson_mastery(lesson, src, dst, subtopics)
	_approx(float(mastery["score"]), 1.0, "lesson mastery after a perfect exercise")
	_approx(float(mastery["coverage"]), 1.0, "lesson coverage")
	_check(bool(mastery["has_data"]), "lesson has data")

	CourseProgress.rebuild_state(lesson, src, dst)
	mastery = CourseProgress.get_lesson_mastery(lesson, src, dst, subtopics)
	_approx(float(mastery["score"]), 1.0, "rebuilt lesson mastery")

	CourseProgress.delete_lesson(lesson, src, dst)
	mastery = CourseProgress.get_lesson_mastery(lesson, src, dst, subtopics)
	_approx(float(mastery["score"]), 0.0, "lesson mastery cleared")
	_check(not bool(mastery["has_data"]), "lesson data cleared")


# ---------------------------------------------------------------------------
# Quiz result screen
# ---------------------------------------------------------------------------

func _test_mcq_choice_order() -> void:
	var node: Control = EXERCISE_SESSION_SCENE.instantiate();
	add_child(node);
	#
	var orders: Dictionary = {};
	for _attempt in range(20):
		var indices: Array[int] = node._shuffled_indices(4);
		_eq(indices.size(), 4, "shuffled index count");
		var sorted_indices: Array[int] = indices.duplicate();
		sorted_indices.sort();
		_eq(sorted_indices, [0, 1, 2, 3], "shuffled indices are a permutation");
		orders[str(indices)] = true;
	_check(orders.size() > 1, "mcq choice order changes between builds");
	#
	var choices: Array = ["A", "B", "C", "D"];
	node.current_exercise = {"type": "mcq", "choices": choices, "answer": 2};
	node._clear_choices();
	node._build_choices();
	var displayed: Array[int] = node.displayed_choice_indices;
	var buttons: Array = node.get_node("%Choices").get_children();
	_eq(buttons.size(), choices.size(), "all mcq choices displayed");
	for i in range(buttons.size()):
		var original_index: int = displayed[i];
		_eq(buttons[i].text, str(choices[original_index]), "button text follows shuffled index");
		_approx(node._score_mcq(original_index), 1.0 if original_index == 2 else 0.0, "score uses original answer index");
	remove_child(node);
	node.free();


func _test_cloze_translation() -> void:
	var node: Control = EXERCISE_SESSION_SCENE.instantiate();
	add_child(node);
	#
	var cloze: Array[Dictionary] = [{
		"type": "cloze",
		"prompt": "Wir ___ morgen kommen.",
		"translation": "Nous viendrons demain.",
		"answer": ["werden"],
		"id": "test_cloze",
	}];
	node.exercises = cloze;
	node.current_index = 0;
	node._start_question();
	var label: Label = node.get_node("%TranslationLabel");
	_eq(label.text, "Nous viendrons demain.", "cloze translation displayed");
	_check(label.visible, "cloze translation visible");
	#
	cloze = [{
		"type": "cloze",
		"prompt": "Au revoir = ___.",
		"translation": "Au revoir = ___.",
		"answer": ["Auf Wiedersehen"],
		"id": "test_cloze_same",
	}];
	node.exercises = cloze;
	node._start_question();
	_check(not label.visible, "identical translation hidden");
	#
	cloze = [{
		"type": "cloze",
		"prompt": "Ich gebe ___ Mann das Buch.",
		"translation": "Je donne le livre à ___ homme.",
		"answer": ["dem"],
		"id": "test_cloze_incomplete",
	}];
	node.exercises = cloze;
	node._start_question();
	_check(not label.visible, "incomplete translation hidden");
	#
	cloze = [{
		"type": "mcq",
		"prompt": "Bonjour = ___",
		"choices": ["Hallo", "Tschüss"],
		"answer": 0,
		"id": "test_mcq",
	}];
	node.exercises = cloze;
	node._start_question();
	_check(not label.visible, "translation hidden for mcq");
	#
	remove_child(node);
	node.free();


func _test_course_view_state() -> void:
	var old_src: String = Global.current_lang_src;
	var old_dst: String = Global.current_lang_dst;
	var old_view: Dictionary = Global.course_view.duplicate(true);
	Global.current_lang_src = "fr";
	Global.current_lang_dst = "de";
	Global.course_view = {
		"mode": "explorer",
		"path": ["Grammaire"],
		"scroll": {"lesson": 12, "explorer": 34, "roadmap": 56},
	};
	#
	var node: Control = COURSE_SCENE.instantiate();
	add_child(node);
	_eq(node.current_mode, "explorer", "persisted explorer mode restored");
	_eq(node.current_path, PackedStringArray(["Grammaire"]), "persisted folder path restored");
	_eq(node.get_node("%OptCrtLessonMode").selected, 0, "explorer mode selected in option menu");
	#
	var listing: VBoxContainer = node.get_node("%Directories_Files_Listing");
	var first: Node = listing.get_child(0);
	_check(first is ButtonFile, "parent folder uses a file-like button");
	if first is ButtonFile:
		_eq(first.get_node("%Label").text, tr("Parent folder"), "parent folder label");
	#
	node._on_mode_selected(1);
	_eq(node.current_mode, "roadmap", "switch to roadmap mode");
	_eq(str(Global.course_view.get("mode", "")), "roadmap", "roadmap mode persisted");
	#
	node._on_mode_selected(0);
	_eq(node.current_mode, "explorer", "switch back to explorer mode");
	_eq(node.current_path, PackedStringArray(["Grammaire"]), "folder path kept after mode switch");
	#
	node._on_parent_folder_pressed();
	_eq(node.current_path.size(), 0, "parent folder button goes up one level");
	#
	node.current_file = "res://data/cours/fr_de/Grammaire/Bases/Genres.txt";
	node._show_lesson_view();
	_check(not node.get_node("%OptCrtLessonMode").visible, "mode menu hidden in lesson");
	_check(not node.get_node("%Path").visible, "path hidden in lesson");
	_check(not node.get_node("%HSeparator2").visible, "path separator hidden in lesson");
	node.current_file = "";
	node._show_current_mode();
	_check(node.get_node("%OptCrtLessonMode").visible, "mode menu visible outside lesson");
	_check(node.get_node("%Path").visible, "path visible outside lesson");
	_check(node.get_node("%HSeparator2").visible, "path separator visible outside lesson");
	#
	remove_child(node);
	node.free();
	Global.course_view = old_view;
	Global.current_lang_src = old_src;
	Global.current_lang_dst = old_dst;
	SettingsLib.save_settings();


func _test_quiz_result() -> void:
	var old_score: float = Global.quiz_score
	var old_answers: int = Global.quiz_nb_answers
	var old_locale: String = Global.ui_locale

	Global.ui_locale = "fr"
	TranslationServer.set_locale("fr")
	Global.quiz_score = 7.5
	Global.quiz_nb_answers = 10

	var node: Node = QUIZ_RESULT_SCENE.instantiate()
	add_child(node)
	var label: Label = node.get_node("%Label_Score")
	_check(label.text.contains("7.5") and label.text.contains("10"), "score / answers displayed")
	remove_child(node)
	node.free()

	Global.quiz_score = 0.0
	Global.quiz_nb_answers = 0
	node = QUIZ_RESULT_SCENE.instantiate()
	add_child(node)
	var comment: Label = node.get_node("%Label_Commentaire")
	_check(comment.text.contains("Aucune question"), "no-answer message displayed")
	remove_child(node)
	node.free()

	Global.quiz_score = old_score
	Global.quiz_nb_answers = old_answers
	Global.ui_locale = old_locale
	TranslationServer.set_locale(old_locale)


# ---------------------------------------------------------------------------
# Curriculum references
# ---------------------------------------------------------------------------

func _test_curriculum_paths() -> void:
	var curriculum: Dictionary = Lib.load_curriculum("fr", "de")
	var lessons: Array[Dictionary] = Lib.get_curriculum_lessons(curriculum)
	_check(lessons.size() > 0, "fr_de curriculum has lessons")
	for lesson in lessons:
		var course_rel: String = str(lesson.get("course", ""))
		var exercises_rel: String = str(lesson.get("exercises", ""))
		var course_path: String = "res://data/cours/fr_de/" + course_rel
		var exercises_path: String = "res://data/exercises/fr_de/" + exercises_rel
		_check(course_rel != "" and FileAccess.file_exists(course_path),
				"course file exists: " + course_rel)
		_check(exercises_rel != "" and FileAccess.file_exists(exercises_path),
				"exercise file exists: " + exercises_rel)
		var sheet_rel: String = str(lesson.get("sheet", ""))
		var sheet_path: String = "res://data/fiches/" + sheet_rel
		_check(sheet_rel != "" and FileAccess.file_exists(sheet_path),
				"lesson sheet exists: " + sheet_rel)


func _capture_attempted_sheets(paths: Array[String]) -> void:
	_captured_attempted_sheets.assign(paths);


func _test_lesson_sheets() -> void:
	var curriculum: Dictionary = Lib.load_curriculum("fr", "de")
	var lessons: Array[Dictionary] = Lib.get_curriculum_lessons(curriculum)
	for lesson in lessons:
		var sheet_path: String = CurriculumLib.get_lesson_sheet_path(lesson)
		_check(sheet_path != "" and FileAccess.file_exists(sheet_path),
				"sheet path resolves: " + str(lesson.get("id", "")))
		_check(Lib.charge_fiche(sheet_path), "sheet loads: " + sheet_path.get_file())
		var fiche: Dictionary = Global.loaded_fiches.get(sheet_path, {})
		_eq(fiche.get("schema"), 2, "sheet schema: " + sheet_path.get_file())
		_check("fr" in fiche.get("langs", []), "sheet declares fr: " + sheet_path.get_file())
		_check("de" in fiche.get("langs", []), "sheet declares de: " + sheet_path.get_file())
		var elements: Dictionary = fiche.get("elements", {})
		_check(elements.size() >= 8, "sheet has at least 8 elements: " + sheet_path.get_file())
		for element_id in elements.keys():
			var element: Dictionary = elements[element_id]
			_check(element.get("fr", []).size() > 0, "element has fr: " + element_id)
			_check(element.get("de", []).size() > 0, "element has de: " + element_id)


func _test_attempted_lesson_sheets() -> void:
	var old_src: String = Global.current_lang_src
	var old_dst: String = Global.current_lang_dst
	Global.current_lang_src = "fr"
	Global.current_lang_dst = "de"
	var scene: PackedScene = load("res://pages/menu_principal/Quiz/AjoutsFichesQuiz.tscn")
	var node: Control = scene.instantiate()
	add_child(node)
	_check(node.has_signal("on_attempted_lessons_selected"), "bulk selection signal")
	var button: Button = node.get_node("%Bt_SelectAttempted")
	_check(button is Button, "bulk selection button")
	_check(not CourseProgress.has_attempts("__missing_lesson__", "fr", "de"),
			"missing lesson has no attempts")

	var history_path: String = "user://tracking/courses/fr_de/history/__attempt_test__.jsonl"
	DirAccess.make_dir_recursive_absolute(history_path.get_base_dir())
	var file: FileAccess = FileAccess.open(history_path, FileAccess.WRITE)
	_check(file != null, "attempt history file opens")
	if file != null:
		file.store_line("{}")
		file.close()
		_check(CourseProgress.has_attempts("__attempt_test__", "fr", "de"),
				"lesson with history has attempts")
		var old_curriculum: Variant = CurriculumLib._curriculum_cache.get("fr_de", {});
		CurriculumLib._curriculum_cache["fr_de"] = {
			"units": [{
				"lessons": [{
					"id": "__attempt_test__",
					"sheet": "lesson_fr_de_l_genres.json",
				}],
			}],
		};
		_captured_attempted_sheets.clear();
		node.connect("on_attempted_lessons_selected", _capture_attempted_sheets);
		node._on_bt_select_attempted_pressed();
		_eq(_captured_attempted_sheets.size(), 1, "bulk selection emits one sheet");
		_eq(_captured_attempted_sheets[0], "res://data/fiches/lesson_fr_de_l_genres.json",
				"bulk selection sheet path");
		CurriculumLib._curriculum_cache["fr_de"] = old_curriculum;
		DirAccess.remove_absolute(history_path)
		_check(not CourseProgress.has_attempts("__attempt_test__", "fr", "de"),
				"removed history is not reported")

	remove_child(node)
	node.free()
	Global.current_lang_src = old_src
	Global.current_lang_dst = old_dst


# ---------------------------------------------------------------------------
# SettingsLib
# ---------------------------------------------------------------------------

func _test_settings_lib() -> void:
	var original_src: String = Global.current_lang_src
	var original_dst: String = Global.current_lang_dst
	var original_locale: String = Global.ui_locale
	var original_theme: String = Global.ui_theme

	_check(SettingsLib.check_setting("lang_src"), "lang_src is a valid setting")
	_check(not SettingsLib.check_setting("unknown_key"), "unknown key rejected")
	_check(not SettingsLib.check_setting("lang_src", "zz"), "invalid language rejected")
	_check(not SettingsLib.check_setting("ui_locale", "zz"), "invalid locale rejected")
	_check(SettingsLib.check_setting("ui_theme"), "ui_theme is a valid setting")
	_check(not SettingsLib.check_setting("ui_theme", "zz"), "invalid theme rejected")
	_eq(SettingsLib.get_setting("ui_theme"), Global.ui_theme, "get_setting ui_theme")
	_eq(SettingsLib.get_setting("lang_src"), Global.current_lang_src, "get_setting lang_src")
	_eq(SettingsLib.get_setting("ui_locale"), Global.ui_locale, "get_setting ui_locale")
	_eq(SettingsLib.get_src_lang(), Global.current_lang_src, "get_src_lang")
	_eq(SettingsLib.get_dst_lang(), Global.current_lang_dst, "get_dst_lang")
	_eq(SettingsLib.get_app_lang(), Global.ui_locale, "get_app_lang")

	var target_src: String = "de" if original_dst != "de" else "en"
	_check(SettingsLib.set_src_lang(target_src), "set_src_lang accepts a valid language")
	_eq(Global.current_lang_src, target_src, "src language updated")
	_check(not SettingsLib.set_src_lang(Global.current_lang_dst), "src cannot equal dst")
	_check(not SettingsLib.set_setting("lang_src", "zz"), "invalid set rejected")

	_check(SettingsLib.set_app_lang("en"), "set_app_lang accepts a supported locale")
	_eq(Global.ui_locale, "en", "app language updated")
	_check(TranslationServer.get_locale().begins_with("en"), "translation locale updated")
	_check(SettingsLib.set_ui_theme("dark"), "set_ui_theme accepts a supported theme")
	_eq(Global.ui_theme, "dark", "app theme updated")
	_check(get_tree().root.theme != null, "theme applied to root")
	var dark_theme: Theme = load(SettingsLib.THEME_PATHS["dark"])
	_check(get_tree().root.theme == dark_theme, "dark theme applied to root")
	_check(SettingsLib.set_ui_theme("light"), "theme can be switched back")

	var tmp_dir: String = "user://__settings_test/"
	DirAccess.make_dir_recursive_absolute(tmp_dir)
	var tmp_file: FileAccess = FileAccess.open(tmp_dir + "/probe.txt", FileAccess.WRITE)
	tmp_file.store_string("probe")
	tmp_file.close()
	SettingsLib._delete_dir_recursive(tmp_dir)
	_check(not DirAccess.dir_exists_absolute(tmp_dir), "recursive delete removes the directory")

	Global.current_lang_src = original_src
	Global.current_lang_dst = original_dst
	Global.ui_locale = original_locale
	Global.ui_theme = original_theme
	TranslationServer.set_locale(original_locale)
	SettingsLib.apply_ui_theme()
	Global.save_settings()


# ---------------------------------------------------------------------------
# Discussions
# ---------------------------------------------------------------------------

func _test_discussions() -> void:
	var discussions: Array[String] = Lib.get_discussions()
	_check(discussions.size() >= 4, "discussions listed")

	var path: String = ""
	for discussion_path in discussions:
		if discussion_path.ends_with("Se_presenter.json"):
			path = discussion_path
	_check(path != "", "Se_presenter discussion found")
	if path.is_empty():
		return

	_check(Lib.is_discussion_path(path), "discussion path detected")
	_check(Lib.charge_discussion(path), "discussion loaded")
	var langs: Array[String] = Lib.get_discussion_langs(path)
	_check("fr" in langs and "de" in langs, "discussion languages")
	_check(not Lib.get_discussion_nom(path).is_empty(), "discussion name")
	_check(Lib.get_discussion_discussions(path, "fr").size() > 0, "discussion lines")
	_check(path in Lib.get_discussions_availables_for_theses_langs(), "discussion available for current pair")
	var label: String = Lib.get_quiz_source_label(path)
	_check(label.contains(Lib.get_discussion_nom(path)), "discussion quiz label")


# ---------------------------------------------------------------------------
# Theme variations
# ---------------------------------------------------------------------------

const THEME_PATHS: Array[String] = [
	"res://res/AppTheme.tres",
	"res://res/DarkAppTheme.tres",
]
const THEME_VARIATIONS: Array[Array] = [
	["CardButton", "Button", "normal"],
	["WhiteCard", "Panel", "panel"],
	["WordChip", "PanelContainer", "panel"],
	["PurpleCard", "PanelContainer", "panel"],
	["PurpleCardPanel", "Panel", "panel"],
	["ListRow", "PanelContainer", "panel"],
	["DiscussionBubble", "PanelContainer", "panel"],
	["CoursePanel", "Panel", "panel"],
	["PopupCard", "Panel", "panel"],
	["SelectionPanel", "PanelContainer", "panel"],
]

func _test_theme_variations() -> void:
	for theme_path in THEME_PATHS:
		var theme: Theme = load(theme_path)
		_check(theme != null, "theme loads: " + theme_path)
		if theme == null:
			continue
		if theme_path.ends_with("DarkAppTheme.tres"):
			var panel_style: StyleBoxFlat = theme.get_stylebox("panel", "Panel") as StyleBoxFlat
			_check(panel_style != null and panel_style.bg_color.v < 0.2, "dark theme background")
			var button_style: StyleBoxFlat = theme.get_stylebox("normal", "Button") as StyleBoxFlat
			_check(button_style != null and button_style.bg_color.v < 0.4, "dark theme button")
			_check(theme.get_color("font_color", "Label").v > 0.8, "dark theme text")
		for entry in THEME_VARIATIONS:
			var variation: String = entry[0]
			var base: String = entry[1]
			var item: String = entry[2]
			_eq(theme.get_type_variation_base(variation), base, variation + " base type")
			var node: Control = ClassDB.instantiate(base)
			node.theme = theme
			node.theme_type_variation = variation
			_check(node.get_theme_stylebox(item) != null, variation + " style: " + item)
			node.free()


# ---------------------------------------------------------------------------
# User data backup
# ---------------------------------------------------------------------------

func _test_backup_lib() -> void:
	var root_src: String = "user://__backup_src/";
	var root_dst: String = "user://__backup_dst/";
	var zip_path: String = "user://__backup_test.zip";
	SettingsLib._delete_dir_recursive(root_src);
	SettingsLib._delete_dir_recursive(root_dst);
	if FileAccess.file_exists(zip_path):
		DirAccess.remove_absolute(zip_path);

	DirAccess.make_dir_recursive_absolute(root_src + "custom_fiches");
	DirAccess.make_dir_recursive_absolute(root_src + "tracking/history");
	_write_text(root_src + "settings.json", "{\"lang_src\":\"fr\"}");
	_write_text(root_src + "custom_fiches/test.json", "{\"schema\":2}");
	_write_text(root_src + "tracking/config.json", "{\"x\":1}");
	_write_text(root_src + "tracking/history/test.jsonl", "line" + String.chr(10));

	var export_result: Dictionary = BackupLib.export_user_data(zip_path, root_src);
	_check(bool(export_result.get("ok", false)), "backup export succeeds");

	var reader: ZIPReader = ZIPReader.new();
	_eq(reader.open(zip_path), OK, "backup zip opens");
	var files: PackedStringArray = reader.get_files();
	_check("NaLangBackup/manifest.json" in files, "backup manifest present");
	_check("NaLangBackup/settings.json" in files, "backup settings present");
	_check("NaLangBackup/custom_fiches/test.json" in files, "backup custom fiche present");
	_check("NaLangBackup/tracking/history/test.jsonl" in files, "backup tracking present");
	var manifest: Variant = JSON.parse_string(
		reader.read_file("NaLangBackup/manifest.json").get_string_from_utf8()
	);
	_check(typeof(manifest) == TYPE_DICTIONARY, "backup manifest is JSON");
	if typeof(manifest) == TYPE_DICTIONARY:
		_eq(str(manifest.get("app", "")), "NaLang", "backup app name");
	reader.close();

	var import_result: Dictionary = BackupLib.import_user_data(zip_path, root_dst, false);
	_check(bool(import_result.get("ok", false)), "backup import succeeds");
	_eq(
		FileAccess.get_file_as_string(root_dst + "settings.json"),
		"{\"lang_src\":\"fr\"}",
		"imported settings"
	);
	_check(FileAccess.file_exists(root_dst + "custom_fiches/test.json"), "imported custom fiche");
	_check(FileAccess.file_exists(root_dst + "tracking/history/test.jsonl"), "imported tracking");

	SettingsLib._delete_dir_recursive(root_src);
	SettingsLib._delete_dir_recursive(root_dst);
	if FileAccess.file_exists(zip_path):
		DirAccess.remove_absolute(zip_path);


func _write_text(path: String, text: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE);
	file.store_string(text);
	file.close();


# ---------------------------------------------------------------------------
# Settings page wiring
# ---------------------------------------------------------------------------

func _test_settings_page() -> void:
	var node: Control = SETTINGS_SCENE.instantiate();
	add_child(node);
	var locale_selector: OptionButton = node.get_node("%OptUiLocale");
	var theme_selector: OptionButton = node.get_node("%OptTheme");
	_eq(locale_selector.item_count, 7, "settings page locale count");
	_eq(theme_selector.item_count, 2, "settings page theme count");
	_check(node.get_node("%Bt_Reset") is Button, "settings page reset button");
	_check(node.get_node("%Bt_Export") is Button, "settings page export button");
	_check(node.get_node("%Bt_Import") is Button, "settings page import button");
	_check(node.get_node("%Bt_Privacy") is Button, "settings page privacy button");
	_check(node.get_node("%ConfirmReset") is ConfirmationDialog, "settings page reset confirmation");
	_check(node.get_node("%ConfirmImport") is ConfirmationDialog, "settings page import confirmation");

	var zip_path: String = "user://__settings_export_test.zip";
	if FileAccess.file_exists(zip_path):
		DirAccess.remove_absolute(zip_path);
	node._on_export_file_selected(zip_path);
	_check(FileAccess.file_exists(zip_path), "settings page export writes a zip");
	_check(
		node.get_node("%StatusLabel").text == tr("Backup created."),
		"settings page export status"
	);
	node._on_import_file_selected(zip_path);
	_eq(node._pending_import_path, zip_path, "settings page import path selected");
	if FileAccess.file_exists(zip_path):
		DirAccess.remove_absolute(zip_path);

	remove_child(node);
	node.free();


# ---------------------------------------------------------------------------
# Static UI translations
# ---------------------------------------------------------------------------

func _test_license_page() -> void:
	var node: Control = LICENSE_SCENE.instantiate()
	add_child(node)
	var text: RichTextLabel = node.get_node("%LicenseText")
	_check(text.text.contains("NaLang — MIT License"), "license page shows MIT license")
	_check(text.text.contains("CC BY-SA 4.0"), "license page shows WikDict license")
	_check(text.text.contains("CC BY 4.0"), "license page shows Leipzig license")
	remove_child(node)
	node.free()


func _test_static_translations() -> void:
	var original_locale: String = TranslationServer.get_locale();
	TranslationServer.set_locale("en");
	var node: Control = MAIN_MENU_SCENE.instantiate();
	add_child(node);
	Global.translate_ui(node);
	var labels: Dictionary = {
		"CenterContainer/VBoxContainer/GridContainer/Bt_NotionsImportantes/MarginContainer/HBoxContainer/Label": "Lessons",
		"CenterContainer/VBoxContainer/GridContainer/Bt_MoreDataAndTools/MarginContainer/HBoxContainer/Label":
			"More Data & Tools",
		"CenterContainer/VBoxContainer/GridContainer/Bt_FichesCustoms/MarginContainer/HBoxContainer/Label": "Sheets",
		"CenterContainer/VBoxContainer/HBoxContainer/Bt_Parametres/MarginContainer/VBoxContainer/Label":
			"Settings",
		"CenterContainer/VBoxContainer/HBoxContainer/Bt_Quitter/MarginContainer/VBoxContainer/Label":
			"Quit",
	}
	for path in labels.keys():
		var label: Label = node.get_node(path);
		_eq(label.text, labels[path], "main menu translation: " + path.get_file());
	var change_label: Label = node.get_node(
		"CenterContainer/VBoxContainer/VBoxContainer2/HBoxContainer2/CenterContainer/"
		+ "Bt_Change_Lang/MarginContainer/VBoxContainer/Label"
	);
	_eq(change_label.text, "Change", "main menu change translation");
	var tagline: RichTextLabel = node.get_node("CenterContainer/VBoxContainer/RichTextLabel");
	_eq(tagline.text, "Learn new languages more easily!", "main menu tagline translation");
	remove_child(node);
	node.free();
	TranslationServer.set_locale(original_locale);


# ---------------------------------------------------------------------------
# Domain modules
# ---------------------------------------------------------------------------

func _test_mastery_rules() -> void:
	var green: float = Lib.get_green_threshold();
	var orange: float = Lib.get_orange_threshold();
	_check(green >= orange, "green threshold is above orange threshold");
	_check(Lib.is_mastered(green, true), "score at green threshold is mastered");
	_check(not Lib.is_mastered(green, false), "unattempted score is not mastered");
	#
	var curriculum: Dictionary = Lib.load_curriculum("fr", "de");
	var lessons: Array[Dictionary] = Lib.get_curriculum_lessons(curriculum);
	_check(not lessons.is_empty(), "curriculum has lessons for mastery");
	if not lessons.is_empty():
		var mastery: Dictionary = Lib.get_curriculum_lesson_mastery(lessons[0], "fr", "de");
		_check(mastery.has("score"), "lesson mastery exposes score");
		_check(mastery.has("coverage"), "lesson mastery exposes coverage");
		_check(mastery.has("has_data"), "lesson mastery exposes has_data");


func _test_exercise_module() -> void:
	var curriculum: Dictionary = Lib.load_curriculum("fr", "de");
	var lessons: Array[Dictionary] = Lib.get_curriculum_lessons(curriculum);
	var exercises: Array[Dictionary] = [];
	for lesson in lessons:
		exercises = ExerciseLib.load_exercises(str(lesson.get("id", "")), "fr", "de");
		if not exercises.is_empty():
			break;
	_check(not exercises.is_empty(), "exercise module loads a real lesson");
	if not exercises.is_empty():
		_check(exercises[0].has("_subtopic_id"), "loaded exercise keeps subtopic id");
		_check(exercises[0].has("_subtopic_title"), "loaded exercise keeps subtopic title");
	#
	var mcq: Dictionary = {"type": "mcq", "choices": ["A", "B"], "answer": 1};
	_approx(ExerciseLib.score_mcq(mcq, 1), 1.0, "correct mcq index scores 1");
	_approx(ExerciseLib.score_mcq(mcq, 0), 0.0, "wrong mcq index scores 0");
	_eq(ExerciseLib.correct_answer_text(mcq), "B", "mcq correct answer text");
	#
	var typed: Dictionary = {"type": "typing", "answer": ["Hallo", "Guten Tag"]};
	_approx(ExerciseLib.score_text(typed, "hallo"), 1.0, "typing score matches solution");
	_approx(
		ExerciseLib.average_score([1.0, 0.5, 0.0]),
		0.5,
		"exercise average score"
	);
	_eq(ExerciseLib.average_score([]), 0.0, "empty exercise average is zero");
	#
	var indices: Array[int] = ExerciseLib.shuffled_indices(4);
	var sorted_indices: Array[int] = indices.duplicate();
	sorted_indices.sort();
	_eq(sorted_indices, [0, 1, 2, 3], "shuffled indices remain a permutation");


func _test_quiz_module() -> void:
	var old_src: String = Global.current_lang_src;
	var old_dst: String = Global.current_lang_dst;
	var old_score: float = Global.quiz_score;
	var old_answers: int = Global.quiz_nb_answers;
	var old_tot: int = Global.quiz_tot_questions;
	var old_current_questions: int = Global.quiz_nb_current_questions;
	var old_sens: int = Global.quiz_sens;
	var old_question_sens: int = Global.current_quiz_question_sens;
	var old_element: String = Global.current_quiz_element;
	var old_all_elements: Dictionary = Global.quiz_all_elements;
	var old_refs: Dictionary = Global.quiz_all_element_refs;
	var old_availables: Array[String] = Global.current_quiz_availables_elements;
	var old_allow_repetitions: bool = Global.current_quiz_allow_repetitions;
	var old_done: Dictionary = Global.current_quiz_done_elements;
	#
	Global.current_lang_src = "fr";
	Global.current_lang_dst = "de";
	var element: Dictionary = {"fr": ["bonjour"], "de": ["hallo", "guten tag"]};
	_approx(
		QuizLib.score_input_answer("hallo", element, true),
		1.0,
		"quiz input score asks src -> dst"
	);
	_approx(
		QuizLib.score_input_answer("bonjour", element, false),
		1.0,
		"quiz input score asks dst -> src"
	);
	#
	Global.quiz_nb_answers = 0;
	Global.quiz_score = 0.0;
	_eq(
		QuizLib.get_quiz_result_comment_key(),
		"No question was answered.",
		"quiz result no answer key"
	);
	Global.quiz_nb_answers = 10;
	Global.quiz_score = 10.0;
	_eq(QuizLib.get_quiz_result_comment_key(), "Perfect score, well done!", "quiz perfect key");
	Global.quiz_score = 8.0;
	_eq(
		QuizLib.get_quiz_result_comment_key(),
		"Almost perfect, just a little more effort!",
		"quiz almost perfect key"
	);
	Global.quiz_score = 5.0;
	_eq(
		QuizLib.get_quiz_result_comment_key(),
		"More than half, keep going!",
		"quiz half key"
	);
	Global.quiz_score = 2.0;
	_eq(
		QuizLib.get_quiz_result_comment_key(),
		"Very bad score, you need to start practicing!",
		"quiz low key"
	);
	#
	Global.quiz_score = 0.0;
	Global.quiz_nb_answers = 0;
	Global.current_quiz_element = "__test_key";
	Global.current_quiz_done_elements = {};
	Global.quiz_all_element_refs = {};
	QuizLib.submit_quiz_answer(0.5, "cards");
	_approx(Global.quiz_score, 0.5, "submit updates quiz score");
	_eq(
		float(Global.current_quiz_done_elements.get("__test_key", 0.0)),
		0.5,
		"submit stores current quiz element score"
	);
	#
	Global.quiz_tot_questions = 1;
	Global.quiz_nb_current_questions = 0;
	Global.quiz_sens = Global.QUIZ_SENS_BOTH;
	Global.quiz_all_elements = {"__test_key": element};
	Global.quiz_all_element_refs = {};
	Global.current_quiz_allow_repetitions = false;
	Global.current_quiz_availables_elements = ["__test_key"];
	_check(QuizLib.start_quiz_turn(), "start_quiz_turn selects an element");
	_eq(Global.quiz_nb_current_questions, 1, "start_quiz_turn increments question count");
	_eq(Global.current_quiz_element, "__test_key", "start_quiz_turn stores element key");
	_check(not QuizLib.start_quiz_turn(), "start_quiz_turn stops at question limit");
	#
	Global.current_lang_src = old_src;
	Global.current_lang_dst = old_dst;
	Global.quiz_score = old_score;
	Global.quiz_nb_answers = old_answers;
	Global.quiz_tot_questions = old_tot;
	Global.quiz_nb_current_questions = old_current_questions;
	Global.quiz_sens = old_sens;
	Global.current_quiz_question_sens = old_question_sens;
	Global.current_quiz_element = old_element;
	Global.quiz_all_elements = old_all_elements;
	Global.quiz_all_element_refs = old_refs;
	Global.current_quiz_availables_elements = old_availables;
	Global.current_quiz_allow_repetitions = old_allow_repetitions;
	Global.current_quiz_done_elements = old_done;


func _test_sheet_builder() -> void:
	var raw: Dictionary = {
		"e1": {"fr": ["bonjour"], "de": [], "importance": {}},
		"e2": {"fr": [], "de": []},
		"e3": {"de": ["hallo"]},
	};
	var original_langs: Array[String] = ["fr"];
	var original_names: Dictionary = {};
	var result: Dictionary = FicheLib.build_sheet_data(
		"Ma fiche",
		raw,
		original_langs,
		original_names,
		"",
		"",
		"",
		"fr",
		"de"
	);
	_check(bool(result.get("ok", false)), "sheet builder accepts valid rows");
	var data: Dictionary = result.get("data", {});
	var elements: Dictionary = data.get("elements", {});
	_check(elements.has("e1"), "sheet builder keeps non-empty row");
	_check(not elements.has("e2"), "sheet builder drops empty row");
	_check(elements.has("e3"), "sheet builder keeps destination-only row");
	if elements.has("e1"):
		var e1: Dictionary = elements["e1"];
		_check(not e1.has("de"), "sheet builder removes empty language");
		_check(e1.has("importance"), "sheet builder adds importance");
	var langs: Array = data.get("langs", []);
	_check("fr" in langs and "de" in langs, "sheet builder includes displayed languages");
	var names: Dictionary = data.get("name", {});
	_check(str(names.get("fr", "")) == "Ma fiche", "sheet builder names fr");
	_check(str(names.get("de", "")) == "Ma fiche", "sheet builder names de");
	_check(str(result.get("path", "")).begins_with(Global.dir_custom_fiches), "new sheet path is custom");
	#
	var existing_names: Dictionary = {"fr": "Titre fr", "de": "Titel de"};
	var existing: Dictionary = FicheLib.build_sheet_data(
		"Nouveau",
		{"e1": {"fr": ["bonjour"], "de": ["hallo"]}},
		original_langs,
		existing_names,
		"res://custom/test.json",
		"sheet_1",
		"fr",
		"fr",
		"de"
	);
	_check(bool(existing.get("ok", false)), "sheet builder updates existing sheet");
	var existing_data: Dictionary = existing.get("data", {});
	_eq(str(existing.get("path", "")), "res://custom/test.json", "existing sheet path kept");
	_eq(str(existing_data.get("id", "")), "sheet_1", "existing sheet id kept");
	var updated_names: Dictionary = existing_data.get("name", {});
	_eq(str(updated_names.get("fr", "")), "Nouveau", "existing title language updated");
	_eq(str(updated_names.get("de", "")), "Titel de", "other title language preserved");
	#
	var no_title: Dictionary = FicheLib.build_sheet_data(
		"", raw, original_langs, original_names, "", "", "", "fr", "de"
	);
	_check(not bool(no_title.get("ok", true)), "sheet builder rejects empty title");
	_eq(
		str(no_title.get("error_key", "")),
		"The sheet name is required.",
		"sheet builder title error key"
	);
	var no_words: Dictionary = FicheLib.build_sheet_data(
		"Vide",
		{"e1": {"fr": [], "de": []}},
		original_langs,
		original_names,
		"",
		"",
		"",
		"fr",
		"de"
	);
	_check(not bool(no_words.get("ok", true)), "sheet builder rejects empty sheet");
	_eq(
		str(no_words.get("error_key", "")),
		"Add at least one word.",
		"sheet builder empty error key"
	);
