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
const QUIZ_ECRIRE_SCENE: PackedScene = preload(
	"res://pages/menu_principal/Quiz/Quiz_ecrire.tscn"
)
const QUIZ_CARTES_SCENE: PackedScene = preload(
	"res://pages/menu_principal/Quiz/Quiz_cartes.tscn"
)
const PREPARE_QUIZ_SCENE: PackedScene = preload(
	"res://pages/menu_principal/Quiz/PrepareQuiz.tscn"
)
const SETTINGS_SCENE: PackedScene = preload("res://pages/menu_principal/Parametres/MainSettings.tscn")
const DEV_SETTINGS_SCENE: PackedScene = preload(
	"res://pages/menu_principal/Parametres/DeveloperSettings.tscn"
)
const MAIN_MENU_SCENE: PackedScene = preload("res://pages/menu_principal/MainMenu.tscn")
const EXERCISE_SESSION_SCENE: PackedScene = preload("res://pages/menu_principal/Exercices/ExerciceSession.tscn")
const COURSE_SCENE: PackedScene = preload("res://pages/menu_principal/NotionsImportantes/Cours.tscn")
const FICHE_SCENE: PackedScene = preload("res://pages/menu_principal/FichesCustom/Fiche.tscn")
const LICENSE_SCENE: PackedScene = preload("res://pages/menu_principal/Parametres/LicensePage.tscn")
const STATS_SCENE: PackedScene = preload(
	"res://pages/menu_principal/Statistiques/Stats.tscn"
)
const STATS_CARD_SCENE: PackedScene = preload(
	"res://pages/menu_principal/Statistiques/StatsCard.tscn"
)
const STATS_WORD_ROW_SCENE: PackedScene = preload(
	"res://pages/menu_principal/Statistiques/StatsWordRow.tscn"
)
const STATS_CURVE_SCENE: PackedScene = preload(
	"res://pages/menu_principal/Statistiques/StatsCurve.tscn"
)
const PROGRESSION_SCENE: PackedScene = preload(
	"res://pages/menu_principal/Progression/Progression.tscn"
)
const AssessmentLibScript = preload("res://global/modules/AssessmentLib.gd")
const LessonPlanLibScript = preload("res://global/modules/LessonPlanLib.gd")


func _ready() -> void:
	_run("traite_txt", _test_traite_txt)
	_run("levenshtein", _test_levenshtein)
	_run("uuid / sheet id", _test_uuid_and_sheet_id)
	_run("load_file", _test_load_file)
	_run("fiche accessors", _test_fiche_accessors)
	_run("recursive fiche discovery", _test_recursive_fiche_discovery)
	_run("dictionary sheets", _test_dictionary_sheets)
	_run("sheet search", _test_sheet_search)
	_run("sheet pagination", _test_sheet_pagination)
	_run("sheet difficulty and sorting", _test_sheet_difficulty_and_sorting)
	_run("level assessment module", _test_level_assessment)
	_run("lesson plan difficulty and caps", _test_lesson_plan_module)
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
	_run("quiz: status hud", _test_quiz_status_hud)
	_run("quiz: question difficulty", _test_quiz_question_difficulty_label)
	_run("quiz: confusion module", _test_quiz_confusion_module)
	_run("quiz: confusion message", _test_quiz_confusion_message)
	_run("quiz: settings persistence", _test_quiz_settings_persistence)
	_run("quiz: keyboard flow", _test_quiz_keyboard_flow)
	_run("quiz: cap warning does not block", _test_quiz_cap_warning)
	_run("quiz: repeat training and first-time notice", _test_quiz_repeat_training)
	_run("sheet builder module", _test_sheet_builder)
	_run("course progress", _test_course_progress)
	_run("mcq choice order", _test_mcq_choice_order)
	_run("exercise keyboard flow", _test_exercise_keyboard_flow)
	_run("cloze translation", _test_cloze_translation)
	_run("course view state", _test_course_view_state)
	_run("lesson quick quiz button", _test_lesson_quick_quiz_button)
	_run("curriculum paths", _test_curriculum_paths)
	_run("lesson sheets", _test_lesson_sheets)
	_run("attempted lesson sheets", _test_attempted_lesson_sheets)
	_run("lesson sheet validation", _test_lesson_sheet_validation)
	_run("discussions", _test_discussions)
	_run("quiz result display", _test_quiz_result)
	_run("lesson validation result screen", _test_lesson_validation_result_screen)
	_run("settings lib", _test_settings_lib)
	_run("theme variations", _test_theme_variations)
	_run("font fallbacks", _test_font_fallbacks)
	_run("backup export/import", _test_backup_lib)
	_run("settings page", _test_settings_page)
	_run("settings: developer mode and page", _test_developer_settings)
	_run("license page", _test_license_page)
	_run("static translations", _test_static_translations)
	_run("stats: history and states", _test_stats_history_and_states)
	_run("stats: filters", _test_stats_filters)
	_run("stats: aggregation", _test_stats_aggregation)
	_run("stats: lesson and exercise stats", _test_lesson_stats)
	_run("stats: page and templates", _test_stats_page_and_templates)
	_run("progression: data", _test_progression_data)
	_run("progression: views and review", _test_progression_views_and_review)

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
		printerr("  → %s: %s" % [_current, message])


func _eq(actual: Variant, expected: Variant, message: String) -> void:
	_check(actual == expected, "%s (got %s, expected %s)" % [message, actual, expected])


func _approx(actual: float, expected: float, message: String) -> void:
	_check(absf(actual - expected) < 0.0001, "%s (got %f, expected %f)" % [message, actual, expected])


func _tmp_sheet(sheet_id: String, elements: Dictionary) -> String:
	return _tmp_sheet_with_langs(sheet_id, ["fr", "de"], elements)


func _tmp_sheet_with_langs(
	sheet_id: String,
	langs: Array,
	elements: Dictionary
) -> String:
	var path: String = Global.dir_custom_fiches + sheet_id + ".json"
	var data: Dictionary = {
		"schema": 2,
		"id": sheet_id,
		"name": {"fr": sheet_id},
		"langs": langs,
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


func _test_recursive_fiche_discovery() -> void:
	var old_src: String = Global.current_lang_src;
	var old_dst: String = Global.current_lang_dst;
	var nested_root: String = Global.dir_custom_fiches + "__nested_discovery/";
	var nested_path: String = nested_root + "sub/nested_sheet.json";
	var flat_path: String = Global.dir_custom_fiches + "nested_sheet.json";
	var saved: int = Lib.save_json_file(nested_path, {
		"schema": 2,
		"id": "__nested_discovery",
		"name": {"fr": "Nested"},
		"langs": ["fr", "de"],
		"elements": {
			"e1": {"fr": ["chat"], "de": ["Katze"]},
		},
	});
	_eq(saved, OK, "nested sheet saved");
	FicheLib.refresh_fiche_index();
	Lib.forget_fiche(flat_path);
	#
	var all: Array[String] = Lib.get_fiches();
	_check(flat_path in all, "recursive discovery exposes nested sheet with flat path");
	_check(
		FicheLib.resolve_fiche_path(flat_path) == nested_path,
		"flat fiche path resolves to nested real path"
	);
	_check(
		FicheLib.to_flat_fiche_path(nested_path) == flat_path,
		"nested real path maps back to flat path"
	);
	Global.current_lang_src = "fr";
	Global.current_lang_dst = "de";
	var available: Array[String] = Lib.get_fiches_availables_for_theses_langs();
	_check(flat_path in available, "nested sheet available through flat path");
	_check(Lib.charge_fiche(flat_path), "nested sheet loads through flat path");
	_eq(Lib.get_fiche_id(flat_path), "__nested_discovery", "nested sheet id");
	_check(Lib.is_custom_fiche(flat_path), "nested sheet is custom");
	_check(Lib.delete_custom_fiche(flat_path), "nested custom sheet deletes");
	_check(not FileAccess.file_exists(nested_path), "nested custom file removed");
	SettingsLib._delete_dir_recursive(nested_root);
	FicheLib.refresh_fiche_index();
	Global.current_lang_src = old_src;
	Global.current_lang_dst = old_dst;


func _test_dictionary_sheets() -> void:
	var paths: Array[String] = []
	for pair in ["en_fr", "fr_en", "fr_de", "de_fr"]:
		for chunk in range(1, 11):
			var path: String = "res://data/fiches/dictionary_%s_%02d.json" % [pair, chunk]
			var real_path: String = FicheLib.resolve_fiche_path(path)
			_check(FileAccess.file_exists(real_path), "dictionary sheet exists: " + path.get_file())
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


func _test_lesson_plan_module() -> void:
	var lessons: Array = [
		{"id": "a", "title": "Lesson A", "course": "A.txt", "difficulty": 4},
		{"id": "b", "title": "Lesson B", "course": "B.txt", "difficulty": 31},
		{"id": "c", "title": "Lesson C", "course": "C.txt", "difficulty": 50},
	]
	_eq(LessonPlanLibScript.get_lesson_difficulty(lessons[1]), 31, "lesson difficulty read")
	var unknown_lessons: Array = lessons.duplicate();
	unknown_lessons.append({
		"id": "u", "title": "Lesson U", "course": "U.txt", "difficulty": "unknown"
	});
	_eq(
		LessonPlanLibScript.get_lesson_difficulty(unknown_lessons[3]),
		-1,
		"unknown lesson difficulty is ignored"
	);
	var with_unknown: Dictionary = LessonPlanLibScript.evaluate_lessons(
		"fr", "de", 10.0, unknown_lessons, {}
	);
	_eq(
		with_unknown.get("unmastered", []).size(),
		3,
		"unknown difficulty lesson is excluded from progression entries"
	);
	_eq(
		str(with_unknown.get("cap_lesson_id", "")),
		"a",
		"unknown difficulty lesson does not become the cap"
	);
	var capped: Dictionary = LessonPlanLibScript.evaluate_lessons(
		"fr", "de", 10.0, lessons, {}
	)
	_check(bool(capped.get("capped", false)), "unmastered lesson caps progression")
	_eq(str(capped.get("cap_lesson_id", "")), "a", "lowest unmastered lesson is the cap")
	_approx(float(capped.get("effective_score", -1.0)), 4.0, "capped effective score")
	var cleared: Dictionary = LessonPlanLibScript.evaluate_lessons(
		"fr", "de", 10.0, lessons, {"a": true}
	)
	_check(not bool(cleared.get("capped", false)), "mastering cap lesson lifts the immediate cap")
	_approx(float(cleared.get("effective_score", -1.0)), 10.0, "effective score follows raw score")
	var near: Dictionary = LessonPlanLibScript.get_lesson_suggestion(
		"fr",
		"de",
		8.0,
		LessonPlanLibScript.evaluate_lessons("fr", "de", 26.0, lessons, {"a": true})
	)
	_eq(str(near.get("lesson_id", "")), "b", "close non-mastered lesson is suggested")
	var ever_only: Dictionary = LessonPlanLibScript.evaluate_lessons(
		"fr", "de", 10.0, lessons, {}, {"a": true}
	)
	_check(
		not bool(ever_only.get("capped", false)),
		"lesson mastered once does not cap after mastery loss"
	)
	_eq(
		str(ever_only.get("cap_lesson_id", "")),
		"b",
		"next never-mastered lesson becomes the cap"
	)
	_approx(
		float(ever_only.get("effective_score", -1.0)),
		10.0,
		"lost mastery does not lower effective score"
	)
	var ever_cap: Dictionary = LessonPlanLibScript.evaluate_lessons(
		"fr", "de", 40.0, lessons, {}, {"a": true}
	)
	_check(bool(ever_cap.get("capped", false)), "never-mastered higher lesson still caps")
	_eq(str(ever_cap.get("cap_lesson_id", "")), "b", "cap skips previously mastered lesson")
	_approx(float(ever_cap.get("effective_score", -1.0)), 31.0, "cap uses next lesson difficulty")
	var far: Dictionary = LessonPlanLibScript.get_lesson_suggestion(
		"fr", "de", 8.0, cleared
	)
	_check(far.is_empty(), "no suggestion when next lesson is too far")
	#
	var button_scene: PackedScene = load(
		"res://pages/menu_principal/NotionsImportantes/ButtonFile.tscn"
	) as PackedScene;
	var button: ButtonFile = button_scene.instantiate() as ButtonFile;
	add_child(button);
	button.set_difficulty(42);
	var button_label: Label = button.get_node("%DifficultyLabel") as Label;
	_check(button_label.visible, "lesson button displays difficulty label");
	_eq(
		button_label.text,
		TranslationServer.translate("Difficulty: %d") % 42,
		"lesson button displays numeric difficulty"
	);
	button.set_difficulty(-1);
	_check(not button_label.visible, "lesson button hides missing difficulty");
	remove_child(button);
	button.free();
	#
	var row_scene: PackedScene = load(
		"res://pages/menu_principal/NotionsImportantes/RoadmapLessonRow.tscn"
	) as PackedScene;
	var row: RoadmapLessonRow = row_scene.instantiate() as RoadmapLessonRow;
	add_child(row);
	row.setup(
		"res://data/cours/fr_de/Test.txt",
		"Test lesson",
		{},
		"Not practiced yet",
		"Coverage: 0 %",
		"",
		57
	);
	var button_file: ButtonFile = row.get_node("%ButtonFile") as ButtonFile;
	_eq(
		(button_file.get_node("%DifficultyLabel") as Label).text,
		TranslationServer.translate("Difficulty: %d") % 57,
		"roadmap lesson row forwards difficulty to button"
	);
	remove_child(row);
	row.free();
	#
	var src: String = Global.current_lang_src;
	var dst: String = Global.current_lang_dst;
	var curriculum: Dictionary = Lib.load_curriculum(src, dst);
	var course_lessons: Array[Dictionary] = Lib.get_curriculum_lessons(curriculum);
	if not course_lessons.is_empty():
		var lesson: Dictionary = course_lessons[0];
		var old_return_path: String = Global.course_return_path;
		var old_view: Variant = Global.course_view;
		var old_exercise_lesson: String = Global.exercise_lesson_id;
		var old_exercise_course: String = Global.exercise_course_path;
		var old_exercise_title: String = Global.exercise_title;
		Global.course_return_path = LessonPlanLibScript.get_lesson_course_path(lesson, src, dst);
		var course_page: Control = COURSE_SCENE.instantiate();
		add_child(course_page);
		var page_label: Label = course_page.get_node("%LessonDifficultyLabel") as Label;
		_check(page_label.visible, "lesson page displays difficulty label");
		_eq(
			page_label.text,
			TranslationServer.translate("Difficulty: %d")
				% LessonPlanLibScript.get_lesson_difficulty(lesson),
			"lesson page displays lesson difficulty"
		);
		remove_child(course_page);
		course_page.free();
		Global.course_return_path = old_return_path;
		Global.course_view = old_view;
		Global.exercise_lesson_id = old_exercise_lesson;
		Global.exercise_course_path = old_exercise_course;
		Global.exercise_title = old_exercise_title;


func _test_level_assessment() -> void:
	var old_src: String = Global.current_lang_src;
	var old_dst: String = Global.current_lang_dst;
	Global.current_lang_src = "fr";
	Global.current_lang_dst = "de";
	var old_profile_exists: bool = FileAccess.file_exists(AssessmentLibScript.PROFILE_PATH)
	var old_profile: String = (
		FileAccess.get_file_as_string(AssessmentLibScript.PROFILE_PATH)
		if old_profile_exists else ""
	)
	var old_history_exists: bool = FileAccess.file_exists(AssessmentLibScript.HISTORY_PATH)
	var old_history: String = (
		FileAccess.get_file_as_string(AssessmentLibScript.HISTORY_PATH)
		if old_history_exists else ""
	)
	var old_level_history_exists: bool = FileAccess.file_exists(
		AssessmentLibScript.LEVEL_HISTORY_PATH
	)
	var old_level_history: String = (
		FileAccess.get_file_as_string(AssessmentLibScript.LEVEL_HISTORY_PATH)
		if old_level_history_exists else ""
	)
	# User level defaults to unknown and is stored per language pair.
	_eq(AssessmentLibScript.get_user_level("__xx", "__yy"), -1, "unknown user level by default")
	AssessmentLibScript.set_user_level("__xx", "__yy", 72, 71.5)
	_eq(AssessmentLibScript.get_user_level("__xx", "__yy"), 72, "user level persisted")
	_approx(
		AssessmentLibScript.get_user_score("__xx", "__yy"),
		71.5,
		"continuous user score persisted"
	)
	_eq(AssessmentLibScript.level_to_cefr(72), "C1", "level to CEFR mapping")
	_check(
		AssessmentLibScript.forget_user_score("__xx", "__yy"),
		"forget user score removes the current pair score"
	)
	_eq(
		AssessmentLibScript.get_user_level("__xx", "__yy"),
		-1,
		"forgotten user level becomes unknown"
	)
	_check(
		not AssessmentLibScript.forget_user_score("__xx", "__yy"),
		"forgetting an unknown pair returns false"
	)
	# Logistic estimate: symmetrical answers around difficulty 50 -> level 50.
	var symmetric: Array[Dictionary] = [
		{"difficulty": 20, "score": 1.0},
		{"difficulty": 80, "score": 0.0},
	]
	_approx(AssessmentLibScript.estimate_theta(symmetric), 50.0, "logistic symmetric estimate")
	var all_perfect: Array[Dictionary] = [
		{"difficulty": 80, "score": 1.0},
		{"difficulty": 70, "score": 1.0},
	]
	_approx(AssessmentLibScript.estimate_theta(all_perfect), 100.0, "logistic perfect estimate")
	var all_wrong: Array[Dictionary] = [{"difficulty": 20, "score": 0.0}]
	_approx(AssessmentLibScript.estimate_theta(all_wrong), 0.0, "logistic zero estimate")
	# Analyze answers without applying global mastery (keeps test data isolated).
	var old_tot: int = Global.quiz_tot_questions
	var old_seed: int = Global.quiz_level_assessment_seed
	Global.quiz_tot_questions = 2
	Global.quiz_level_assessment_seed = 42
	var answers: Dictionary = {"a": 1.0, "b": 0.0}
	var elements: Dictionary = {
		"a": {"fr": ["x"], "de": ["y"], "difficulty": 20},
		"b": {"fr": ["z"], "de": ["w"], "difficulty": 80},
	}
	var result: Dictionary = AssessmentLibScript.analyze_answers(
		answers, elements, "fr", "de", false
	)
	_check(bool(result.get("ok", false)), "assessment analysis succeeds")
	_eq(int(result.get("level", -1)), 50, "assessment level from answers")
	_eq(int(result.get("answers", 0)), 2, "assessment answers count")
	_eq(int(result.get("seed", 0)), 42, "assessment seed kept")
	Global.quiz_tot_questions = old_tot
	Global.quiz_level_assessment_seed = old_seed
	# A normal quiz nudges the continuous score only very gently.
	AssessmentLibScript.set_user_score("__na", "__nb", 71.0)
	var nudged: float = AssessmentLibScript.update_user_score_from_quiz(
		answers,
		elements,
		"__na",
		"__nb",
		"quiz"
	)
	_check(nudged < 71.0 and nudged > 70.0, "normal quiz nudges continuous score gently")
	_check(not is_equal_approx(nudged, roundf(nudged)), "user score is not only integer")
	_approx(
		absf(nudged - 71.0),
		0.04,
		"normal quiz delta is proportional to question count"
	)
	# Mastery-supported score is continuous across every difficulty group.
	var gate_sheet_id: String = "__test_low_level_gate";
	var gate_path: String = _tmp_sheet_with_langs(gate_sheet_id, ["__ga", "__gb"], {
		"e1": {"importance": {"default": 0.5}, "__ga": ["un"], "__gb": ["one"], "difficulty": 5},
		"e2": {"importance": {"default": 0.5}, "__ga": ["deux"], "__gb": ["two"], "difficulty": 10},
		"e3": {"importance": {"default": 0.5}, "__ga": ["trois"], "__gb": ["three"], "difficulty": 15},
		"e4": {"importance": {"default": 0.5}, "__ga": ["quatre"], "__gb": ["four"], "difficulty": 20},
		"e5": {"importance": {"default": 0.5}, "__ga": ["cinq"], "__gb": ["five"], "difficulty": 25},
	})
	Tracking.delete_sheet(gate_sheet_id);
	var bands_before: Array[Dictionary] = AssessmentLibScript.get_difficulty_band_mastery(
		"__ga",
		"__gb"
	);
	_eq(int(bands_before[0].get("total", -1)), 3, "A1 band counts A1-or-less vocabulary");
	_eq(int(bands_before[1].get("total", -1)), 2, "A2 band counts A2 vocabulary");
	_eq(int(bands_before[0].get("mastered", -1)), 0, "bands start with no mastered words");
	_approx(
		AssessmentLibScript.get_mastery_supported_score("__ga", "__gb"),
		0.0,
		"no mastery supports score zero"
	);
	Tracking.mark_mastered(gate_sheet_id, "e1", "__ga", "__gb", 1.0);
	Tracking.mark_mastered(gate_sheet_id, "e2", "__ga", "__gb", 1.0);
	var bands_two: Array[Dictionary] = AssessmentLibScript.get_difficulty_band_mastery(
		"__ga",
		"__gb"
	);
	_eq(int(bands_two[0].get("mastered", -1)), 2, "two A1 words mastered");
	_approx(float(bands_two[0].get("ratio", -1.0)), 2.0 / 3.0, "A1 mastery ratio");
	_approx(
		AssessmentLibScript.get_mastery_supported_score("__ga", "__gb"),
		15.0 * (2.0 / 3.0) / 0.75,
		"partial A1 mastery scales supported score inside A1"
	);
	Tracking.mark_mastered(gate_sheet_id, "e3", "__ga", "__gb", 1.0);
	_approx(
		AssessmentLibScript.get_mastery_supported_score("__ga", "__gb"),
		15.0,
		"75 percent A1 mastery unlocks A1 band ceiling"
	);
	Tracking.mark_mastered(gate_sheet_id, "e4", "__ga", "__gb", 1.0);
	_approx(
		AssessmentLibScript.get_mastery_supported_score("__ga", "__gb"),
		25.0,
		"partial A2 mastery scales supported score inside A2"
	);
	Tracking.mark_mastered(gate_sheet_id, "e5", "__ga", "__gb", 1.0);
	_approx(
		AssessmentLibScript.get_mastery_supported_score("__ga", "__gb"),
		100.0,
		"empty higher bands are considered mastered"
	);
	AssessmentLibScript.set_user_score("__ga", "__gb", 42.0);
	var supported_update: float = AssessmentLibScript.update_user_score_from_quiz(
		{
			"a": 1.0, "b": 1.0, "c": 1.0, "d": 1.0, "e": 1.0,
		},
		{
			"a": {"__ga": ["un"], "__gb": ["one"], "difficulty": 5},
			"b": {"__ga": ["deux"], "__gb": ["two"], "difficulty": 10},
			"c": {"__ga": ["trois"], "__gb": ["three"], "difficulty": 15},
			"d": {"__ga": ["quatre"], "__gb": ["four"], "difficulty": 20},
			"e": {"__ga": ["cinq"], "__gb": ["five"], "difficulty": 25},
		},
		"__ga",
		"__gb",
		"quiz"
	)
	_approx(
		absf(supported_update - 42.0),
		0.1,
		"5-question quiz delta is capped at 0.1"
	)
	AssessmentLibScript.set_user_score("__ga", "__gb", 42.0);
	var twenty_answers: Dictionary = {};
	var twenty_elements: Dictionary = {};
	for i in range(20):
		var key: String = "q%d" % i;
		twenty_answers[key] = 1.0;
		twenty_elements[key] = {"__ga": ["x"], "__gb": ["y"], "difficulty": 5};
	var update_twenty: float = AssessmentLibScript.update_user_score_from_quiz(
		twenty_answers,
		twenty_elements,
		"__ga",
		"__gb",
		"quiz"
	)
	_approx(
		absf(update_twenty - 42.0),
		0.4,
		"20-question quiz delta is capped at 0.4"
	)
	AssessmentLibScript.set_user_score("__ga", "__gb", 99.0)
	_approx(
		AssessmentLibScript.get_user_score("__ga", "__gb"),
		99.0,
		"direct set_user_score keeps raw test value"
	)
	AssessmentLibScript.set_user_score("__ga", "__gb", 42.0)
	Tracking.delete_sheet(gate_sheet_id);
	var soft_drop: float = AssessmentLibScript.update_user_score_from_quiz(
		twenty_answers,
		twenty_elements,
		"__ga",
		"__gb",
		"quiz"
	)
	_approx(
		soft_drop,
		41.6,
		"mastery loss lowers score softly without hard cap"
	)
	_check(soft_drop > 15.0, "mastery loss does not hard-cap score to A1")
	Tracking.delete_sheet(gate_sheet_id);
	_remove_sheet(gate_path);
	# Assessment lesson grants use curriculum lesson difficulty when available.
	var fr_de_lessons: Array[Dictionary] = Lib.get_curriculum_lessons(
		Lib.load_curriculum("fr", "de")
	);
	if not fr_de_lessons.is_empty():
		_eq(
			AssessmentLibScript.lesson_difficulty(fr_de_lessons[0], "fr", "de"),
			LessonPlanLibScript.get_lesson_difficulty(fr_de_lessons[0]),
			"assessment lesson difficulty matches curriculum difficulty"
		)
	# Word grants: only unknown score words at or below level, never unknown difficulty.
	var sheet_id: String = "__test_assessment_grants"
	var path: String = _tmp_sheet(sheet_id, {
		"e_low": {"importance": {"default": 0.5}, "fr": ["bonjour"], "de": ["hallo"], "difficulty": 20},
		"e_mid": {"importance": {"default": 0.5}, "fr": ["maison"], "de": ["Haus"], "difficulty": 60},
		"e_unknown": {"importance": {"default": 0.5}, "fr": ["test"], "de": ["Test"]},
		"e_scored": {"importance": {"default": 0.5}, "fr": ["chat"], "de": ["Katze"], "difficulty": 10},
	})
	Tracking.delete_sheet(sheet_id)
	Tracking.record_answer(sheet_id, "e_scored", "fr", "de", "input", 0.2, 100)
	var marked: int = AssessmentLibScript.mark_words_mastered_for_level("fr", "de", 40, [path])
	_eq(marked, 1, "one unknown word below level is granted")
	_approx(Tracking.get_score(sheet_id, "e_low", "fr", "de"), 1.0, "granted word score is 1")
	_eq(Tracking.get_tries(sheet_id, "e_low", "fr", "de"), 1, "granted word has data")
	_eq(Tracking.get_tries(sheet_id, "e_mid", "fr", "de"), 0, "word above level is untouched")
	_eq(Tracking.get_tries(sheet_id, "e_unknown", "fr", "de"), 0, "unknown difficulty word untouched")
	_approx(Tracking.get_score(sheet_id, "e_scored", "fr", "de"), 0.2, "existing score is preserved")
	Tracking.delete_sheet(sheet_id)
	_remove_sheet(path)
	# Lesson grant flag makes the lesson count as mastered without fake exercise answers.
	var lesson_id: String = "__test_assessment_lesson"
	CourseProgress.delete_lesson(lesson_id, "fr", "de")
	var lesson: Dictionary = {
		"id": lesson_id,
		"title": "Assessment lesson",
		"sheet": "",
	}
	_check(not bool(Lib.get_curriculum_lesson_mastery(lesson, "fr", "de").get("has_data", true)),
		"lesson starts unknown")
	_check(CourseProgress.mark_lesson_mastered(lesson_id, "fr", "de"), "lesson marked mastered")
	var lesson_mastery: Dictionary = Lib.get_curriculum_lesson_mastery(lesson, "fr", "de")
	_check(bool(lesson_mastery.get("has_data", false)), "mastered lesson has data")
	_approx(float(lesson_mastery.get("score", 0.0)), 1.0, "mastered lesson score is 1")
	_check(
		CourseProgress.is_lesson_ever_mastered(lesson_id, "fr", "de"),
		"assessment mastery records ever-mastered flag"
	)
	CourseProgress.delete_lesson(lesson_id, "fr", "de")
	# Level-assessment session preparation uses annotated non-dictionary sheets.
	var prepared: bool = AssessmentLibScript.prepare_assessment("fr", "de")
	_check(prepared, "assessment session can be prepared for fr>de")
	if prepared:
		_check(Global.quiz_is_level_assessment, "assessment quiz flag set")
		_check(Global.quiz_tot_questions >= 20, "assessment has enough questions")
		_check(Global.quiz_tot_questions <= 200, "assessment capped at 200 questions")
		_eq(
			Global.quiz_assessment_questions.size(),
			Global.quiz_tot_questions,
			"assessment question queue matches total"
		)
		var unique_keys: Dictionary = {}
		for question in Global.quiz_assessment_questions:
			unique_keys[str(question.get("key", ""))] = true
		_eq(unique_keys.size(), Global.quiz_tot_questions, "assessment questions are unique")
		_check(Lib.start_quiz_turn(), "assessment can start a quiz turn")
		_check(not Global.current_quiz_element.is_empty(), "assessment selects a question")
		AssessmentLibScript.finish_assessment_session()
		_check(not Global.quiz_is_level_assessment, "assessment flag cleared after finish")
	# Each quiz end logs a level snapshot; the stats curve reads that history.
	AssessmentLibScript.set_user_level("fr", "de", 72, 72.0)
	var logged: Dictionary = AssessmentLibScript.log_level_snapshot("quiz", 70.0)
	_eq(int(logged.get("level", -1)), 72, "level snapshot stores current level")
	_eq(int(logged.get("delta", 0)), 2, "level snapshot stores delta")
	var level_history: Array[Dictionary] = AssessmentLibScript.load_level_history()
	_check(not level_history.is_empty(), "level history is written")
	if not level_history.is_empty():
		_eq(
			int(level_history[level_history.size() - 1].get("level", -1)),
			72,
			"level history last point is current level"
		)
	var level_curve: Array[Dictionary] = StatsLib.build_level_curve(
		"fr",
		"de",
		{"pair": "current", "period_days": 0}
	)
	_check(not level_curve.is_empty(), "level curve contains logged snapshots")
	if not level_curve.is_empty():
		_eq(
			int(level_curve[level_curve.size() - 1].get("level", -1)),
			72,
			"level curve last point is current level"
		)
	var stats: Dictionary = Lib.build_stats(
		"fr",
		"de",
		{"pair": "current", "period_days": 0}
	)
	_check(stats.has("level_curve"), "stats include the level curve")
	# Restore any pre-existing assessment profile/history.
	if old_profile_exists:
		AssessmentLibScript._ensure_dir()
		var pf: FileAccess = FileAccess.open(AssessmentLibScript.PROFILE_PATH, FileAccess.WRITE)
		pf.store_string(old_profile)
		pf.close()
	elif FileAccess.file_exists(AssessmentLibScript.PROFILE_PATH):
		DirAccess.remove_absolute(AssessmentLibScript.PROFILE_PATH)
	if old_history_exists:
		AssessmentLibScript._ensure_dir()
		var hf: FileAccess = FileAccess.open(AssessmentLibScript.HISTORY_PATH, FileAccess.WRITE)
		hf.store_string(old_history)
		hf.close()
	elif FileAccess.file_exists(AssessmentLibScript.HISTORY_PATH):
		DirAccess.remove_absolute(AssessmentLibScript.HISTORY_PATH)
	if old_level_history_exists:
		AssessmentLibScript._ensure_dir()
		var lhf: FileAccess = FileAccess.open(AssessmentLibScript.LEVEL_HISTORY_PATH, FileAccess.WRITE)
		lhf.store_string(old_level_history)
		lhf.close()
	elif FileAccess.file_exists(AssessmentLibScript.LEVEL_HISTORY_PATH):
		DirAccess.remove_absolute(AssessmentLibScript.LEVEL_HISTORY_PATH)
	Global.current_lang_src = old_src;
	Global.current_lang_dst = old_dst;


func _test_quiz_question_difficulty_label() -> void:
	var old_src: String = Global.current_lang_src;
	var old_dst: String = Global.current_lang_dst;
	var old_elements: Dictionary = Global.quiz_all_elements;
	var old_refs: Dictionary = Global.quiz_all_element_refs;
	var old_element: String = Global.current_quiz_element;
	var old_sens: int = Global.current_quiz_question_sens;
	var old_assessment: bool = Global.quiz_is_level_assessment;
	Global.current_lang_src = "fr";
	Global.current_lang_dst = "de";
	Global.quiz_is_level_assessment = false;
	Global.quiz_all_elements = {
		"s:e": {
			"importance": {"default": 0.5},
			"fr": ["chat"],
			"de": ["Katze"],
			"difficulty": 42,
		},
	};
	Global.quiz_all_element_refs = {"s:e": {"sheet": "s", "element": "e"}};
	Global.current_quiz_element = "s:e";
	Global.current_quiz_question_sens = Global.QUIZ_SENS_SRC_DST;
	var scene: Control = QUIZ_ECRIRE_SCENE.instantiate();
	add_child(scene);
	scene.current_quiz_state = 1;
	scene.call("update_display");
	var label: Label = scene.get_node("%DifficultyLabel") as Label;
	_check(label.visible, "quiz displays question difficulty label");
	_eq(
		label.text,
		TranslationServer.translate("Question difficulty: %d") % 42,
		"quiz displays numeric question difficulty"
	);
	remove_child(scene);
	scene.queue_free();
	Global.current_lang_src = old_src;
	Global.current_lang_dst = old_dst;
	Global.quiz_all_elements = old_elements;
	Global.quiz_all_element_refs = old_refs;
	Global.current_quiz_element = old_element;
	Global.current_quiz_question_sens = old_sens;
	Global.quiz_is_level_assessment = old_assessment;


func _test_sheet_difficulty_and_sorting() -> void:
	var old_src: String = Global.current_lang_src
	var old_dst: String = Global.current_lang_dst
	var old_locale: String = Global.ui_locale
	var old_translation_locale: String = TranslationServer.get_locale()
	var old_ouverture: String = Global.ouverture_fiche
	var old_readonly: bool = Global.ouverture_fiche_readonly
	var old_page: int = Global.ouverture_fiche_page
	Global.current_lang_src = "fr"
	Global.current_lang_dst = "de"
	Global.ui_locale = "en"
	TranslationServer.set_locale("en")
	var sheet_id: String = "__test_sheet_sorting"
	var path: String = _tmp_sheet(sheet_id, {
		"e1": {
			"importance": {"default": 0.5},
			"fr": ["zèbre"],
			"de": ["Zebra"],
			"difficulty": 70,
		},
		"e2": {
			"importance": {"default": 0.5},
			"fr": ["arbre"],
			"de": ["Baum"],
			"difficulty": 20,
		},
		"e3": {
			"importance": {"default": 0.5},
			"fr": ["maison"],
			"de": ["Haus"],
			"difficulty": 50,
		},
		"e4": {
			"importance": {"default": 0.5},
			"fr": ["pomme"],
			"de": ["Apfel"],
		},
	})
	Tracking.delete_sheet(sheet_id)
	Tracking.record_answer(sheet_id, "e1", "fr", "de", "input", 1.0, 100)
	Tracking.record_answer(sheet_id, "e3", "fr", "de", "input", 0.4, 100)
	Global.ouverture_fiche = path
	Global.ouverture_fiche_readonly = true
	Global.ouverture_fiche_page = -1
	var fiche: Control = FICHE_SCENE.instantiate()
	add_child(fiche)
	var rows: VBoxContainer = fiche.get_node("%Elts_Container") as VBoxContainer
	_eq(rows.get_child_count(), 4, "sorting test sheet lists all elements")
	var first_row: EltFiche = rows.get_child(0) as EltFiche
	var unknown_row: EltFiche = rows.get_child(3) as EltFiche
	_eq((first_row.get_node("%DifficultyLabel") as Label).text, "Difficulty: 70", "row displays difficulty")
	_eq(
		(unknown_row.get_node("%DifficultyLabel") as Label).text,
		"Difficulty: unknown",
		"row displays unknown difficulty"
	)
	#
	fiche.call("_on_option_sort_item_selected", 1)
	_eq((rows.get_child(0) as EltFiche).element_id, "e2", "alphabetic src ascending first")
	_eq((rows.get_child(3) as EltFiche).element_id, "e1", "alphabetic src ascending last")
	fiche.call("_on_option_order_item_selected", 1)
	_eq((rows.get_child(0) as EltFiche).element_id, "e1", "alphabetic src descending first")
	fiche.call("_on_option_order_item_selected", 0)
	#
	fiche.call("_on_option_sort_item_selected", 2)
	_eq((rows.get_child(0) as EltFiche).element_id, "e4", "alphabetic dst ascending first")
	_eq((rows.get_child(3) as EltFiche).element_id, "e1", "alphabetic dst ascending last")
	#
	fiche.call("_on_option_sort_item_selected", 3)
	_eq((rows.get_child(0) as EltFiche).element_id, "e2", "knowledge ascending first")
	_eq((rows.get_child(3) as EltFiche).element_id, "e1", "knowledge ascending last")
	fiche.call("_on_option_order_item_selected", 1)
	_eq((rows.get_child(0) as EltFiche).element_id, "e1", "knowledge descending first")
	fiche.call("_on_option_order_item_selected", 0)
	#
	fiche.call("_on_option_sort_item_selected", 4)
	_eq((rows.get_child(0) as EltFiche).element_id, "e2", "difficulty ascending first")
	_eq((rows.get_child(3) as EltFiche).element_id, "e4", "unknown difficulty sorted last")
	fiche.call("_on_option_order_item_selected", 1)
	_eq((rows.get_child(0) as EltFiche).element_id, "e1", "difficulty descending first")
	_eq((rows.get_child(3) as EltFiche).element_id, "e4", "unknown difficulty stays last descending")
	#
	fiche.call("_on_option_sort_item_selected", 0)
	_eq((rows.get_child(0) as EltFiche).element_id, "e4", "default descending reverses sheet order")
	remove_child(fiche)
	fiche.queue_free()
	Tracking.delete_sheet(sheet_id)
	_remove_sheet(path)
	Global.current_lang_src = old_src
	Global.current_lang_dst = old_dst
	Global.ui_locale = old_locale
	TranslationServer.set_locale(old_translation_locale)
	Global.ouverture_fiche = old_ouverture
	Global.ouverture_fiche_readonly = old_readonly
	Global.ouverture_fiche_page = old_page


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
	var ever_lesson: String = "__test_ever_mastered"
	CourseProgress.delete_lesson(ever_lesson, src, dst)
	_check(
		not CourseProgress.is_lesson_ever_mastered(ever_lesson, src, dst),
		"lesson is not ever-mastered by default"
	)
	_check(
		CourseProgress.mark_lesson_ever_mastered(ever_lesson, src, dst),
		"ever-mastered flag can be recorded"
	)
	_check(
		CourseProgress.is_lesson_ever_mastered(ever_lesson, src, dst),
		"ever-mastered flag persists"
	)
	_check(
		not CourseProgress.mark_lesson_ever_mastered(ever_lesson, src, dst),
		"ever-mastered flag is idempotent"
	)
	CourseProgress.delete_lesson(ever_lesson, src, dst)
	_check(
		not CourseProgress.is_lesson_ever_mastered(ever_lesson, src, dst),
		"deleting lesson clears ever-mastered flag"
	)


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


func _test_lesson_quick_quiz_button() -> void:
	var old_src: String = Global.current_lang_src;
	var old_dst: String = Global.current_lang_dst;
	Global.current_lang_src = "fr";
	Global.current_lang_dst = "de";
	var node: Control = COURSE_SCENE.instantiate();
	add_child(node);
	node.current_file = "res://data/cours/fr_de/Grammaire/Bases/Genres.txt";
	node.update_display();
	var lesson: Dictionary = Lib.find_lesson_by_course(
		Lib.load_curriculum("fr", "de"),
		node.current_file,
		"fr",
		"de"
	);
	var quiz_button: Button = node.get_node("%Bt_QuizFiche") as Button;
	_check(quiz_button != null, "lesson page has quiz button");
	_check(quiz_button.visible, "lesson quiz button visible for lesson with sheet");
	var sheet_mastery: Dictionary = Lib.get_sheet_mastery(
		CurriculumLib.get_lesson_sheet_path(lesson),
		"fr",
		"de"
	);
	var expected_quiz: String = (
		tr("Lesson quiz (%d %%)")
		% int(round(float(sheet_mastery.get("score", 0.0)) * 100.0))
	);
	if Lib.is_mastered(
		float(sheet_mastery.get("score", 0.0)),
		bool(sheet_mastery.get("has_data", false))
	):
		expected_quiz += " ✓";
	_eq(quiz_button.text, expected_quiz, "lesson quiz button shows sheet score");
	var practice_button: Button = node.get_node("%Bt_Entrainer") as Button;
	_check(practice_button.visible, "practice button still visible");
	var exercise_mastery: Dictionary = Lib.get_lesson_exercise_mastery(lesson, "fr", "de");
	var expected_practice: String = (
		tr("Practice (%d %%)")
		% int(round(float(exercise_mastery.get("score", 0.0)) * 100.0))
	);
	if Lib.is_mastered(
		float(exercise_mastery.get("score", 0.0)),
		bool(exercise_mastery.get("has_data", false))
	):
		expected_practice += " ✓";
	_eq(
		practice_button.text,
		expected_practice,
		"practice button shows exercise score"
	);
	var hint_label: Label = node.get_node("%LessonHintLabel") as Label;
	_check(not hint_label.visible, "duplicate lesson hint is hidden");
	var status_label: Label = node.get_node("%LessonStatusLabel") as Label;
	_check(status_label.text.contains("("), "lesson status shows mastery threshold");
	var progression_button: Button = node.get_node("%Bt_Progression") as Button;
	_check(progression_button != null, "lesson page has progression button");
	_check(progression_button.visible, "progression button visible for lesson with sheet");
	_eq(progression_button.text, tr("View progression"), "progression button label");
	remove_child(node);
	node.free();
	Global.current_lang_src = old_src;
	Global.current_lang_dst = old_dst;


func _test_exercise_keyboard_flow() -> void:
	var old_lesson: String = Global.exercise_lesson_id;
	Global.exercise_lesson_id = "";
	var node: Control = EXERCISE_SESSION_SCENE.instantiate();
	add_child(node);
	var next_button: Button = node.get_node("%Bt_Next") as Button;
	_check(next_button.visible, "empty exercise session shows back button");
	_check(_focus_is(next_button), "empty exercise session focuses back button");
	var typing_exercise: Array[Dictionary] = [{
		"type": "typing",
		"prompt": "test",
		"answer": ["answer"],
		"id": "keyboard_e1",
		"_subtopic_id": "s1",
	}];
	node.exercises = typing_exercise;
	node.current_index = 0;
	node._start_question();
	_check(_focus_is(node.get_node("%Input")), "typing exercise focuses input");
	var mcq_exercise: Array[Dictionary] = [{
		"type": "mcq",
		"prompt": "test",
		"choices": ["A", "B"],
		"answer": 0,
		"id": "keyboard_e2",
		"_subtopic_id": "s1",
	}];
	node.exercises = mcq_exercise;
	node.current_index = 0;
	node._start_question();
	var choice_container: VBoxContainer = node.get_node("%Choices") as VBoxContainer;
	_check(choice_container.get_child_count() == 2, "mcq exercise builds choices");
	if choice_container.get_child_count() > 0:
		_check(
			_focus_is(choice_container.get_child(0)),
			"mcq exercise focuses first choice"
		);
	var feedback_exercise: Array[Dictionary] = [{
		"type": "typing",
		"prompt": "test",
		"answer": ["answer"],
		"id": "keyboard_e3",
		"_subtopic_id": "s1",
	}];
	node.exercises = feedback_exercise;
	node.current_index = 0;
	Global.exercise_lesson_id = "__test_exercise_keyboard";
	node._start_question();
	node._submit_answer(1.0);
	_check(next_button.visible, "exercise feedback shows next button");
	_check(_focus_is(next_button), "exercise feedback focuses next button");
	node._finish_session();
	_check(_focus_is(next_button), "exercise summary focuses next button");
	CourseProgress.delete_lesson("__test_exercise_keyboard", Global.current_lang_src, Global.current_lang_dst);
	remove_child(node);
	node.free();
	Global.exercise_lesson_id = old_lesson;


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
	var lesson_text: RichTextLabel = node.get_node("%TextContent") as RichTextLabel;
	_check(lesson_text.fit_content, "lesson text expands to content for outer scrolling");
	_check(not lesson_text.scroll_active, "lesson text does not keep an inner scrollbar");
	_eq(
		lesson_text.mouse_filter,
		Control.MOUSE_FILTER_IGNORE,
		"lesson text lets mouse/touch scroll pass through"
	);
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


func _test_lesson_validation_result_screen() -> void:
	var old_src: String = Global.current_lang_src;
	var old_dst: String = Global.current_lang_dst;
	var old_active: bool = Global.lesson_validation_active;
	var old_lesson: String = Global.lesson_validation_lesson_id;
	var old_course: String = Global.lesson_validation_course_path;
	var old_sheet: String = Global.lesson_validation_sheet_path;
	var old_title: String = Global.lesson_validation_title;
	var old_score: float = Global.quiz_score;
	var old_answers: int = Global.quiz_nb_answers;
	var old_done: Dictionary = Global.current_quiz_done_elements;
	var old_elements: Dictionary = Global.quiz_all_elements;
	var old_prior: Dictionary = Global.quiz_prior_knowledge;
	var old_assessment: bool = Global.quiz_is_level_assessment;
	var profile_exists: bool = FileAccess.file_exists(AssessmentLibScript.PROFILE_PATH);
	var profile_backup: String = (
		FileAccess.get_file_as_string(AssessmentLibScript.PROFILE_PATH)
		if profile_exists else ""
	);
	var history_exists: bool = FileAccess.file_exists(AssessmentLibScript.LEVEL_HISTORY_PATH);
	var history_backup: String = (
		FileAccess.get_file_as_string(AssessmentLibScript.LEVEL_HISTORY_PATH)
		if history_exists else ""
	);
	if profile_exists:
		DirAccess.remove_absolute(AssessmentLibScript.PROFILE_PATH);
	Global.current_lang_src = "fr";
	Global.current_lang_dst = "de";
	Global.quiz_is_level_assessment = false;
	Global.quiz_score = 10.0;
	Global.quiz_nb_answers = 10;
	Global.current_quiz_done_elements = {};
	Global.quiz_all_elements = {};
	Global.quiz_prior_knowledge = {};
	var curriculum: Dictionary = Lib.load_curriculum("fr", "de");
	var lessons: Array[Dictionary] = Lib.get_curriculum_lessons(curriculum);
	if not lessons.is_empty():
		var lesson: Dictionary = lessons[0];
		Global.lesson_validation_active = true;
		Global.lesson_validation_lesson_id = str(lesson.get("id", ""));
		Global.lesson_validation_course_path = LessonPlanLibScript.get_lesson_course_path(
			lesson,
			"fr",
			"de"
		);
		Global.lesson_validation_sheet_path = CurriculumLib.get_lesson_sheet_path(lesson);
		Global.lesson_validation_title = str(lesson.get("title", ""));
		var result: Control = QUIZ_RESULT_SCENE.instantiate();
		add_child(result);
		var redo: Button = result.get_node("%Bt_redo_Quiz") as Button;
		_check(not redo.visible, "lesson validation hides restart validation button");
		_check(not redo.disabled, "lesson validation keeps action buttons enabled");
		_eq(
			(result.get_node("%Bt_quit_Quiz") as Button).text,
			TranslationServer.translate("Back to lesson"),
			"lesson validation back button returns to lesson"
		);
		var suggestion_button: Button = result.get_node("%Bt_lesson_suggestion") as Button;
		_check(
			not suggestion_button.visible,
			"lesson validation hides duplicate lesson navigation button"
		);
		_check(
			not (result.get_node("%LessonSuggestionLabel") as Label).visible,
			"lesson validation hides unrelated lesson suggestion"
		);
		_check(
			(result.get_node("%Bt_review_sheet") as Button).visible,
			"lesson validation result offers review sheet"
		);
		_check(
			not (result.get_node("%HintLabel") as Label).text.is_empty(),
			"lesson validation result explains next step"
		);
		remove_child(result);
		result.free();
	Global.lesson_validation_active = old_active;
	Global.lesson_validation_lesson_id = old_lesson;
	Global.lesson_validation_course_path = old_course;
	Global.lesson_validation_sheet_path = old_sheet;
	Global.lesson_validation_title = old_title;
	Global.quiz_score = old_score;
	Global.quiz_nb_answers = old_answers;
	Global.current_quiz_done_elements = old_done;
	Global.quiz_all_elements = old_elements;
	Global.quiz_prior_knowledge = old_prior;
	Global.quiz_is_level_assessment = old_assessment;
	Global.current_lang_src = old_src;
	Global.current_lang_dst = old_dst;
	AssessmentLibScript._ensure_dir();
	if profile_exists:
		var pf: FileAccess = FileAccess.open(AssessmentLibScript.PROFILE_PATH, FileAccess.WRITE);
		pf.store_string(profile_backup);
		pf.close();
	elif FileAccess.file_exists(AssessmentLibScript.PROFILE_PATH):
		DirAccess.remove_absolute(AssessmentLibScript.PROFILE_PATH);
	if history_exists:
		var lhf: FileAccess = FileAccess.open(
			AssessmentLibScript.LEVEL_HISTORY_PATH,
			FileAccess.WRITE
		);
		lhf.store_string(history_backup);
		lhf.close();
	elif FileAccess.file_exists(AssessmentLibScript.LEVEL_HISTORY_PATH):
		DirAccess.remove_absolute(AssessmentLibScript.LEVEL_HISTORY_PATH);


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
		var sheet_path: String = FicheLib.resolve_fiche_path("res://data/fiches/" + sheet_rel)
		_check(sheet_rel != "" and FileAccess.file_exists(sheet_path),
				"lesson sheet exists: " + sheet_rel)


func _capture_attempted_sheets(paths: Array[String]) -> void:
	_captured_attempted_sheets.assign(paths);


func _test_lesson_sheet_validation() -> void:
	var old_src: String = Global.current_lang_src;
	var old_dst: String = Global.current_lang_dst;
	var old_selected: Array[String] = Global.quiz_selected_fiches.duplicate();
	var old_sens: int = Global.quiz_sens;
	var old_type: int = Global.quiz_type;
	var old_tot: int = Global.quiz_tot_questions;
	var old_repetitions: bool = Global.current_quiz_allow_repetitions;
	Global.current_lang_src = "fr";
	Global.current_lang_dst = "de";
	Global.quiz_sens = Global.QUIZ_SENS_BOTH;
	Global.quiz_type = Global.QUIZ_TYPE_CARTES;
	Global.quiz_tot_questions = 10;
	Global.current_quiz_allow_repetitions = true;
	var previous_selected: Array[String] = ["res://data/fiches/lesson_fr_de_l_genres.json"];
	Global.quiz_selected_fiches = previous_selected;
	#
	_check(
		Lib.has_lesson_sheet_validation("l_cas", "fr", "de"),
		"lesson with sheet supports validation"
	);
	_check(
		not Lib.has_lesson_sheet_validation("__missing_lesson__", "fr", "de"),
		"missing lesson has no sheet validation"
	);
	var course_path: String = "res://data/cours/fr_de/Grammaire/Bases/Cas_grammaticaux.txt";
	_check(
		Lib.prepare_lesson_sheet_validation("l_cas", course_path, "fr", "de"),
		"prepare lesson sheet validation"
	);
	_check(Global.lesson_validation_active, "validation flag enabled");
	_eq(Global.lesson_validation_lesson_id, "l_cas", "validation lesson id");
	var cas_sheet_path: String = FicheLib.resolve_fiche_path("res://data/fiches/lesson_fr_de_l_cas.json");
	_eq(Global.lesson_validation_sheet_path, cas_sheet_path, "validation sheet path");
	_eq(Global.quiz_selected_fiches.size(), 1, "validation uses only lesson sheet");
	_eq(Global.quiz_selected_fiches[0], cas_sheet_path, "validation sheet selected");
	_eq(Global.quiz_sens, Global.QUIZ_SENS_SRC_DST, "validation forces recall direction");
	_eq(Global.quiz_type, Global.QUIZ_TYPE_INPUT, "validation forces typing");
	_eq(Global.quiz_tot_questions, 28, "validation asks every table cell");
	_check(not Global.current_quiz_allow_repetitions, "validation disables repetitions");
	Lib.init_quiz_variables();
	_eq(Global.quiz_all_elements.size(), 28, "validation loads all lesson sheet elements");
	var restored_path: String = Lib.finish_lesson_sheet_validation();
	_eq(restored_path, course_path, "validation returns course path");
	_check(not Global.lesson_validation_active, "validation flag disabled after finish");
	_eq(Global.quiz_selected_fiches, previous_selected, "previous quiz selection restored");
	_eq(Global.quiz_sens, Global.QUIZ_SENS_BOTH, "previous quiz direction restored");
	_eq(Global.quiz_type, Global.QUIZ_TYPE_CARTES, "previous quiz type restored");
	_eq(Global.quiz_tot_questions, 10, "previous question count restored");
	_check(Global.current_quiz_allow_repetitions, "previous repetitions setting restored");
	#
	Global.quiz_selected_fiches = old_selected;
	Global.quiz_sens = old_sens;
	Global.quiz_type = old_type;
	Global.quiz_tot_questions = old_tot;
	Global.current_quiz_allow_repetitions = old_repetitions;
	Global.current_lang_src = old_src;
	Global.current_lang_dst = old_dst;


func _test_lesson_sheets() -> void:
	var curriculum: Dictionary = Lib.load_curriculum("fr", "de")
	var lessons: Array[Dictionary] = Lib.get_curriculum_lessons(curriculum)
	for lesson in lessons:
		var sheet_path: String = CurriculumLib.get_lesson_sheet_path(lesson)
		_check(sheet_path != "" and FileAccess.file_exists(sheet_path),
				"sheet path resolves: " + str(lesson.get("id", "")))
		_check(Lib.charge_fiche(sheet_path), "sheet loads: " + sheet_path.get_file())
		var sheet_key: String = FicheLib.to_flat_fiche_path(sheet_path)
		var fiche: Dictionary = Global.loaded_fiches.get(sheet_key, {})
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
		_eq(_captured_attempted_sheets[0], FicheLib.resolve_fiche_path("res://data/fiches/lesson_fr_de_l_genres.json"),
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
	var old_src: String = Global.current_lang_src
	var old_dst: String = Global.current_lang_dst
	Global.current_lang_src = "fr"
	Global.current_lang_dst = "de"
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
	Global.current_lang_src = old_src
	Global.current_lang_dst = old_dst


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
	["CoursePanel", "PanelContainer", "panel"],
	["PopupCard", "Panel", "panel"],
	["SelectionPanel", "PanelContainer", "panel"],
]

func _test_font_fallbacks() -> void:
	var font: Font = load("res://res/Fonts/NaLangFont.tres")
	_check(font != null, "NaLangFont loads")
	if font == null:
		return
	for character in ["ɲ", "ʎ", "ʃ", "ʒ", "ɛ", "ɔ", "ŋ", "ˈ", "ː", "中", "あ", "한"]:
		_check(
			font.has_char(character.unicode_at(0)),
			"font fallback covers " + character
		)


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
	_check(node.get_node("%Bt_ForgetLevel") is Button, "settings page forget level button");
	_check(node.get_node("%Bt_Export") is Button, "settings page export button");
	_check(node.get_node("%Bt_Import") is Button, "settings page import button");
	_check(node.get_node("%Bt_Privacy") is Button, "settings page privacy button");
	_check(node.get_node("%ConfirmReset") is ConfirmationDialog, "settings page reset confirmation");
	_check(
		node.get_node("%ConfirmForgetLevel") is ConfirmationDialog,
		"settings page forget level confirmation"
	);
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
	var old_src: String = Global.current_lang_src;
	var old_dst: String = Global.current_lang_dst;
	Global.current_lang_src = "__sf";
	Global.current_lang_dst = "__sd";
	AssessmentLibScript.set_user_score("__sf", "__sd", 42.0);
	_check(
		AssessmentLibScript.get_user_score("__sf", "__sd") >= 0.0,
		"settings forget test starts with a score"
	);
	node.call("_on_confirm_forget_level_confirmed");
	_eq(
		AssessmentLibScript.get_user_score("__sf", "__sd"),
		-1.0,
		"settings forget button clears the current score"
	);
	_eq(
		(node.get_node("%StatusLabel") as Label).text,
		TranslationServer.translate(
			"Difficulty level forgotten for the current language pair."
		),
		"settings forget level success status"
	);
	node.call("_on_confirm_forget_level_confirmed");
	_eq(
		(node.get_node("%StatusLabel") as Label).text,
		TranslationServer.translate(
			"No difficulty level to forget for the current language pair."
		),
		"settings forget level unknown status"
	);
	Global.current_lang_src = old_src;
	Global.current_lang_dst = old_dst;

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


func _test_developer_settings() -> void:
	var old_dev_mode: bool = Global.dev_mode;
	var old_src: String = Global.current_lang_src;
	var old_dst: String = Global.current_lang_dst;
	var settings_exists: bool = FileAccess.file_exists(SettingsLib.SETTINGS_PATH);
	var settings_text: String = (
		FileAccess.get_file_as_string(SettingsLib.SETTINGS_PATH)
		if settings_exists else ""
	);
	var profile_exists: bool = FileAccess.file_exists(AssessmentLibScript.PROFILE_PATH);
	var profile_text: String = (
		FileAccess.get_file_as_string(AssessmentLibScript.PROFILE_PATH)
		if profile_exists else ""
	);
	# Version label and 5 taps in 3 seconds unlock developer settings.
	Global.dev_mode = false;
	SettingsLib.save_settings();
	var settings_page: Control = SETTINGS_SCENE.instantiate();
	add_child(settings_page);
	var version_button: Button = settings_page.get_node("%VersionLabel") as Button;
	_check(version_button is Button, "settings page has clickable version label");
	_eq(
		version_button.text,
		TranslationServer.translate("Version %s") % str(
			ProjectSettings.get_setting("application/config/version", "?")
		),
		"settings page displays app version"
	);
	_check(
		not (settings_page.get_node("%Bt_DevSettings") as Button).visible,
		"developer settings hidden without developer mode"
	);
	for _i in range(4):
		settings_page.call("_on_version_pressed");
	_check(not Global.dev_mode, "four version taps do not enable developer mode");
	settings_page.call("_on_version_pressed");
	_check(Global.dev_mode, "five version taps enable developer mode");
	_check(
		(settings_page.get_node("%Bt_DevSettings") as Button).visible,
		"developer settings button appears in developer mode"
	);
	_eq(
		(settings_page.get_node("%StatusLabel") as Label).text,
		TranslationServer.translate("Developer mode enabled."),
		"developer mode activation status displayed"
	);
	remove_child(settings_page);
	settings_page.free();
	SettingsLib.load_settings();
	_check(Global.dev_mode, "developer mode is persisted in settings");
	# Developer page applies a level, forces words below it and unlocks lessons.
	var sheet_id: String = "__test_dev_level";
	var path: String = _tmp_sheet_with_langs(sheet_id, ["__da", "__db"], {
		"e1": {"importance": {"default": 0.5}, "__da": ["un"], "__db": ["one"], "difficulty": 10},
		"e2": {"importance": {"default": 0.5}, "__da": ["deux"], "__db": ["two"], "difficulty": 25},
		"e3": {"importance": {"default": 0.5}, "__da": ["trois"], "__db": ["three"], "difficulty": 40},
	})
	Tracking.delete_sheet(sheet_id);
	Tracking.record_answer(sheet_id, "e1", "__da", "__db", "input", 0.0, 100);
	_eq(
		Tracking.get_score(sheet_id, "e1", "__da", "__db"),
		0.0,
		"developer test starts with a low existing score"
	);
	Global.current_lang_src = "__da";
	Global.current_lang_dst = "__db";
	var dev_page: Control = DEV_SETTINGS_SCENE.instantiate();
	add_child(dev_page);
	_eq(
		(dev_page.get_node("%Titre") as Label).text,
		TranslationServer.translate("Developer settings"),
		"developer page title"
	);
	_eq(
		(dev_page.get_node("%Bt_Retour") as Button).text,
		TranslationServer.translate("Back"),
		"developer page back button"
	);
	var score_input: LineEdit = dev_page.get_node("%ScoreInput") as LineEdit;
	score_input.text = "20";
	dev_page.call("_on_bt_apply_score_pressed");
	_approx(
		AssessmentLibScript.get_user_score("__da", "__db"),
		20.0,
		"developer page applies user difficulty score"
	);
	_approx(
		Tracking.get_score(sheet_id, "e1", "__da", "__db"),
		1.0,
		"developer page forces words below level to mastery"
	);
	_eq(
		Tracking.get_tries(sheet_id, "e1", "__da", "__db"),
		1,
		"forced word still has one try"
	);
	_eq(
		Tracking.get_tries(sheet_id, "e2", "__da", "__db"),
		0,
		"word above developer level is untouched"
	);
	_eq(
		(dev_page.get_node("%CurrentScoreValue") as Label).text,
		AssessmentLibScript.format_score(20.0),
		"developer page refreshes current score"
	);
	_check(
		(dev_page.get_node("%StatusLabel") as Label).text.contains("20"),
		"developer page displays apply status"
	);
	score_input.text = "not-a-number";
	dev_page.call("_on_bt_apply_score_pressed");
	_eq(
		(dev_page.get_node("%StatusLabel") as Label).text,
		TranslationServer.translate("Enter a valid difficulty score between 0 and 100."),
		"developer page rejects invalid score"
	);
	_approx(
		AssessmentLibScript.get_user_score("__da", "__db"),
		20.0,
		"invalid developer input keeps score"
	);
	remove_child(dev_page);
	dev_page.free();
	Tracking.delete_sheet(sheet_id);
	_remove_sheet(path);
	Global.dev_mode = old_dev_mode;
	Global.current_lang_src = old_src;
	Global.current_lang_dst = old_dst;
	AssessmentLibScript._ensure_dir();
	if profile_exists:
		var pf: FileAccess = FileAccess.open(
			AssessmentLibScript.PROFILE_PATH,
			FileAccess.WRITE
		);
		pf.store_string(profile_text);
		pf.close();
	elif FileAccess.file_exists(AssessmentLibScript.PROFILE_PATH):
		DirAccess.remove_absolute(AssessmentLibScript.PROFILE_PATH);
	if settings_exists:
		var sf: FileAccess = FileAccess.open(
			SettingsLib.SETTINGS_PATH,
			FileAccess.WRITE
		);
		sf.store_string(settings_text);
		sf.close();
	elif FileAccess.file_exists(SettingsLib.SETTINGS_PATH):
		DirAccess.remove_absolute(SettingsLib.SETTINGS_PATH);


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
	var cap_row: HBoxContainer = node.get_node("%CapRow") as HBoxContainer;
	_check(cap_row.get_child_count() == 2, "main menu cap row has label and button");
	_check(cap_row.get_child(0) == node.get_node("%CapLabel"), "cap label is first in cap row");
	_check(cap_row.get_child(1) == node.get_node("%Bt_CapLesson"), "cap lesson button is second in cap row");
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
	var exercises_sample: Dictionary = {
		"score": 1.0,
		"coverage": 1.0,
		"average": 1.0,
		"attempted": 4,
		"total": 4,
		"has_data": true,
	};
	var sheet_sample: Dictionary = {
		"score": 0.5,
		"coverage": 0.5,
		"average": 1.0,
		"attempted": 1,
		"total": 2,
		"has_data": true,
	};
	var combined: Dictionary = MasteryLib._combine_masteries(exercises_sample, sheet_sample);
	_approx(float(combined["score"]), 0.5, "combined mastery uses weakest component");
	_approx(float(combined["coverage"]), 5.0 / 6.0, "combined mastery keeps combined coverage");
	_check(
		not MasteryLib.is_mastered(float(combined["score"]), bool(combined["has_data"])),
		"one weak component prevents lesson mastery"
	);
	sheet_sample["score"] = 0.85;
	combined = MasteryLib._combine_masteries(exercises_sample, sheet_sample);
	_approx(float(combined["score"]), 0.85, "both valid components define combined mastery");
	_check(
		MasteryLib.is_mastered(float(combined["score"]), bool(combined["has_data"])),
		"both components above threshold master the lesson"
	);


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
	var article_typed: Dictionary = {"type": "typing", "answer": ["zeit"]};
	_approx(
		ExerciseLib.score_text(article_typed, "die Zeit"),
		1.0,
		"exercise typing accepts extra leading article"
	);
	_approx(
		ExerciseLib.score_text(article_typed, "die zeut"),
		0.75,
		"exercise typing keeps edit distance on the word after article"
	);
	_approx(
		ExerciseLib.score_text(article_typed, "zeut"),
		0.75,
		"exercise typing edit distance is unchanged without article"
	);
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
	var article_element: Dictionary = {"fr": ["Le temps"], "de": ["zeit"]};
	_approx(
		QuizLib.score_input_answer("die Zeit", article_element, true),
		1.0,
		"quiz input accepts extra leading article"
	);
	_approx(
		QuizLib.score_input_answer("die zeut", article_element, true),
		0.75,
		"quiz input keeps edit distance on word after article"
	);
	_approx(
		QuizLib.score_input_answer("zeut", article_element, true),
		0.75,
		"quiz input edit distance is unchanged without article"
	);
	var article_solution_element: Dictionary = {"fr": ["Le temps"], "de": ["die Zeit"]};
	_approx(
		QuizLib.score_input_answer("die Zeit", article_solution_element, true),
		1.0,
		"quiz input still matches solution that already has an article"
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


func _test_quiz_status_hud() -> void:
	var old_tot: int = Global.quiz_tot_questions;
	var old_current: int = Global.quiz_nb_current_questions;
	var old_answers: int = Global.quiz_nb_answers;
	var old_score: float = Global.quiz_score;
	var old_locale: String = Global.ui_locale;
	var old_translation_locale: String = TranslationServer.get_locale();
	#
	Global.ui_locale = "en";
	TranslationServer.set_locale("en");
	Global.quiz_tot_questions = 10;
	Global.quiz_nb_current_questions = 1;
	Global.quiz_nb_answers = 0;
	Global.quiz_score = 0.0;
	#
	var snapshot: Dictionary = QuizLib.get_status_snapshot();
	_eq(int(snapshot.get("current_question", -1)), 1, "snapshot current question");
	_eq(int(snapshot.get("total_questions", -1)), 10, "snapshot total questions");
	_eq(int(snapshot.get("remaining_questions", -1)), 9, "snapshot remaining questions");
	_check(not bool(snapshot.get("has_answers", true)), "snapshot has no answers yet");
	var status_text: String = QuizLib.format_quiz_status(snapshot);
	_check(status_text.contains("Question 1/10"), "status shows question number");
	_check(status_text.contains("Remaining: 9"), "status shows remaining questions");
	_check(status_text.contains("Success: —"), "status shows dash without answers");
	#
	Global.quiz_nb_answers = 2;
	Global.quiz_score = 1.0;
	Global.quiz_nb_current_questions = 10;
	snapshot = QuizLib.get_status_snapshot();
	_eq(int(snapshot.get("remaining_questions", -1)), 0, "last question remaining is zero");
	_approx(float(snapshot.get("success_ratio", -1.0)), 0.5, "snapshot success ratio");
	status_text = QuizLib.format_quiz_status(snapshot);
	_check(status_text.contains("Question 10/10"), "status shows last question");
	_check(status_text.contains("Remaining: 0"), "status shows zero remaining");
	_check(status_text.contains("Success: 50 %"), "status shows rounded success percentage");
	_eq(
		TranslationServer.translate("Remaining: %d"),
		"Remaining: %d",
		"remaining translation key exists"
	);
	_eq(
		TranslationServer.translate("Success: %s"),
		"Success: %s",
		"success translation key exists"
	);
	#
	var ecrire: Control = QUIZ_ECRIRE_SCENE.instantiate();
	add_child(ecrire);
	ecrire.current_quiz_state = 1;
	ecrire._update_quiz_status();
	var ecrire_label: Label = ecrire.get_node("%QuizStatusLabel");
	_check(ecrire_label.visible, "input quiz status label visible while playing");
	_check(ecrire_label.text.contains("Question 10/10"), "input quiz status label text");
	ecrire.current_quiz_state = 0;
	ecrire._update_quiz_status();
	_check(not ecrire_label.visible, "input quiz status label hidden before start");
	remove_child(ecrire);
	ecrire.free();
	#
	var cartes: Control = QUIZ_CARTES_SCENE.instantiate();
	add_child(cartes);
	cartes.current_quiz_state = 3;
	cartes._update_quiz_status();
	var cartes_label: Label = cartes.get_node("%QuizStatusLabel");
	_check(cartes_label.visible, "cards quiz status label visible while playing");
	_check(cartes_label.text.contains("Question 10/10"), "cards quiz status label text");
	cartes.current_quiz_state = 0;
	cartes._update_quiz_status();
	_check(not cartes_label.visible, "cards quiz status label hidden before start");
	remove_child(cartes);
	cartes.free();
	#
	Global.quiz_tot_questions = old_tot;
	Global.quiz_nb_current_questions = old_current;
	Global.quiz_nb_answers = old_answers;
	Global.quiz_score = old_score;
	Global.ui_locale = old_locale;
	TranslationServer.set_locale(old_translation_locale);


func _test_quiz_repeat_training() -> void:
	var old_src: String = Global.current_lang_src;
	var old_dst: String = Global.current_lang_dst;
	var old_element: String = Global.current_quiz_element;
	var old_sens: int = Global.current_quiz_question_sens;
	var old_quiz_sens: int = Global.quiz_sens;
	var old_elements: Dictionary = Global.quiz_all_elements;
	var old_refs: Dictionary = Global.quiz_all_element_refs;
	var old_answers: int = Global.quiz_nb_answers;
	var old_score: float = Global.quiz_score;
	var old_tot: int = Global.quiz_tot_questions;
	var old_current: int = Global.quiz_nb_current_questions;
	var old_start_ms: int = Global.current_quiz_question_start_ms;
	var old_done: Dictionary = Global.current_quiz_done_elements;
	var old_availables: Array[String] = Global.current_quiz_availables_elements;
	var old_allow_repetitions: bool = Global.current_quiz_allow_repetitions;
	var old_locale: String = Global.ui_locale;
	var old_translation_locale: String = TranslationServer.get_locale();
	#
	Global.current_lang_src = "fr";
	Global.current_lang_dst = "de";
	Global.ui_locale = "fr";
	TranslationServer.set_locale("fr");
	Tracking.delete_sheet("__test_repeat");
	Global.quiz_all_elements = {
		"__test_repeat:a": {"fr": ["bonjour"], "de": ["hallo"]},
		"__test_repeat:b": {"fr": ["chat"], "de": ["Katze"]},
	};
	Global.quiz_all_element_refs = {
		"__test_repeat:a": {"sheet": "__test_repeat", "element": "a"},
		"__test_repeat:b": {"sheet": "__test_repeat", "element": "b"},
	};
	Global.current_quiz_element = "__test_repeat:a";
	Global.current_quiz_question_sens = Global.QUIZ_SENS_SRC_DST;
	Global.quiz_sens = Global.QUIZ_SENS_SRC_DST;
	Global.quiz_tot_questions = 2;
	Global.quiz_nb_current_questions = 1;
	Global.current_quiz_question_start_ms = Time.get_ticks_msec();
	Global.quiz_nb_answers = 0;
	Global.quiz_score = 0.0;
	Global.current_quiz_done_elements = {};
	Global.current_quiz_availables_elements = ["__test_repeat:b"];
	Global.current_quiz_allow_repetitions = false;
	#
	var node: Control = QUIZ_ECRIRE_SCENE.instantiate();
	node.set_process(false);
	add_child(node);
	node.current_quiz_state = 1;
	node.call("init_quiz_display");
	node.call("update_display");
	var first_time: Label = node.get_node("%FirstTimeLabel") as Label;
	_check(first_time.visible, "first-time notice is visible for a new word");
	_eq(
		first_time.text,
		TranslationServer.translate(
			"New word: it is normal not to know it yet. Take your time and focus on the answer to learn it."
		),
		"first-time notice is translated"
	);
	var line_edit: LineEdit = node.get_node("%LineEdit") as LineEdit;
	line_edit.text = "faux";
	node.call("next_stage_quiz");
	_eq(int(node.current_quiz_state), 2, "wrong answer opens feedback state");
	_check(
		(node.get_node("%Label_RepeatPrompt") as Label).visible,
		"wrong answer asks whether to repeat"
	);
	var repeat_button: Button = node.get_node("%BtRepeat") as Button;
	var next_button: Button = node.get_node("%Bt_Next_Question") as Button;
	_check(repeat_button.visible, "repeat button is visible after a wrong answer");
	_eq(
		repeat_button.text,
		TranslationServer.translate("Repeat this question"),
		"repeat button text is localized"
	);
	_eq(
		next_button.text,
		TranslationServer.translate("Oh, never mind... Next question"),
		"skip button text is localized"
	);
	_eq(Global.quiz_nb_answers, 1, "original wrong answer is counted once");
	var original_wrong_score: float = Global.quiz_score;
	_check(
		original_wrong_score < 0.8,
		"original wrong answer gives a low score"
	);
	_eq(
		Tracking.get_tries("__test_repeat", "a", "fr", "de"),
		1,
		"original wrong answer records one tracking try"
	);
	#
	repeat_button.emit_signal("pressed");
	_eq(int(node.current_quiz_state), 3, "repeat button opens wait state");
	_check(
		(node.get_node("%Quiz_State_3") as Control).visible,
		"wait state is visible"
	);
	var repeat_word: Label = node.get_node("%Label_Repeat_Word") as Label;
	_check(repeat_word.text.contains("bonjour"), "wait state shows source word");
	_check(repeat_word.text.contains("hallo"), "wait state shows translation while learning");
	node.call("advance_repeat_timer", 2.5);
	var learn_bar: ProgressBar = node.get_node("%ProgressBar_Repeat_Learn") as ProgressBar;
	_approx(learn_bar.value, 50.0, "learning progress bar advances");
	_eq(
		(node.get_node("%Label_Repeat_Phase") as Label).text,
		TranslationServer.translate("Memorize the word and its translation"),
		"learning phase label is localized"
	);
	node.call("advance_repeat_timer", 2.5);
	_eq(
		(node.get_node("%Label_Repeat_Phase") as Label).text,
		TranslationServer.translate("Wait before answering"),
		"wait phase label is localized"
	);
	_check(
		not repeat_word.text.contains("hallo"),
		"wait phase hides the translation"
	);
	var wait_bar: ProgressBar = node.get_node("%ProgressBar_Repeat_Wait") as ProgressBar;
	_approx(learn_bar.value, 100.0, "learning bar is complete before wait");
	_approx(wait_bar.value, 0.0, "wait bar starts empty");
	node.call("advance_repeat_timer", 2.5);
	_approx(wait_bar.value, 50.0, "wait progress bar advances");
	node.call("advance_repeat_timer", 2.5);
	_eq(int(node.current_quiz_state), 4, "wait timer opens repeat answer state");
	_check(
		(node.get_node("%Quiz_State_4") as Control).visible,
		"repeat answer state is visible"
	);
	var repeat_edit: LineEdit = node.get_node("%LineEdit_Repeat") as LineEdit;
	_check(
		_focus_is(repeat_edit),
		"repeat answer field receives focus"
	);
	repeat_edit.text = "faux2";
	node.call("next_stage_quiz");
	_eq(int(node.current_quiz_state), 5, "wrong repeat answer opens repeat score state");
	_eq(
		(node.get_node("%Label_Repeat_Result") as Label).text,
		TranslationServer.translate("Not yet. Look at the word and try again."),
		"repeat score explains the answer is still wrong"
	);
	_eq(Global.quiz_nb_answers, 1, "repeat answer does not add quiz answers");
	_approx(
		Global.quiz_score,
		original_wrong_score,
		"repeat answer does not add quiz points"
	);
	_eq(
		Tracking.get_tries("__test_repeat", "a", "fr", "de"),
		1,
		"repeat answer does not add tracking tries"
	);
	_check(
		(node.get_node("%Bt_Abandon_Repeat") as Button).visible,
		"abandon button is visible after wrong repeat"
	);
	_check(
		(node.get_node("%Bt_Continue_Repeat") as Button).visible,
		"continue repeating button is visible after wrong repeat"
	);
	_check(
		not (node.get_node("%Bt_Repeat_Next_Question") as Button).visible,
		"next button is hidden after wrong repeat"
	);
	#
	node.call("_on_bt_continue_repeat_pressed");
	_eq(int(node.current_quiz_state), 3, "continue repeats wait state");
	node.call("advance_repeat_timer", 5.0);
	node.call("advance_repeat_timer", 5.0);
	_eq(int(node.current_quiz_state), 4, "continued repetition returns to answer state");
	repeat_edit.text = "hallo";
	node.call("next_stage_quiz");
	_eq(int(node.current_quiz_state), 5, "correct repeat answer opens repeat score state");
	_eq(
		(node.get_node("%Label_Repeat_Result") as Label).text,
		TranslationServer.translate("Correct! You found the translation."),
		"repeat score confirms the correct answer"
	);
	_check(
		not (node.get_node("%Bt_Abandon_Repeat") as Button).visible,
		"abandon button is hidden after correct repeat"
	);
	_check(
		not (node.get_node("%Bt_Continue_Repeat") as Button).visible,
		"continue button is hidden after correct repeat"
	);
	_check(
		(node.get_node("%Bt_Repeat_Next_Question") as Button).visible,
		"next button is visible after correct repeat"
	);
	_eq(Global.quiz_nb_answers, 1, "correct repeat still adds no quiz answer");
	_approx(
		Global.quiz_score,
		original_wrong_score,
		"correct repeat still adds no point"
	);
	_eq(
		Tracking.get_tries("__test_repeat", "a", "fr", "de"),
		1,
		"correct repeat does not add tracking tries"
	);
	node.call("_on_bt_repeat_next_question_pressed");
	_eq(int(node.current_quiz_state), 1, "next after repetition advances question");
	_eq(
		Global.current_quiz_element,
		"__test_repeat:b",
		"next after repetition selects next element"
	);
	_check(first_time.visible, "first-time notice reappears for a new question");
	remove_child(node);
	node.free();
	#
	Global.current_quiz_element = "__test_repeat:b";
	var cards: Control = QUIZ_CARTES_SCENE.instantiate();
	add_child(cards);
	cards.current_quiz_state = 1;
	cards.call("init_quiz_display");
	cards.call("update_display");
	var cards_notice: Label = cards.get_node("%FirstTimeLabel") as Label;
	_check(cards_notice.visible, "cards quiz shows first-time notice");
	cards.current_quiz_state = 2;
	cards.call("update_display");
	_check(not cards_notice.visible, "cards quiz hides first-time notice on translation");
	remove_child(cards);
	cards.free();
	#
	Tracking.delete_sheet("__test_repeat");
	Global.current_lang_src = old_src;
	Global.current_lang_dst = old_dst;
	Global.current_quiz_element = old_element;
	Global.current_quiz_question_sens = old_sens;
	Global.quiz_sens = old_quiz_sens;
	Global.quiz_all_elements = old_elements;
	Global.quiz_all_element_refs = old_refs;
	Global.quiz_nb_answers = old_answers;
	Global.quiz_score = old_score;
	Global.quiz_tot_questions = old_tot;
	Global.quiz_nb_current_questions = old_current;
	Global.current_quiz_question_start_ms = old_start_ms;
	Global.current_quiz_done_elements = old_done;
	Global.current_quiz_availables_elements = old_availables;
	Global.current_quiz_allow_repetitions = old_allow_repetitions;
	Global.ui_locale = old_locale;
	TranslationServer.set_locale(old_translation_locale);


func _test_quiz_confusion_module() -> void:
	var old_src: String = Global.current_lang_src;
	var old_dst: String = Global.current_lang_dst;
	var old_element: String = Global.current_quiz_element;
	var old_sens: int = Global.current_quiz_question_sens;
	var old_elements: Dictionary = Global.quiz_all_elements;
	var old_refs: Dictionary = Global.quiz_all_element_refs;
	var old_answers: int = Global.quiz_nb_answers;
	var old_score: float = Global.quiz_score;
	var old_done: Dictionary = Global.current_quiz_done_elements;
	#
	Global.current_lang_src = "fr";
	Global.current_lang_dst = "de";
	Tracking.delete_sheet("__test_confusion");
	Global.quiz_all_elements = {
		"__test_confusion:a": {"fr": ["bonjour"], "de": ["hallo"]},
		"__test_confusion:b": {"fr": ["au revoir"], "de": ["tschüss"]},
		"__test_confusion:c": {"fr": ["chien"], "de": ["Hund"]},
	};
	Global.quiz_all_element_refs = {
		"__test_confusion:a": {"sheet": "__test_confusion", "element": "a"},
		"__test_confusion:b": {"sheet": "__test_confusion", "element": "b"},
		"__test_confusion:c": {"sheet": "__test_confusion", "element": "c"},
	};
	Global.current_quiz_element = "__test_confusion:a";
	Global.current_quiz_question_sens = Global.QUIZ_SENS_SRC_DST;
	Global.quiz_nb_answers = 0;
	Global.quiz_score = 0.0;
	Global.current_quiz_done_elements = {};
	#
	var confusion: Dictionary = QuizLib.find_confused_element(
		"tschüss", "__test_confusion:a", true, 0.0
	);
	_eq(str(confusion.get("element_key", "")), "__test_confusion:b", "confusion element key");
	_eq(str(confusion.get("word", "")), "au revoir", "confusion question-side word");
	_eq(str(confusion.get("matched_word", "")), "tschüss", "confusion matched answer");
	_eq(str(confusion.get("sheet", "")), "__test_confusion", "confusion sheet id");
	_eq(str(confusion.get("element_id", "")), "b", "confusion element id");
	var accented: Dictionary = QuizLib.find_confused_element(
		"  TSCHÜSS! ", "__test_confusion:a", true, 0.0
	);
	_check(not accented.is_empty(), "confusion normalization handles accents and punctuation");
	_check(
		QuizLib.find_confused_element("tschüss", "__test_confusion:a", true, 0.9).is_empty(),
		"correct answer skips confusion detection"
	);
	_check(
		QuizLib.find_confused_element("", "__test_confusion:a", true, 0.0).is_empty(),
		"empty answer skips confusion detection"
	);
	_check(
		QuizLib.find_confused_element("zzzzzzzz", "__test_confusion:a", true, 0.0).is_empty(),
		"below-threshold answer skips confusion detection"
	);
	_check(
		QuizLib.find_confused_element("hallo", "__test_confusion:a", true, 0.0).is_empty(),
		"current element is skipped by confusion detection"
	);
	#
	Global.current_quiz_question_sens = Global.QUIZ_SENS_DST_SRC;
	var reverse_confusion: Dictionary = QuizLib.find_confused_element(
		"au revoir", "__test_confusion:a", false, 0.0
	);
	_eq(
		str(reverse_confusion.get("element_key", "")),
		"__test_confusion:b",
		"reverse confusion element key"
	);
	_eq(
		str(reverse_confusion.get("word", "")),
		"tschüss",
		"reverse confusion question-side word"
	);
	#
	Global.current_quiz_question_sens = Global.QUIZ_SENS_SRC_DST;
	QuizLib.record_confusion_penalty(confusion, "input");
	_eq(Global.quiz_nb_answers, 0, "penalty does not increment quiz answers");
	_approx(Global.quiz_score, 0.0, "penalty does not change quiz score");
	_eq(
		Tracking.get_tries("__test_confusion", "b", "fr", "de"),
		1,
		"other word gets one tracked try"
	);
	_approx(
		Tracking.get_score("__test_confusion", "b", "fr", "de"),
		0.0,
		"other word gets a low score"
	);
	_eq(
		Tracking.get_tries("__test_confusion", "a", "fr", "de"),
		0,
		"current word is not penalized as confusion"
	);
	var history_text: String = FileAccess.get_file_as_string(
		"user://tracking/history/__test_confusion.jsonl"
	);
	var history_lines: PackedStringArray = history_text.split(
		"\n",
		false
	);
	var last_record: Dictionary = {};
	if not history_lines.is_empty():
		var parsed_line: Variant = JSON.parse_string(history_lines[history_lines.size() - 1]);
		if typeof(parsed_line) == TYPE_DICTIONARY:
			last_record = parsed_line;
	var confusion_meta: Variant = last_record.get("confusion", {});
	_check(
		typeof(confusion_meta) == TYPE_DICTIONARY,
		"confusion penalty stores confusion metadata"
	);
	if typeof(confusion_meta) == TYPE_DICTIONARY:
		_eq(
			str((confusion_meta as Dictionary).get("source_element", "")),
			"a",
			"confusion metadata stores source element"
		);
		_eq(
			str((confusion_meta as Dictionary).get("matched_word", "")),
			"tschüss",
			"confusion metadata stores matched word"
		);
	#
	Tracking.delete_sheet("__test_confusion");
	Global.current_lang_src = old_src;
	Global.current_lang_dst = old_dst;
	Global.current_quiz_element = old_element;
	Global.current_quiz_question_sens = old_sens;
	Global.quiz_all_elements = old_elements;
	Global.quiz_all_element_refs = old_refs;
	Global.quiz_nb_answers = old_answers;
	Global.quiz_score = old_score;
	Global.current_quiz_done_elements = old_done;


func _test_quiz_confusion_message() -> void:
	var old_src: String = Global.current_lang_src;
	var old_dst: String = Global.current_lang_dst;
	var old_element: String = Global.current_quiz_element;
	var old_sens: int = Global.current_quiz_question_sens;
	var old_elements: Dictionary = Global.quiz_all_elements;
	var old_refs: Dictionary = Global.quiz_all_element_refs;
	var old_answers: int = Global.quiz_nb_answers;
	var old_score: float = Global.quiz_score;
	var old_tot: int = Global.quiz_tot_questions;
	var old_current: int = Global.quiz_nb_current_questions;
	var old_start_ms: int = Global.current_quiz_question_start_ms;
	var old_done: Dictionary = Global.current_quiz_done_elements;
	var old_locale: String = Global.ui_locale;
	var old_translation_locale: String = TranslationServer.get_locale();
	#
	Global.current_lang_src = "fr";
	Global.current_lang_dst = "de";
	Global.quiz_all_elements = {
		"__test_confusion_msg:a": {"fr": ["bonjour"], "de": ["hallo"]},
		"__test_confusion_msg:b": {"fr": ["au revoir"], "de": ["tschüss"]},
	};
	Global.quiz_all_element_refs = {
		"__test_confusion_msg:a": {"sheet": "__test_confusion_msg", "element": "a"},
		"__test_confusion_msg:b": {"sheet": "__test_confusion_msg", "element": "b"},
	};
	Global.current_quiz_element = "__test_confusion_msg:a";
	Global.current_quiz_question_sens = Global.QUIZ_SENS_SRC_DST;
	Global.quiz_tot_questions = 10;
	Global.quiz_nb_current_questions = 1;
	Global.current_quiz_question_start_ms = Time.get_ticks_msec();
	Global.quiz_nb_answers = 0;
	Global.quiz_score = 0.0;
	Global.current_quiz_done_elements = {};
	Global.ui_locale = "en";
	TranslationServer.set_locale("en");
	Tracking.delete_sheet("__test_confusion_msg");
	#
	var node: Control = QUIZ_ECRIRE_SCENE.instantiate();
	add_child(node);
	node.current_quiz_state = 1;
	var line_edit: LineEdit = node.get_node("%LineEdit");
	line_edit.text = "tschüss";
	node.next_stage_quiz();
	var label: Label = node.get_node("%Label_Confusion");
	_eq(node.current_quiz_state, 2, "confusion wrong answer moves to feedback state");
	_check(label.visible, "confusion message is visible");
	_check(label.text.contains("au revoir"), "confusion message names the other word");
	_check(label.text.contains("another word"), "confusion message explains the confusion");
	_check(Global.quiz_score < 0.5, "confused answer is not scored as correct");
	_eq(Global.quiz_nb_answers, 1, "confused answer counts once in quiz answers");
	_eq(
		Tracking.get_tries("__test_confusion_msg", "b", "fr", "de"),
		1,
		"confusion message records other word penalty"
	);
	#
	Global.current_quiz_question_start_ms = Time.get_ticks_msec();
	line_edit.text = "hallo";
	node.current_quiz_state = 1;
	node.next_stage_quiz();
	_check(not label.visible, "correct answer hides confusion message");
	_eq(label.text, "", "confusion message is cleared on non-confusion answer");
	_eq(
		Tracking.get_tries("__test_confusion_msg", "b", "fr", "de"),
		1,
		"correct answer does not penalize another word"
	);
	#
	remove_child(node);
	node.free();
	Tracking.delete_sheet("__test_confusion_msg");
	Global.current_lang_src = old_src;
	Global.current_lang_dst = old_dst;
	Global.current_quiz_element = old_element;
	Global.current_quiz_question_sens = old_sens;
	Global.quiz_all_elements = old_elements;
	Global.quiz_all_element_refs = old_refs;
	Global.quiz_nb_answers = old_answers;
	Global.quiz_score = old_score;
	Global.quiz_tot_questions = old_tot;
	Global.quiz_nb_current_questions = old_current;
	Global.current_quiz_question_start_ms = old_start_ms;
	Global.current_quiz_done_elements = old_done;
	Global.ui_locale = old_locale;
	TranslationServer.set_locale(old_translation_locale);


func _test_quiz_settings_persistence() -> void:
	var had_settings: bool = FileAccess.file_exists(SettingsLib.SETTINGS_PATH);
	var old_settings_text: String = "";
	if had_settings:
		old_settings_text = FileAccess.get_file_as_string(SettingsLib.SETTINGS_PATH);
	var old_src: String = Global.current_lang_src;
	var old_dst: String = Global.current_lang_dst;
	var old_sens: int = Global.quiz_sens;
	var old_type: int = Global.quiz_type;
	var old_tot: int = Global.quiz_tot_questions;
	var old_repetitions: bool = Global.current_quiz_allow_repetitions;
	var old_selected: Array[String] = Global.quiz_selected_fiches.duplicate();
	#
	Global.current_lang_src = "fr";
	Global.current_lang_dst = "de";
	var valid_path: String = _tmp_sheet("__test_persist_valid", {
		"e1": {"importance": {"default": 0.5}, "fr": ["bonjour"], "de": ["hallo"]},
	});
	var compatible_both: String = _tmp_sheet_with_langs(
		"__test_persist_fr_de_es",
		["fr", "de", "es"],
		{"e1": {"importance": {"default": 0.5}, "fr": ["oui"], "de": ["ja"],
			"es": ["sí"]}}
	);
	var incompatible_path: String = _tmp_sheet_with_langs(
		"__test_persist_fr_es",
		["fr", "es"],
		{"e1": {"importance": {"default": 0.5}, "fr": ["merci"], "es": ["gracias"]}}
	);
	var malformed_path: String = Global.dir_custom_fiches + "__test_persist_malformed.json";
	var malformed_file: FileAccess = FileAccess.open(malformed_path, FileAccess.WRITE);
	malformed_file.store_string("{broken");
	malformed_file.close();
	Lib.forget_fiche(malformed_path);
	var missing_path: String = Global.dir_custom_fiches + "__test_persist_missing.json";
	#
	var sanitized: Array[String] = QuizLib.sanitize_selected_fiches(
		[valid_path, valid_path, incompatible_path, malformed_path, missing_path, compatible_both],
		"fr",
		"de"
	);
	_eq(sanitized.size(), 2, "sanitize keeps only valid compatible sheets");
	_check(valid_path in sanitized, "sanitize keeps valid sheet");
	_check(compatible_both in sanitized, "sanitize keeps multi-language compatible sheet");
	_check(not incompatible_path in sanitized, "sanitize drops incompatible sheet");
	_check(not missing_path in sanitized, "sanitize drops missing sheet");
	_check(not malformed_path in sanitized, "sanitize drops malformed sheet");
	_remove_sheet(malformed_path);
	#
	Global.quiz_sens = Global.QUIZ_SENS_DST_SRC;
	Global.quiz_type = Global.QUIZ_TYPE_CARTES;
	Global.quiz_tot_questions = 20;
	Global.current_quiz_allow_repetitions = true;
	Global.quiz_selected_fiches = [valid_path, valid_path, incompatible_path, missing_path];
	SettingsLib.save_settings();
	var raw: Variant = JSON.parse_string(
		FileAccess.get_file_as_string(SettingsLib.SETTINGS_PATH)
	);
	_check(typeof(raw) == TYPE_DICTIONARY, "settings file contains a JSON object");
	var saved_data: Dictionary = raw if typeof(raw) == TYPE_DICTIONARY else {};
	_eq(int(saved_data.get("quiz_sens", -1)), Global.QUIZ_SENS_DST_SRC, "saved quiz sens");
	_eq(int(saved_data.get("quiz_type", -1)), Global.QUIZ_TYPE_CARTES, "saved quiz type");
	_eq(int(saved_data.get("quiz_tot_questions", -1)), 20, "saved quiz question count");
	_check(
		bool(saved_data.get("current_quiz_allow_repetitions", false)),
		"saved quiz repetitions flag"
	);
	var saved_selected: Array = saved_data.get("quiz_selected_fiches", []);
	_eq(saved_selected.size(), 1, "saved selection is deduplicated and sanitized");
	_eq(str(saved_selected[0]), valid_path, "saved selection keeps valid sheet");
	#
	Global.quiz_sens = Global.QUIZ_SENS_BOTH;
	Global.quiz_type = Global.QUIZ_TYPE_INPUT;
	Global.quiz_tot_questions = 5;
	Global.current_quiz_allow_repetitions = false;
	Global.quiz_selected_fiches = [];
	SettingsLib.load_settings();
	_eq(Global.quiz_sens, Global.QUIZ_SENS_DST_SRC, "loaded quiz sens");
	_eq(Global.quiz_type, Global.QUIZ_TYPE_CARTES, "loaded quiz type");
	_eq(Global.quiz_tot_questions, 20, "loaded quiz question count");
	_check(Global.current_quiz_allow_repetitions, "loaded quiz repetitions flag");
	_eq(Global.quiz_selected_fiches.size(), 1, "loaded selection size");
	_eq(Global.quiz_selected_fiches[0], valid_path, "loaded selection keeps valid sheet");
	#
	# Simulate switching the language pair in settings.json without re-saving.
	var changed_langs: Dictionary = saved_data.duplicate(true);
	changed_langs["lang_src"] = "fr";
	changed_langs["lang_dst"] = "es";
	changed_langs["quiz_selected_fiches"] = [
		valid_path,
		compatible_both,
		incompatible_path,
		missing_path,
	];
	Lib.save_json_file(SettingsLib.SETTINGS_PATH, changed_langs);
	Global.quiz_selected_fiches = [];
	SettingsLib.load_settings();
	_eq(Global.current_lang_src, "fr", "language change kept source language");
	_eq(Global.current_lang_dst, "es", "language change applied destination language");
	_eq(Global.quiz_selected_fiches.size(), 2, "language change keeps compatible sheets");
	_check(
		compatible_both in Global.quiz_selected_fiches,
		"language change keeps multi-language sheet"
	);
	_check(
		incompatible_path in Global.quiz_selected_fiches,
		"language change keeps newly compatible sheet"
	);
	_check(
		not valid_path in Global.quiz_selected_fiches,
		"language change drops now-incompatible sheet"
	);
	#
	# Old settings file without the new quiz keys must still load.
	Lib.save_json_file(SettingsLib.SETTINGS_PATH, {
		"lang_src": "fr",
		"lang_dst": "de",
		"ui_locale": "fr",
		"ui_theme": "light",
		"quiz_sens": Global.QUIZ_SENS_BOTH,
		"quiz_type": Global.QUIZ_TYPE_INPUT,
		"quiz_tot_questions": 10,
	});
	Global.current_lang_src = "fr";
	Global.current_lang_dst = "de";
	Global.current_quiz_allow_repetitions = false;
	Global.quiz_selected_fiches = [valid_path];
	SettingsLib.load_settings();
	_eq(Global.quiz_selected_fiches.size(), 0, "old settings defaults selection to empty");
	_check(
		not Global.current_quiz_allow_repetitions,
		"old settings keeps repetitions default"
	);
	#
	# Corrupted settings must not crash and must leave the state untouched.
	var corrupt_file: FileAccess = FileAccess.open(SettingsLib.SETTINGS_PATH, FileAccess.WRITE);
	corrupt_file.store_string("{not valid json");
	corrupt_file.close();
	Global.quiz_selected_fiches = [valid_path];
	SettingsLib.load_settings();
	_eq(Global.quiz_selected_fiches.size(), 1, "corrupt settings leaves selection untouched");
	#
	# PrepareQuiz must persist every quiz option and sheet mutation.
	Global.current_lang_src = "fr";
	Global.current_lang_dst = "de";
	Global.quiz_sens = Global.QUIZ_SENS_BOTH;
	Global.quiz_type = Global.QUIZ_TYPE_INPUT;
	Global.quiz_tot_questions = 10;
	Global.current_quiz_allow_repetitions = false;
	Global.quiz_selected_fiches = [];
	SettingsLib.save_settings();
	var prepare: Control = PREPARE_QUIZ_SCENE.instantiate();
	add_child(prepare);
	prepare._on_ajout_fiche_menu_on_fiche_selected(valid_path);
	var prepare_data: Dictionary = _load_settings_dict();
	var prepare_selected: Array = prepare_data.get("quiz_selected_fiches", []);
	_check(valid_path in prepare_selected, "PrepareQuiz saves added sheet");
	_eq(
		prepare.get_node("%TextNbSheets").text,
		tr("Selected sheets: %d") % 1,
		"PrepareQuiz updates selected count after add"
	);
	var ajout_menu: Control = prepare.get_node("%AjoutFicheMenu");
	ajout_menu.refresh_list();
	var scroll: ScrollContainer = ajout_menu.get_node("%ScrollContainer");
	var bt_container: Node = ajout_menu.get_node("%FichesBtContainer");
	var added_bt: BoutonAjoutFicheQuiz = null;
	for child in bt_container.get_children():
		if child is BoutonAjoutFicheQuiz and child.fiche_path == valid_path:
			added_bt = child;
			break;
	_check(added_bt != null, "AjoutsFichesQuiz creates a row for the selected sheet");
	_check(scroll != null, "AjoutsFichesQuiz has a scroll container");
	if added_bt != null:
		_check(added_bt.is_selected, "AjoutsFichesQuiz marks selected sheet");
		_check(
			added_bt.mouse_filter == Control.MOUSE_FILTER_PASS,
			"AjoutsFichesQuiz row passes scroll input"
		);
		_check(
			(added_bt.get_node("%Button") as Button).mouse_filter == Control.MOUSE_FILTER_IGNORE,
			"AjoutsFichesQuiz row button does not block scrolling"
		);
		added_bt._on_button_pressed();
		prepare_data = _load_settings_dict();
		prepare_selected = prepare_data.get("quiz_selected_fiches", []);
		_check(not valid_path in prepare_selected, "PrepareQuiz saves removed sheet");
		_eq(
			prepare.get_node("%TextNbSheets").text,
			tr("Selected sheets: %d") % 0,
			"PrepareQuiz updates selected count after removal"
		);
	var attempted_paths: Array[String] = [valid_path, valid_path];
	prepare._on_attempted_lessons_selected(attempted_paths);
	prepare_data = _load_settings_dict();
	prepare_selected = prepare_data.get("quiz_selected_fiches", []);
	_eq(prepare_selected.size(), 1, "PrepareQuiz saves attempted lesson sheets once");
	_eq(str(prepare_selected[0]), valid_path, "PrepareQuiz persisted attempted sheet path");
	prepare._on_chk_allow_repetitions_toggled(true);
	prepare_data = _load_settings_dict();
	_check(
		bool(prepare_data.get("current_quiz_allow_repetitions", false)),
		"PrepareQuiz saves repetitions flag"
	);
	prepare._on_opt_sens_item_selected(Global.QUIZ_SENS_BOTH);
	prepare._on_opt_type_item_selected(Global.QUIZ_TYPE_CARTES);
	prepare._on_opt_nb_qts_item_selected(2);
	prepare_data = _load_settings_dict();
	_eq(int(prepare_data.get("quiz_sens", -1)), Global.QUIZ_SENS_BOTH, "option saves sens");
	_eq(int(prepare_data.get("quiz_type", -1)), Global.QUIZ_TYPE_CARTES, "option saves type");
	_eq(int(prepare_data.get("quiz_tot_questions", -1)), 20, "option saves question count");
	#
	remove_child(prepare);
	prepare.free();
	#
	_remove_sheet(valid_path);
	_remove_sheet(compatible_both);
	_remove_sheet(incompatible_path);
	_remove_sheet(malformed_path);
	if had_settings:
		var restore_file: FileAccess = FileAccess.open(
			SettingsLib.SETTINGS_PATH, FileAccess.WRITE
		);
		restore_file.store_string(old_settings_text);
		restore_file.close();
	elif FileAccess.file_exists(SettingsLib.SETTINGS_PATH):
		DirAccess.remove_absolute(SettingsLib.SETTINGS_PATH);
	Global.current_lang_src = old_src;
	Global.current_lang_dst = old_dst;
	Global.quiz_sens = old_sens;
	Global.quiz_type = old_type;
	Global.quiz_tot_questions = old_tot;
	Global.current_quiz_allow_repetitions = old_repetitions;
	Global.quiz_selected_fiches = old_selected;


func _load_settings_dict() -> Dictionary:
	var txt: String = FileAccess.get_file_as_string(SettingsLib.SETTINGS_PATH);
	var parsed: Variant = JSON.parse_string(txt);
	if typeof(parsed) == TYPE_DICTIONARY:
		return parsed;
	return {};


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


# ---------------------------------------------------------------------------
# Statistics module and page
# ---------------------------------------------------------------------------

func _test_stats_history_and_states() -> void:
	var history_path: String = Tracking.HISTORY_DIR.path_join(
		"__stats_test_history.jsonl"
	);
	var state_path: String = Tracking.STATE_DIR.path_join(
		"__stats_test_state.json"
	);
	var corrupt_path: String = Tracking.STATE_DIR.path_join(
		"__stats_test_corrupt.json"
	);
	var history_lines: Array[String] = [
		JSON.stringify({
			"sheet": "__stats_test_sheet",
			"elt": "e1",
			"src": "fr",
			"dst": "de",
			"quiz": "input",
			"score": 0.5,
			"ts": 2000,
			"ms": 1000,
		}),
		"not json",
		"[]",
		JSON.stringify({
			"sheet": "__stats_test_sheet",
			"elt": "e2",
			"src": "fr",
			"dst": "de",
			"quiz": "cards",
			"score": 1.0,
			"ts": 1000,
			"ms": 500,
		}),
	];
	var file: FileAccess = FileAccess.open(history_path, FileAccess.WRITE);
	file.store_string("\n".join(history_lines) + "\n");
	file.close();
	var state_data: Dictionary = {
		"sheet": "__stats_test_sheet",
		"src": "fr",
		"dst": "de",
		"items": {"e1": {"score": 0.5, "tries": 1, "last": []}},
	};
	file = FileAccess.open(state_path, FileAccess.WRITE);
	file.store_string(JSON.stringify(state_data));
	file.close();
	file = FileAccess.open(corrupt_path, FileAccess.WRITE);
	file.store_string("{broken");
	file.close();
	#
	var records: Array[Dictionary] = Lib.load_history_records();
	var matching: Array[Dictionary] = [];
	for record in records:
		if str(record.get("sheet", "")) == "__stats_test_sheet":
			matching.append(record);
	_eq(matching.size(), 2, "history loader keeps valid records");
	if matching.size() == 2:
		_eq(int(matching[0].get("ts", 0)), 1000, "history records sorted ascending");
		_eq(int(matching[1].get("ts", 0)), 2000, "history second record order");
		_eq(str(matching[0].get("elt", "")), "e2", "history first record elt");
	#
	var states: Dictionary = Lib.load_tracking_states();
	var state_key: String = "__stats_test_sheet|fr>de";
	_check(states.has(state_key), "state loader reads valid state file");
	_check(
		not states.has("__stats_test_corrupt|fr>de"),
		"state loader ignores corrupt file"
	);
	if states.has(state_key):
		var loaded_state: Dictionary = states[state_key];
		var items: Dictionary = loaded_state.get("items", {});
		_check(items.has("e1"), "state loader keeps items");
	#
	var filters: Dictionary = Lib.default_stats_filters();
	_eq(str(filters.get("pair", "")), "current", "default filter pair");
	_eq(int(filters.get("period_days", -1)), 0, "default filter period");
	#
	DirAccess.remove_absolute(history_path);
	DirAccess.remove_absolute(state_path);
	DirAccess.remove_absolute(corrupt_path);
	#
	var temp_path: String = _tmp_sheet(
		"__stats_label_sheet",
		{"e1": {"fr": ["bonjour"], "de": ["hallo"]}}
	);
	_eq(
		Lib.resolve_stat_word_label("__stats_label_sheet", "e1", "fr", "de"),
		"bonjour",
		"word label resolves from sheet"
	);
	_remove_sheet(temp_path);


func _test_stats_filters() -> void:
	var day: int = StatsLib.SECONDS_PER_DAY;
	var base: int = 1700000000;
	var records: Array = [
		{
			"sheet": "s1",
			"elt": "w1",
			"src": "fr",
			"dst": "de",
			"quiz": "input",
			"score": 1.0,
			"ts": base,
			"ms": 1000,
		},
		{
			"sheet": "s1",
			"elt": "w2",
			"src": "fr",
			"dst": "de",
			"quiz": "cards",
			"score": 0.0,
			"ts": base + 10 * day,
			"ms": 1000,
		},
		{
			"sheet": "s1",
			"elt": "w1",
			"src": "de",
			"dst": "fr",
			"quiz": "input",
			"score": 0.5,
			"ts": base + 20 * day,
			"ms": 1000,
		},
		{
			"sheet": "s2",
			"elt": "w3",
			"src": "en",
			"dst": "es",
			"quiz": "input",
			"score": 1.0,
			"ts": base + 30 * day,
			"ms": 500,
		},
	];
	var now_ts: int = base + 30 * day + 100;
	var current: Array[Dictionary] = Lib.filter_history_records(
		records,
		"fr",
		"de",
		{"pair": "current"},
		now_ts
	);
	_eq(current.size(), 3, "current pair keeps both directions");
	var recall: Array[Dictionary] = StatsLib.filter_records(
		records,
		"fr",
		"de",
		{"pair": "current", "direction": "src_dst"},
		now_ts
	);
	_eq(recall.size(), 2, "recall direction filters records");
	var recognition: Array[Dictionary] = StatsLib.filter_records(
		records,
		"fr",
		"de",
		{"pair": "current", "direction": "dst_src"},
		now_ts
	);
	_eq(recognition.size(), 1, "recognition direction filters records");
	var typing: Array[Dictionary] = StatsLib.filter_records(
		records,
		"fr",
		"de",
		{"pair": "current", "quiz_type": "input"},
		now_ts
	);
	_eq(typing.size(), 2, "quiz type filter keeps input records");
	var cards: Array[Dictionary] = StatsLib.filter_records(
		records,
		"fr",
		"de",
		{"pair": "current", "quiz_type": "cards"},
		now_ts
	);
	_eq(cards.size(), 1, "quiz type filter keeps cards records");
	var recent: Array[Dictionary] = StatsLib.filter_records(
		records,
		"fr",
		"de",
		{"pair": "current", "period_days": 15},
		now_ts
	);
	_eq(recent.size(), 1, "period filter excludes older records");
	var all_pairs: Array[Dictionary] = StatsLib.filter_records(
		records,
		"fr",
		"de",
		{"pair": "all"},
		now_ts
	);
	_eq(all_pairs.size(), 4, "all pairs keeps every record");
	var all_cards: Array[Dictionary] = StatsLib.filter_records(
		records,
		"fr",
		"de",
		{"pair": "all", "quiz_type": "cards"},
		now_ts
	);
	_eq(all_cards.size(), 1, "all pairs combined with quiz type filter");


func _test_stats_aggregation() -> void:
	var base: int = 1700000000;
	var records: Array = [
		{
			"sheet": "s1",
			"elt": "w1",
			"src": "fr",
			"dst": "de",
			"quiz": "input",
			"score": 1.0,
			"ts": base,
			"ms": 2000,
		},
		{
			"sheet": "s1",
			"elt": "w2",
			"src": "fr",
			"dst": "de",
			"quiz": "input",
			"score": 0.0,
			"ts": base + 100,
			"ms": 4000,
		},
		{
			"sheet": "s1",
			"elt": "w1",
			"src": "de",
			"dst": "fr",
			"quiz": "input",
			"score": 1.0,
			"ts": base + 200,
			"ms": 1000,
		},
		{
			"sheet": "s1",
			"elt": "w2",
			"src": "de",
			"dst": "fr",
			"quiz": "input",
			"score": 1.0,
			"ts": base + 300,
			"ms": 2000,
		},
	];
	var context: Dictionary = {
		"total_words": 10,
		"custom_sheets": 2,
		"lessons_attempted": 1,
		"lessons_total": 3,
		"word_labels": {"s1:w1": "mot1", "s1:w2": "mot2"},
		"now_ts": base + 300,
		"leaderboard_limit": 5,
	};
	var stats: Dictionary = Lib.aggregate_stats_records(
		records,
		"fr",
		"de",
		context
	);
	var overview: Dictionary = stats.get("overview", {});
	_eq(int(overview.get("mastered", -1)), 1, "aggregate mastered words");
	_eq(int(overview.get("in_progress", -1)), 1, "aggregate in progress words");
	_eq(int(overview.get("needs_review", -1)), 0, "aggregate needs review");
	_eq(int(overview.get("never_worked", -1)), 8, "aggregate never worked");
	_eq(int(overview.get("seen_words", -1)), 2, "aggregate seen words");
	_eq(int(overview.get("total_words", -1)), 10, "aggregate total words");
	_approx(float(overview.get("coverage", -1.0)), 0.2, "aggregate coverage");
	_approx(
		float(overview.get("average_mastery", -1.0)),
		0.75,
		"aggregate average mastery"
	);
	_approx(
		float(overview.get("success_rate", -1.0)),
		0.75,
		"aggregate success rate"
	);
	_eq(int(overview.get("answers", -1)), 4, "aggregate answer count");
	_eq(int(overview.get("perfect_answers", -1)), 3, "aggregate perfect answers");
	_eq(int(overview.get("study_ms", -1)), 9000, "aggregate study time");
	_approx(float(overview.get("average_ms", -1.0)), 2250.0, "aggregate avg ms");
	_eq(int(overview.get("sessions", -1)), 1, "aggregate sessions");
	_eq(
		int(overview.get("mastered_this_week", -1)),
		1,
		"aggregate mastered this week"
	);
	_eq(int(overview.get("custom_sheets", -1)), 2, "aggregate custom sheets");
	_eq(int(overview.get("lessons_attempted", -1)), 1, "aggregate lessons done");
	_eq(int(overview.get("lessons_total", -1)), 3, "aggregate lessons total");
	var direction: Dictionary = stats.get("direction", {});
	var recall: Dictionary = direction.get("recall", {});
	var recognition: Dictionary = direction.get("recognition", {});
	_approx(float(recall.get("score", -1.0)), 0.5, "direction recall score");
	_eq(int(recall.get("items", -1)), 2, "direction recall items");
	_eq(int(recall.get("answers", -1)), 2, "direction recall answers");
	_approx(
		float(recognition.get("score", -1.0)),
		1.0,
		"direction recognition score"
	);
	_eq(int(recognition.get("items", -1)), 2, "direction recognition items");
	var curve: Array = stats.get("curve", []);
	_eq(curve.size(), 4, "aggregate curve point count");
	if not curve.is_empty():
		var first: Dictionary = curve[0];
		var last: Dictionary = curve[3];
		_eq(int(first.get("mastered", -1)), 1, "curve first mastered count");
		_eq(int(last.get("mastered", -1)), 1, "curve last mastered count");
		_approx(float(last.get("mastery", -1.0)), 0.75, "curve last mastery");
		_approx(
			float(last.get("success_rate", -1.0)),
			0.75,
			"curve last success rate"
		);
	var direct_curve: Array[Dictionary] = Lib.build_progression_curve(records);
	_eq(direct_curve.size(), 4, "build_progression_curve point count");
	_approx(
		float(direct_curve[direct_curve.size() - 1].get("mastery", -1.0)),
		0.75,
		"build_progression_curve last mastery"
	);
	var half: Array = stats.get("half_mastered", []);
	_eq(half.size(), 1, "half-mastered list count");
	if not half.is_empty():
		var half_entry: Dictionary = half[0];
		_eq(str(half_entry.get("word", "")), "mot2", "half-mastered word");
		_approx(float(half_entry.get("recall", -1.0)), 0.0, "half recall");
		_approx(
			float(half_entry.get("recognition", -1.0)),
			1.0,
			"half recognition"
		);
	var hardest: Array = stats.get("hardest", []);
	_eq(hardest.size(), 2, "hardest list count");
	if not hardest.is_empty():
		var hard_entry: Dictionary = hardest[0];
		_eq(str(hard_entry.get("word", "")), "mot2", "hardest first word");
		_approx(float(hard_entry.get("score", -1.0)), 0.5, "hardest score");
		_eq(int(hard_entry.get("low_count", -1)), 1, "hardest failure count");
	var mastered: Array = stats.get("mastered_words", []);
	_eq(mastered.size(), 2, "mastered words list count");
	if not mastered.is_empty():
		var mastered_entry: Dictionary = mastered[0];
		_eq(str(mastered_entry.get("word", "")), "mot1", "best mastered word");
		_approx(float(mastered_entry.get("score", -1.0)), 1.0, "best score");
	var empty_stats: Dictionary = Lib.aggregate_stats_records(
		[],
		"fr",
		"de",
		{"total_words": 0, "now_ts": base, "word_labels": {}}
	);
	var empty_overview: Dictionary = empty_stats.get("overview", {});
	_eq(int(empty_overview.get("answers", -1)), 0, "empty aggregate answers");
	_eq(int(empty_overview.get("mastered", -1)), 0, "empty aggregate mastered");
	_eq(
		(empty_stats.get("curve", [1]) as Array).size(),
		0,
		"empty aggregate curve"
	);
	_eq(
		(empty_stats.get("half_mastered", [1]) as Array).size(),
		0,
		"empty half list"
	);
	_eq(
		(empty_stats.get("hardest", [1]) as Array).size(),
		0,
		"empty hardest list"
	);
	_eq(
		(empty_stats.get("mastered_words", [1]) as Array).size(),
		0,
		"empty mastered list"
	);


func _test_lesson_stats() -> void:
	var stats: Dictionary = Lib.build_lesson_stats("fr", "de");
	_check(int(stats.get("lessons_total", 0)) > 0, "lesson stats total lessons");
	_check(int(stats.get("exercises_total", 0)) > 0, "lesson stats total exercises");
	_check(int(stats.get("sheets_total", 0)) > 0, "lesson stats total lesson sheets");
	_check(stats.has("exercise_curve"), "lesson stats exercise curve");
	_check(stats.has("lessons_mastered"), "lesson stats mastered lessons");
	_check(stats.has("exercise_mastery"), "lesson stats exercise mastery");
	#
	var lesson: String = "__stats_lesson";
	CourseProgress.delete_lesson(lesson, "xx", "yy");
	CourseProgress.record_exercise(lesson, "s1", "e1", "xx", "yy", 1.0, 120);
	var records: Array[Dictionary] = CourseProgress.load_history_records("xx", "yy");
	var found: Dictionary = {};
	for record in records:
		if str(record.get("lesson", "")) == lesson:
			found = record;
			break;
	_check(not found.is_empty(), "course history loader finds recorded exercise");
	_approx(float(found.get("score", -1.0)), 1.0, "course history score");
	_eq(int(found.get("ms", -1)), 120, "course history duration");
	CourseProgress.delete_lesson(lesson, "xx", "yy");


func _test_stats_page_and_templates() -> void:
	var old_locale: String = Global.ui_locale;
	var old_translation: String = TranslationServer.get_locale();
	var old_src: String = Global.current_lang_src;
	var old_dst: String = Global.current_lang_dst;
	Global.ui_locale = "en";
	TranslationServer.set_locale("en");
	Global.current_lang_src = "fr";
	Global.current_lang_dst = "de";
	#
	var card: StatsCard = STATS_CARD_SCENE.instantiate() as StatsCard;
	card.card_title = "Mastered";
	card.setup_value("42", "detail");
	add_child(card);
	_eq(
		(card.get_node("%TitleLabel") as Label).text,
		"Mastered",
		"card title applied"
	);
	_eq((card.get_node("%ValueLabel") as Label).text, "42", "card value applied");
	_eq(
		(card.get_node("%DetailLabel") as Label).text,
		"detail",
		"card detail applied"
	);
	remove_child(card);
	card.free();
	#
	var row: StatsWordRow = STATS_WORD_ROW_SCENE.instantiate() as StatsWordRow;
	row.setup("Haus", "2 tries", 0.8, "80 %", true);
	add_child(row);
	_eq(
		(row.get_node("%WordLabel") as Label).text,
		"Haus",
		"word row label applied"
	);
	_eq(
		(row.get_node("%ScoreLabel") as Label).text,
		"80 %",
		"word row score applied"
	);
	_approx(
		(row.get_node("%ProgressBar") as ProgressBar).value,
		80.0,
		"word row progress applied"
	);
	remove_child(row);
	row.free();
	#
	var curve: StatsCurve = STATS_CURVE_SCENE.instantiate() as StatsCurve;
	curve.set_curve([{
		"ts": 1,
		"answers": 1,
		"mastered": 1,
		"mastery": 0.5,
		"success_rate": 1.0,
	}], 4);
	add_child(curve);
	_check(
		(curve.get_node("%Legend") as HBoxContainer).visible,
		"curve legend visible with points"
	);
	_check(
		not (curve.get_node("%EmptyLabel") as Label).visible,
		"curve empty label hidden with points"
	);
	_check(
		(curve.get_node("%LegendMasteredLabel") as Label).text.contains("1"),
		"curve legend shows mastered count"
	);
	curve.set_curve([], 0);
	_check(
		not (curve.get_node("%Legend") as HBoxContainer).visible,
		"curve legend hidden without points"
	);
	_check(
		(curve.get_node("%EmptyLabel") as Label).visible,
		"curve empty label visible without points"
	);
	remove_child(curve);
	curve.free();
	#
	var rates_template: StatsCurve = STATS_CURVE_SCENE.instantiate() as StatsCurve;
	rates_template.show_mastered = false;
	rates_template.show_mastery = true;
	rates_template.show_success = true;
	rates_template.set_curve([{
		"ts": 1,
		"answers": 1,
		"mastered": 3,
		"mastery": 0.5,
		"success_rate": 1.0,
	}], 0);
	add_child(rates_template);
	_check(
		not (rates_template.get_node("%MasteredItem") as HBoxContainer).visible,
		"curve hides disabled mastered legend item"
	);
	_check(
		(rates_template.get_node("%MasteryItem") as HBoxContainer).visible,
		"curve shows enabled mastery legend item"
	);
	_check(
		(rates_template.get_node("%SuccessItem") as HBoxContainer).visible,
		"curve shows enabled success legend item"
	);
	remove_child(rates_template);
	rates_template.free();
	#
	var page: Control = STATS_SCENE.instantiate();
	add_child(page);
	_eq(
		(page.get_node("%PageTitle") as Label).text,
		"Statistics",
		"stats page title translated"
	);
	_eq(
		(page.get_node("%OverviewGrid") as GridContainer).get_child_count(),
		12,
		"stats page overview card count"
	);
	_eq(
		(page.get_node("%LessonsGrid") as GridContainer).get_child_count(),
		8,
		"stats page lesson card count"
	);
	_check(
		page.get_node("%ExerciseCurve") is StatsCurve,
		"stats page uses exercise curve template"
	);
	_check(
		page.get_node("%StatsCurve") is StatsCurve,
		"stats page uses curve template"
	);
	_check(
		page.get_node("%RatesCurve") is StatsCurve,
		"stats page uses separate rates curve template"
	);
	var scroll: ScrollContainer = page.get_node(
		"MarginContainer/ScrollContainer"
	) as ScrollContainer;
	_eq(
		scroll.horizontal_scroll_mode,
		ScrollContainer.SCROLL_MODE_DISABLED,
		"stats page disables horizontal scroll"
	);
	_eq(
		(page.get_node("%OverviewGrid") as Control).mouse_filter,
		Control.MOUSE_FILTER_IGNORE,
		"stats overview grid lets touch scroll pass through"
	);
	var mastered_card: Control = page.get_node("%CardMastered") as Control;
	_eq(
		mastered_card.mouse_filter,
		Control.MOUSE_FILTER_IGNORE,
		"stats card lets touch scroll pass through"
	);
	_eq(
		(mastered_card.get_node("%TitleLabel") as Label).mouse_filter,
		Control.MOUSE_FILTER_IGNORE,
		"stats card label lets touch scroll pass through"
	);
	_eq(
		(page.get_node("%StatsCurve") as Control).mouse_filter,
		Control.MOUSE_FILTER_IGNORE,
		"stats curve lets touch scroll pass through"
	);
	var pair_option: OptionButton = page.get_node("%OptPair") as OptionButton;
	_check(
		pair_option.mouse_filter != Control.MOUSE_FILTER_IGNORE,
		"stats filter option remains interactive"
	);
	_eq(pair_option.item_count, 2, "stats page pair filter item count");
	_eq(
		pair_option.get_item_text(0),
		"Current language pair",
		"stats page pair filter translated"
	);
	_check(
		not pair_option.fit_to_longest_item,
		"stats page option buttons do not grow to longest item"
	);
	pair_option.selected = 1;
	page._on_opt_pair_item_selected(1);
	_check(
		(page.get_node("%HalfMasteredList") is VBoxContainer),
		"stats page list container exists"
	);
	var empty_stats: Dictionary = Lib.aggregate_stats_records(
		[],
		"fr",
		"de",
		{
			"total_words": 0,
			"custom_sheets": 0,
			"lessons_attempted": 0,
			"lessons_total": 0,
			"word_labels": {},
		}
	);
	page._apply_stats(empty_stats);
	_check(
		(page.get_node("%NoDataHint") as Label).visible,
		"stats page shows empty hint without data"
	);
	var row_stats: Dictionary = empty_stats.duplicate(true);
	row_stats["half_mastered"] = [{
		"word": "Haus",
		"score": 0.5,
		"recall": 0.5,
		"recognition": 0.5,
	}];
	page._apply_stats(row_stats);
	var half_list: VBoxContainer = page.get_node("%HalfMasteredList") as VBoxContainer;
	_eq(half_list.get_child_count(), 1, "stats page populates word rows");
	var half_row: Control = half_list.get_child(0) as Control;
	_eq(
		half_row.mouse_filter,
		Control.MOUSE_FILTER_IGNORE,
		"dynamic stats word row lets touch scroll pass through"
	);
	_eq(
		(half_row.get_node("%WordLabel") as Label).mouse_filter,
		Control.MOUSE_FILTER_IGNORE,
		"dynamic stats word label lets touch scroll pass through"
	);
	var page_curve: StatsCurve = page.get_node("%StatsCurve") as StatsCurve;
	var page_empty_label: Label = page_curve.get_node("%EmptyLabel") as Label;
	_check(page_empty_label.visible, "stats page curve shows empty state");
	var page_rates_curve: StatsCurve = page.get_node("%RatesCurve") as StatsCurve;
	var rates_empty_label: Label = page_rates_curve.get_node("%EmptyLabel") as Label;
	_check(rates_empty_label.visible, "stats page rates curve shows empty state");
	remove_child(page);
	page.free();
	#
	Global.ui_locale = old_locale;
	TranslationServer.set_locale(old_translation);
	Global.current_lang_src = old_src;
	Global.current_lang_dst = old_dst;


# ---------------------------------------------------------------------------
# Quiz keyboard-only flow
# ---------------------------------------------------------------------------

func _focus_is(node: Node) -> bool:
	var control: Control = node as Control;
	if control == null:
		return false;
	return get_viewport().gui_get_focus_owner() == control;


func _test_quiz_cap_warning() -> void:
	var old_src: String = Global.current_lang_src;
	var old_dst: String = Global.current_lang_dst;
	var old_selected: Array[String] = Global.quiz_selected_fiches;
	var profile_exists: bool = FileAccess.file_exists(AssessmentLibScript.PROFILE_PATH);
	var profile_text: String = (
		FileAccess.get_file_as_string(AssessmentLibScript.PROFILE_PATH)
		if profile_exists else ""
	);
	Global.current_lang_src = "fr";
	Global.current_lang_dst = "de";
	AssessmentLibScript.set_user_score("fr", "de", 100.0);
	Global.quiz_selected_fiches = [];
	var prepare: Control = PREPARE_QUIZ_SCENE.instantiate();
	add_child(prepare);
	var cap_warning: Label = prepare.get_node("%CapWarningLabel") as Label;
	_check(cap_warning.visible, "PrepareQuiz displays non-blocking cap warning");
	var cap_progress: Dictionary = LessonPlanLibScript.evaluate_progression("fr", "de");
	_check(
		cap_warning.text.contains(str(cap_progress.get("cap_lesson_title", ""))),
		"PrepareQuiz cap warning explains score cap"
	);
	_check(
		not (prepare.get_node("%PopUpNoFicheSelected") as Control).visible,
		"PrepareQuiz opens without cap blocking popup"
	);
	prepare.call("_on_bt_start_quiz_pressed");
	_check(
		(prepare.get_node("%PopUpNoFicheSelected") as Control).visible,
		"PrepareQuiz still warns when no sheet is selected"
	);
	_check(
		not (prepare.get_node("%Label") as Label).text.contains(
			str(cap_progress.get("cap_lesson_title", ""))
		),
		"PrepareQuiz cap no longer replaces the no-sheet warning"
	);
	remove_child(prepare);
	prepare.free();
	Global.quiz_selected_fiches = old_selected;
	Global.current_lang_src = old_src;
	Global.current_lang_dst = old_dst;
	SettingsLib.save_settings();
	AssessmentLibScript._ensure_dir();
	if profile_exists:
		var pf: FileAccess = FileAccess.open(
			AssessmentLibScript.PROFILE_PATH,
			FileAccess.WRITE
		);
		pf.store_string(profile_text);
		pf.close();
	elif FileAccess.file_exists(AssessmentLibScript.PROFILE_PATH):
		DirAccess.remove_absolute(AssessmentLibScript.PROFILE_PATH);


func _test_quiz_keyboard_flow() -> void:
	var old_src: String = Global.current_lang_src;
	var old_dst: String = Global.current_lang_dst;
	var old_selected: Array[String] = Global.quiz_selected_fiches;
	var old_allow_repetitions: bool = Global.current_quiz_allow_repetitions;
	var old_quiz_type: int = Global.quiz_type;
	var old_quiz_sens: int = Global.quiz_sens;
	var old_total: int = Global.quiz_tot_questions;
	var old_score: float = Global.quiz_score;
	var old_current: int = Global.quiz_nb_current_questions;
	var old_answers: int = Global.quiz_nb_answers;
	var old_element: String = Global.current_quiz_element;
	var old_question_sens: int = Global.current_quiz_question_sens;
	var old_all_elements: Dictionary = Global.quiz_all_elements;
	var old_refs: Dictionary = Global.quiz_all_element_refs;
	var old_available: Array[String] = Global.current_quiz_availables_elements;
	var old_done: Dictionary = Global.current_quiz_done_elements;
	#
	Global.current_lang_src = "fr";
	Global.current_lang_dst = "de";
	Global.current_quiz_allow_repetitions = false;
	Global.quiz_tot_questions = 2;
	Global.quiz_sens = Global.QUIZ_SENS_SRC_DST;
	var sheet_id: String = "__test_keyboard_quiz";
	var path: String = _tmp_sheet(sheet_id, {
		"e1": {"importance": {"default": 0.5}, "fr": ["bonjour"], "de": ["hallo"]},
		"e2": {"importance": {"default": 0.5}, "fr": ["chat"], "de": ["Katze"]},
	});
	Global.quiz_selected_fiches = [path];
	Tracking.delete_sheet(sheet_id);
	#
	Global.quiz_type = Global.QUIZ_TYPE_INPUT;
	var ecrire: Control = QUIZ_ECRIRE_SCENE.instantiate();
	add_child(ecrire);
	_check(
		_focus_is(ecrire.get_node("%Bt_Start_quiz")),
		"input quiz focuses start button before starting"
	);
	ecrire._on_bt_start_quiz_pressed();
	_eq(int(ecrire.current_quiz_state), 1, "input quiz starts on first question");
	_check(
		_focus_is(ecrire.get_node("%LineEdit")),
		"input quiz focuses line edit on new question"
	);
	var line_edit: LineEdit = ecrire.get_node("%LineEdit") as LineEdit;
	var expected_answer: String = (
		"hallo" if Global.current_quiz_element.ends_with(":e1") else "Katze"
	);
	line_edit.text = expected_answer;
	ecrire._on_line_edit_text_submitted(expected_answer);
	_eq(int(ecrire.current_quiz_state), 2, "text_submitted validates one step");
	_check(
		_focus_is(ecrire.get_node("%Bt_Next_Question")),
		"input quiz focuses next button after answer"
	);
	ecrire._on_line_edit_text_submitted(expected_answer);
	_eq(
		int(ecrire.current_quiz_state),
		2,
		"repeated submit does not double-advance"
	);
	ecrire._on_bt_next_question_pressed();
	_eq(int(ecrire.current_quiz_state), 1, "next button goes to next question");
	_check(
		_focus_is(ecrire.get_node("%LineEdit")),
		"focus returns to line edit on next question"
	);
	remove_child(ecrire);
	ecrire.free();
	#
	Global.quiz_type = Global.QUIZ_TYPE_CARTES;
	var cartes: Control = QUIZ_CARTES_SCENE.instantiate();
	add_child(cartes);
	_check(
		_focus_is(cartes.get_node("%Bt_start_quiz")),
		"cards quiz focuses start button before starting"
	);
	cartes._on_bt_start_quiz_pressed();
	_eq(int(cartes.current_quiz_state), 1, "cards quiz starts on first card");
	_check(
		_focus_is(cartes.get_node("%Card1")),
		"cards quiz focuses first card"
	);
	(cartes.get_node("%Card1") as Control).emit_signal("pressed");
	_eq(int(cartes.current_quiz_state), 2, "first card reveals translation");
	_check(
		_focus_is(cartes.get_node("%Card2")),
		"cards quiz focuses translation card"
	);
	(cartes.get_node("%Card2") as Control).emit_signal("pressed");
	_eq(int(cartes.current_quiz_state), 3, "second card reveals rating buttons");
	_check(
		_focus_is(cartes.get_node("%Bt_0")),
		"cards quiz focuses first rating button"
	);
	(cartes.get_node("%Bt_5") as Button).emit_signal("pressed");
	_eq(int(cartes.current_quiz_state), 1, "rating advances to next card");
	_check(
		_focus_is(cartes.get_node("%Card1")),
		"focus returns to first card on next question"
	);
	remove_child(cartes);
	cartes.free();
	#
	Global.quiz_type = Global.QUIZ_TYPE_INPUT;
	Global.quiz_score = 1.0;
	Global.quiz_nb_answers = 1;
	var result: Control = QUIZ_RESULT_SCENE.instantiate();
	add_child(result);
	_check(
		_focus_is(result.get_node("%Bt_redo_Quiz"))
		or _focus_is(result.get_node("%Bt_lesson_suggestion")),
		"quiz result focuses restart or lesson suggestion button"
	);
	remove_child(result);
	result.free();
	#
	var prepare: Control = PREPARE_QUIZ_SCENE.instantiate();
	add_child(prepare);
	_check(
		_focus_is(prepare.get_node("%BtStartQuiz")),
		"prepare quiz focuses start button"
	);
	remove_child(prepare);
	prepare.free();
	#
	_remove_sheet(path);
	Tracking.delete_sheet(sheet_id);
	Global.current_lang_src = old_src;
	Global.current_lang_dst = old_dst;
	Global.quiz_selected_fiches = old_selected;
	Global.current_quiz_allow_repetitions = old_allow_repetitions;
	Global.quiz_type = old_quiz_type;
	Global.quiz_sens = old_quiz_sens;
	Global.quiz_tot_questions = old_total;
	Global.quiz_score = old_score;
	Global.quiz_nb_current_questions = old_current;
	Global.quiz_nb_answers = old_answers;
	Global.current_quiz_element = old_element;
	Global.current_quiz_question_sens = old_question_sens;
	Global.quiz_all_elements = old_all_elements;
	Global.quiz_all_element_refs = old_refs;
	Global.current_quiz_availables_elements = old_available;
	Global.current_quiz_done_elements = old_done;


# ---------------------------------------------------------------------------
# Focused progression
# ---------------------------------------------------------------------------

func _test_progression_data() -> void:
	var old_src: String = Global.current_lang_src;
	var old_dst: String = Global.current_lang_dst;
	Global.current_lang_src = "fr";
	Global.current_lang_dst = "de";
	var sheet_id: String = "__test_progression_data";
	var path: String = _tmp_sheet(sheet_id, {
		"e1": {
			"importance": {"default": 0.5},
			"fr": ["bonjour"],
			"de": ["hallo"],
		},
		"e2": {
			"importance": {"default": 0.5},
			"fr": ["au revoir"],
			"de": ["tschüss"],
		},
		"e3": {
			"importance": {"default": 0.5},
			"fr": ["merci"],
			"de": ["danke"],
		},
	});
	Tracking.delete_sheet(sheet_id);
	Tracking.record_answer(sheet_id, "e1", "fr", "de", "input", 1.0, 1000);
	Tracking.record_answer(sheet_id, "e1", "fr", "de", "input", 0.5, 1200);
	Tracking.record_answer(sheet_id, "e1", "de", "fr", "cards", 1.0, 800);
	Tracking.record_answer(sheet_id, "e2", "fr", "de", "input", 0.0, 500);
	Tracking.record_answer(
		sheet_id,
		"e2",
		"fr",
		"de",
		"input",
		0.2,
		600,
		{
			"confusion": {
				"source_sheet": sheet_id,
				"source_element": "e1",
				"source_word": "bonjour",
				"matched_word": "au revoir",
			},
		}
	);
	#
	var sheet_progress: Dictionary = Lib.build_sheet_progression(path, "fr", "de");
	_eq(str(sheet_progress.get("type", "")), "sheet", "sheet progression type");
	_eq(str(sheet_progress.get("sheet_id", "")), sheet_id, "sheet progression id");
	_eq((sheet_progress.get("words", []) as Array).size(), 3, "sheet progression word count");
	var sheet_overview: Dictionary = sheet_progress.get("overview", {});
	_eq(int(sheet_overview.get("answers", 0)), 5, "sheet progression answer count");
	_check(not (sheet_progress.get("curve", []) as Array).is_empty(), "sheet progression has curve");
	var words: Array = sheet_progress.get("words", []);
	var first_word: Dictionary = words[0] if not words.is_empty() else {};
	_check(bool(first_word.get("has_data", false)), "sheet progression marks seen word");
	_eq(int(first_word.get("tries", 0)), 3, "sheet progression word tries");
	var third_word: Dictionary = words[2] if words.size() > 2 else {};
	_check(not bool(third_word.get("has_data", true)), "sheet progression marks unseen word");
	#
	var word_progress: Dictionary = Lib.build_word_progression(path, "e1", "fr", "de");
	_eq(str(word_progress.get("type", "")), "word", "word progression type");
	_eq(str(word_progress.get("word", "")), "bonjour", "word progression label");
	_eq(str(word_progress.get("translation", "")), "hallo", "word progression translation");
	var word_overview: Dictionary = word_progress.get("overview", {});
	_eq(int(word_overview.get("answers", 0)), 3, "word progression answer count");
	var direction: Dictionary = word_progress.get("direction", {});
	var recall: Dictionary = direction.get("recall", {});
	var recognition: Dictionary = direction.get("recognition", {});
	_eq(int(recall.get("answers", 0)), 2, "word progression recall answers");
	_eq(int(recognition.get("answers", 0)), 1, "word progression recognition answers");
	_eq((word_progress.get("recent", []) as Array).size(), 3, "word progression recent answers");
	var confusions: Array = word_progress.get("confusions", []);
	_check(not confusions.is_empty(), "word progression detects confusion");
	if not confusions.is_empty():
		var confusion: Dictionary = confusions[0];
		_check(
			str(confusion.get("word", "")).contains("au revoir"),
			"word progression names confused word"
		);
		_eq(int(confusion.get("count", 0)), 1, "word progression confusion count");
	#
	var curriculum: Dictionary = Lib.load_curriculum("fr", "de");
	var lessons: Array[Dictionary] = Lib.get_curriculum_lessons(curriculum);
	var lesson_progress: Dictionary = Lib.build_lesson_progression(
		lessons[0],
		"fr",
		"de"
	);
	_eq(str(lesson_progress.get("type", "")), "lesson", "lesson progression type");
	_check(lesson_progress.has("mastery"), "lesson progression has overall mastery");
	_check(lesson_progress.has("exercise_mastery"), "lesson progression has exercise mastery");
	_check(lesson_progress.has("sheet_mastery"), "lesson progression has sheet mastery");
	_check(
		not (lesson_progress.get("subtopics", []) as Array).is_empty(),
		"lesson progression has subtopics"
	);
	#
	Tracking.delete_sheet(sheet_id);
	_remove_sheet(path);
	Global.current_lang_src = old_src;
	Global.current_lang_dst = old_dst;


func _test_progression_views_and_review() -> void:
	var old_src: String = Global.current_lang_src;
	var old_dst: String = Global.current_lang_dst;
	var old_locale: String = Global.ui_locale;
	var old_translation_locale: String = TranslationServer.get_locale();
	var old_target: Dictionary = Global.progression_target.duplicate(true);
	var old_return: String = Global.progression_return_scene;
	var old_back: Dictionary = Global.progression_back_target.duplicate(true);
	var old_ouverture: String = Global.ouverture_fiche;
	var old_readonly: bool = Global.ouverture_fiche_readonly;
	var old_page: int = Global.ouverture_fiche_page;
	var old_fiche_return: String = Global.fiche_return_scene;
	var old_selected: Array[String] = Global.quiz_selected_fiches.duplicate();
	var old_score: float = Global.quiz_score;
	var old_answers: int = Global.quiz_nb_answers;
	var old_validation: bool = Global.lesson_validation_active;
	Global.current_lang_src = "fr";
	Global.current_lang_dst = "de";
	Global.ui_locale = "en";
	TranslationServer.set_locale("en");
	var sheet_id: String = "__test_progression_ui";
	var path: String = _tmp_sheet(sheet_id, {
		"e1": {
			"importance": {"default": 0.5},
			"fr": ["bonjour"],
			"de": ["hallo"],
		},
		"e2": {
			"importance": {"default": 0.5},
			"fr": ["au revoir"],
			"de": ["tschüss"],
		},
	});
	Tracking.delete_sheet(sheet_id);
	Tracking.record_answer(sheet_id, "e1", "fr", "de", "input", 1.0, 1000);
	Global.progression_target = {
		"type": "sheet",
		"sheet_path": path,
		"readonly": true,
		"sheet_page": 0,
	};
	Global.progression_return_scene = "res://pages/menu_principal/FichesCustom/Fiche.tscn";
	Global.progression_back_target = {};
	#
	var progression: Control = PROGRESSION_SCENE.instantiate();
	add_child(progression);
	var title: Label = progression.get_node("%PageTitle") as Label;
	_check(title.text.contains(sheet_id), "progression page shows sheet title");
	var detail_list: VBoxContainer = progression.get_node("%DetailList") as VBoxContainer;
	_eq(detail_list.get_child_count(), 2, "sheet progression lists words");
	_check(
		(progression.get_node("%Card1") as StatsCard).visible,
		"progression page shows overview card"
	);
	var row: ProgressionWordRow = detail_list.get_child(0) as ProgressionWordRow;
	row.pressed.emit();
	_eq(
		str(Global.progression_target.get("type", "")),
		"word",
		"word row opens word progression"
	);
	_eq(
		(progression.get_node("%DetailTitle") as Label).text,
		"Frequent confusions",
		"word progression shows confusions section"
	);
	_check(
		not Global.progression_back_target.is_empty(),
		"word progression stores parent progression target"
	);
	progression._on_bt_retour_pressed();
	_eq(
		str(Global.progression_target.get("type", "")),
		"sheet",
		"back from word progression returns to sheet progression"
	);
	_eq(
		(progression.get_node("%DetailList") as VBoxContainer).get_child_count(),
		2,
		"sheet progression restored after back"
	);
	var curriculum: Dictionary = Lib.load_curriculum("fr", "de");
	var lessons: Array[Dictionary] = Lib.get_curriculum_lessons(curriculum);
	var lesson: Dictionary = lessons[0];
	Global.progression_target = {
		"type": "lesson",
		"lesson_id": str(lesson.get("id", "")),
		"course_path": "res://data/cours/fr_de/" + str(lesson.get("course", "")),
		"title": str(lesson.get("title", "")),
	};
	progression._load_current_target();
	_check(
		(progression.get_node("%DetailList") as VBoxContainer).get_child_count() > 0,
		"lesson progression lists subtopics"
	);
	remove_child(progression);
	progression.free();
	#
	Global.ouverture_fiche = path;
	Global.ouverture_fiche_readonly = true;
	Global.ouverture_fiche_page = 0;
	Global.fiche_return_scene = "res://pages/menu_principal/Quiz/Quiz_result.tscn";
	var fiche: Control = FICHE_SCENE.instantiate();
	add_child(fiche);
	var progression_button: Button = fiche.get_node("%Bt_progression") as Button;
	_check(progression_button.visible, "sheet page has progression button");
	_eq(progression_button.text, "View progression", "sheet progression button label");
	_eq(
		(fiche.get_node("%BackLabel") as Label).text,
		"Back to results",
		"sheet back label adapts to return scene"
	);
	var rows: VBoxContainer = fiche.get_node("%Elts_Container") as VBoxContainer;
	_eq(rows.get_child_count(), 2, "sheet page lists elements");
	if rows.get_child_count() > 0:
		var elt_row: EltFiche = rows.get_child(0) as EltFiche;
		_check(elt_row != null, "sheet row uses EltFiche template");
		if elt_row != null:
			_eq(
				elt_row.mouse_filter,
				Control.MOUSE_FILTER_PASS,
				"sheet row keeps touch scroll pass-through"
			);
	remove_child(fiche);
	fiche.free();
	#
	Global.lesson_validation_active = false;
	Global.quiz_selected_fiches = [path];
	Global.quiz_score = 1.0;
	Global.quiz_nb_answers = 1;
	var result: Control = QUIZ_RESULT_SCENE.instantiate();
	add_child(result);
	var review_button: Button = result.get_node("%Bt_review_sheet") as Button;
	_check(review_button.visible, "quiz result shows review sheet for one sheet");
	_eq(review_button.text, "Review sheet", "review sheet button label");
	remove_child(result);
	result.free();
	Global.quiz_selected_fiches = [
		path,
		"res://data/fiches/lesson_fr_de_l_genres.json",
	];
	result = QUIZ_RESULT_SCENE.instantiate();
	add_child(result);
	_check(
		not (result.get_node("%Bt_review_sheet") as Button).visible,
		"quiz result hides review sheet for multiple sheets"
	);
	remove_child(result);
	result.free();
	#
	Tracking.delete_sheet(sheet_id);
	_remove_sheet(path);
	Global.current_lang_src = old_src;
	Global.current_lang_dst = old_dst;
	Global.ui_locale = old_locale;
	TranslationServer.set_locale(old_translation_locale);
	Global.progression_target = old_target;
	Global.progression_return_scene = old_return;
	Global.progression_back_target = old_back;
	Global.ouverture_fiche = old_ouverture;
	Global.ouverture_fiche_readonly = old_readonly;
	Global.ouverture_fiche_page = old_page;
	Global.fiche_return_scene = old_fiche_return;
	Global.quiz_selected_fiches = old_selected;
	Global.quiz_score = old_score;
	Global.quiz_nb_answers = old_answers;
	Global.lesson_validation_active = old_validation;
