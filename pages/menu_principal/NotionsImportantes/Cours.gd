extends Control

const BT_FILE_SCENE: PackedScene = preload("res://pages/menu_principal/NotionsImportantes/ButtonFile.tscn");
const BT_DIR_SCENE: PackedScene = preload("res://pages/menu_principal/NotionsImportantes/ButtonDirectory.tscn");
const UP_ICON: Texture2D = preload("res://res/icons/up.svg");

const MODE_EXPLORER: String = "explorer";
const MODE_ROADMAP: String = "roadmap";

var current_path: PackedStringArray = [];
var current_file: String = "";
var current_mode: String = MODE_ROADMAP;
var roadmap_course: bool = false;
var view_scroll: Dictionary = {"lesson": 0, "explorer": 0, "roadmap": 0};

#
func _ready():
	_load_view_state();
	_setup_mode_option();
	%FileExplorerScroll.get_v_scroll_bar().value_changed.connect(_on_file_scroll_changed);
	%RoadmapScroll.get_v_scroll_bar().value_changed.connect(_on_roadmap_scroll_changed);
	%BottomBar.visible = false;
	#
	if not Global.course_return_path.is_empty():
		current_file = Global.course_return_path;
		Global.course_return_path = "";
		roadmap_course = _is_roadmap_course(current_file);
		update_display();
		_show_lesson_view();
		_restore_scroll("lesson");
		_save_view_state();
	else:
		_show_current_mode();

func _load_view_state() -> void:
	var view: Variant = Global.course_view;
	if typeof(view) != TYPE_DICTIONARY:
		view = Global.DEFAULT_COURSE_VIEW.duplicate(true);
	#
	var mode: String = str(view.get("mode", MODE_ROADMAP));
	current_mode = mode if mode in [MODE_EXPLORER, MODE_ROADMAP] else MODE_ROADMAP;
	#
	var raw_path: Variant = view.get("path", []);
	if typeof(raw_path) == TYPE_ARRAY:
		current_path = PackedStringArray(raw_path);
	else:
		current_path = PackedStringArray();
	#
	var scroll: Variant = view.get("scroll", {});
	if typeof(scroll) == TYPE_DICTIONARY:
		view_scroll = {
			"lesson": maxi(int(scroll.get("lesson", 0)), 0),
			"explorer": maxi(int(scroll.get("explorer", 0)), 0),
			"roadmap": maxi(int(scroll.get("roadmap", 0)), 0),
		};
	else:
		view_scroll = {"lesson": 0, "explorer": 0, "roadmap": 0};
	_validate_path();

func _validate_path() -> void:
	while current_path.size() > 0:
		if DirAccess.dir_exists_absolute(_explorer_dir_path()):
			return;
		current_path.remove_at(current_path.size() - 1);

func _explorer_dir_path() -> String:
	var dir_path: String = "res://data/cours/".path_join(
		Global.current_lang_src + "_" + Global.current_lang_dst
	);
	for part in current_path:
		dir_path = dir_path.path_join(part);
	return dir_path + "/";

func _setup_mode_option() -> void:
	%OptCrtLessonMode.clear();
	%OptCrtLessonMode.add_item(tr("File Explorer"), 0);
	%OptCrtLessonMode.add_item(tr("Learning path"), 1);
	%OptCrtLessonMode.item_selected.connect(_on_mode_selected);
	_update_mode_option();

func _update_mode_option() -> void:
	%OptCrtLessonMode.select(1 if current_mode == MODE_ROADMAP else 0);

func _on_mode_selected(index: int) -> void:
	var new_mode: String = MODE_ROADMAP if index == 1 else MODE_EXPLORER;
	if new_mode == current_mode and current_file.is_empty():
		return;
	current_mode = new_mode;
	current_file = "";
	roadmap_course = false;
	_show_current_mode();

func _show_current_mode() -> void:
	if current_mode == MODE_ROADMAP:
		_show_roadmap();
	else:
		_show_explorer();

func _show_explorer() -> void:
	current_mode = MODE_EXPLORER;
	current_file = "";
	roadmap_course = false;
	_set_navigation_visible(true);
	%FileExplorerScroll.visible = true;
	%RoadmapScroll.visible = false;
	%BottomBar.visible = false;
	_update_path_label();
	_update_mode_option();
	update_display();
	_restore_scroll("explorer");
	_save_view_state();

func _show_roadmap() -> void:
	current_mode = MODE_ROADMAP;
	current_file = "";
	roadmap_course = false;
	_set_navigation_visible(true);
	# The roadmap has its own title; only the explorer needs a path breadcrumb.
	%Path.visible = false;
	%HSeparator2.visible = false;
	%FileExplorerScroll.visible = false;
	%RoadmapScroll.visible = true;
	%BottomBar.visible = false;
	_update_path_label();
	_update_mode_option();
	_build_roadmap();
	_restore_scroll("roadmap");
	_save_view_state();

func _show_lesson_view() -> void:
	_set_navigation_visible(false);
	%FileExplorerScroll.visible = true;
	%RoadmapScroll.visible = false;
	%BottomBar.visible = true;
	_update_path_label();
	_update_mode_option();

func _set_navigation_visible(is_visible: bool) -> void:
	%OptCrtLessonMode.visible = is_visible;
	%Path.visible = is_visible;
	%HSeparator2.visible = is_visible;

func _restore_scroll(key: String) -> void:
	var value: int = int(view_scroll.get(key, 0));
	if key == "roadmap":
		%RoadmapScroll.set_deferred("scroll_vertical", value);
	else:
		%FileExplorerScroll.set_deferred("scroll_vertical", value);

func _on_file_scroll_changed(_value: float) -> void:
	if current_file.is_empty():
		view_scroll["explorer"] = int(%FileExplorerScroll.scroll_vertical);
	else:
		view_scroll["lesson"] = int(%FileExplorerScroll.scroll_vertical);

func _on_roadmap_scroll_changed(_value: float) -> void:
	view_scroll["roadmap"] = int(%RoadmapScroll.scroll_vertical);

func _save_view_state() -> void:
	Global.course_view = {
		"mode": current_mode,
		"path": Array(current_path),
		"scroll": view_scroll.duplicate(true),
	};
	SettingsLib.save_settings();

func _exit_tree() -> void:
	_save_view_state();

#
func on_directory_bt_pressed(directory_name: String):
	current_path.push_back(directory_name);
	current_file = "";
	roadmap_course = false;
	current_mode = MODE_EXPLORER;
	_show_explorer();

#
func on_file_bt_pressed(file_path: String):
	current_file = file_path;
	roadmap_course = false;
	current_mode = MODE_EXPLORER;
	update_display();
	_show_lesson_view();
	_restore_scroll("lesson");
	_save_view_state();

func _on_roadmap_file_pressed(file_path: String):
	current_file = file_path;
	roadmap_course = true;
	current_mode = MODE_ROADMAP;
	update_display();
	_show_lesson_view();
	_restore_scroll("lesson");
	_save_view_state();

func _on_parent_folder_pressed(_content: String = "") -> void:
	if current_path.size() > 0:
		current_path.remove_at(current_path.size() - 1);
		current_file = "";
		roadmap_course = false;
		current_mode = MODE_EXPLORER;
		_show_explorer();

func _is_roadmap_course(course_path: String) -> bool:
	var curriculum: Dictionary = Lib.load_curriculum(Global.current_lang_src, Global.current_lang_dst);
	if curriculum.is_empty():
		return false;
	var lesson: Dictionary = Lib.find_lesson_by_course(
		curriculum,
		course_path,
		Global.current_lang_src,
		Global.current_lang_dst
	);
	return not lesson.is_empty();

func _roadmap_course_title(course_path: String) -> String:
	var curriculum: Dictionary = Lib.load_curriculum(Global.current_lang_src, Global.current_lang_dst);
	if not curriculum.is_empty():
		var lesson: Dictionary = Lib.find_lesson_by_course(
			curriculum,
			course_path,
			Global.current_lang_src,
			Global.current_lang_dst
		);
		if not lesson.is_empty():
			return str(lesson.get("title", course_path.get_file().get_basename().replace("_", " ")));
	return course_path.get_file().get_basename().replace("_", " ");

func _update_path_label() -> void:
	if current_mode == MODE_ROADMAP:
		if not current_file.is_empty() and roadmap_course:
			%Path.text = tr("Roadmap") + ": /" + _roadmap_course_title(current_file);
		else:
			%Path.text = tr("Roadmap") + ":";
	else:
		%Path.text = "/" + "/".join(current_path);

func _mastery_detail(mastery: Dictionary) -> String:
	var coverage: float = float(mastery.get("coverage", 0.0));
	return tr("Coverage: %d %%") % int(round(coverage * 100.0));

func _green_threshold() -> float:
	var mastery_cfg: Dictionary = Tracking.get_config().get("mastery", {});
	return float(mastery_cfg.get("green_threshold", Tracking.DEFAULT_MASTERY_GREEN));

func _lesson_mastery(lesson: Dictionary) -> Dictionary:
	var course: String = str(lesson.get("course", ""));
	var course_path: String = "res://data/cours/%s_%s/%s" % [
		Global.current_lang_src,
		Global.current_lang_dst,
		course
	];
	return Lib.get_course_mastery(
		course_path,
		Global.current_lang_src,
		Global.current_lang_dst
	);

func _build_roadmap() -> void:
	# Cleaning of the current roadmap
	for child in %Roadmap_Container.get_children():
		if child == %RoadmapHintLabel:
			continue;
		child.queue_free();
	#
	# Load the curriculum (the roadmap parcours)
	var curriculum: Dictionary = Lib.load_curriculum(Global.current_lang_src, Global.current_lang_dst);
	#
	# If there are no parcours for this language pair, indicate it and stop here
	if curriculum.is_empty():
		var no_roadmap: Label = Label.new();
		no_roadmap.text = tr("No roadmap for this language pair.");
		no_roadmap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER;
		%Roadmap_Container.add_child(no_roadmap);
		return;
	#
	%RoadmapHintLabel.text = tr("All lessons are available. Practice at your own pace.");
	#
	var units: Variant = curriculum.get("units", []);
	if typeof(units) != TYPE_ARRAY:
		return;
	#
	for raw_unit in units:
		if typeof(raw_unit) != TYPE_DICTIONARY:
			continue;
		var unit: Dictionary = raw_unit;
		var unit_title: Label = Label.new();
		unit_title.text = str(unit.get("title", ""));
		unit_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART;
		unit_title.add_theme_font_size_override("font_size", 22);
		%Roadmap_Container.add_child(unit_title);
		#
		var description: String = str(unit.get("description", ""));
		if not description.is_empty():
			var unit_description: Label = Label.new();
			unit_description.text = description;
			unit_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART;
			unit_description.add_theme_color_override("font_color", Color(0.35, 0.35, 0.35, 1));
			%Roadmap_Container.add_child(unit_description);
		#
		var lessons: Variant = unit.get("lessons", []);
		if typeof(lessons) != TYPE_ARRAY:
			continue;
		for raw_lesson in lessons:
			if typeof(raw_lesson) != TYPE_DICTIONARY:
				continue;
			var lesson: Dictionary = raw_lesson;
			var mastery: Dictionary = _lesson_mastery(lesson);
			#
			var bt: ButtonFile = BT_FILE_SCENE.instantiate();
			var course: String = str(lesson.get("course", ""));
			var course_path: String = "res://data/cours/%s_%s/%s" % [
				Global.current_lang_src,
				Global.current_lang_dst,
				course
			];
			bt.content_return_on_pressed = course_path;
			bt.set_display_text(str(lesson.get("title", course)));
			bt.set_mastery(
				float(mastery.get("score", 0.0)),
				bool(mastery.get("has_data", false)),
				float(mastery.get("coverage", 0.0)),
				_mastery_detail(mastery)
			);
			bt.set_status(_roadmap_status_text(mastery));
			bt.disabled = false;
			bt.bt_pressed.connect(_on_roadmap_file_pressed);
			bt.tooltip_text = _lesson_tooltip(mastery);
			#
			var margin_bt: MarginContainer = MarginContainer.new();
			margin_bt.add_child(bt);
			margin_bt.add_theme_constant_override("margin_left", 15);
			margin_bt.add_theme_constant_override("margin_right", 25);
			margin_bt.add_theme_constant_override("margin_top", 2);
			%Roadmap_Container.add_child(margin_bt);

func _lesson_tooltip(mastery: Dictionary) -> String:
	var threshold_pct: int = int(round(_green_threshold() * 100.0));
	var score_pct: int = int(round(float(mastery.get("score", 0.0)) * 100.0));
	if not bool(mastery.get("has_data", false)):
		return tr("Practice this lesson to build mastery.");
	if float(mastery.get("score", 0.0)) >= _green_threshold():
		return tr("Mastered with %d %%.") % score_pct;
	return tr("Current score: %d %%. Reach %d %% for mastery.") % [score_pct, threshold_pct];

func _roadmap_status_text(mastery: Dictionary) -> String:
	var threshold_pct: int = int(round(_green_threshold() * 100.0));
	var score_pct: int = int(round(float(mastery.get("score", 0.0)) * 100.0));
	var has_data: bool = bool(mastery.get("has_data", false));
	if not has_data:
		return tr("Not practiced yet");
	if float(mastery.get("score", 0.0)) >= _green_threshold():
		return tr("Mastered %d %%") % score_pct;
	return tr("Score %d %% / %d %%") % [score_pct, threshold_pct];

func _lesson_guidance(lesson: Dictionary, curriculum: Dictionary, mastery: Dictionary) -> String:
	var threshold: float = _green_threshold();
	var threshold_pct: int = int(round(threshold * 100.0));
	var score: float = float(mastery.get("score", 0.0));
	var score_pct: int = int(round(score * 100.0));
	var has_data: bool = bool(mastery.get("has_data", false));
	var lesson_id: String = str(lesson.get("id", ""));
	var next_lesson: Dictionary = Lib.get_next_lesson(curriculum, lesson_id);
	#
	if next_lesson.is_empty():
		if not has_data:
			return tr("Do the exercises to complete this final lesson.");
		if score >= threshold:
			return tr("Final lesson complete: %d %% (threshold %d %%). Well done!") % [score_pct, threshold_pct];
		return tr("Current score: %d %%. Keep practicing to reach %d %%.") % [score_pct, threshold_pct];
	#
	if not has_data:
		return tr("Do the exercises to practice this lesson.");
	if score >= 0.95:
		return tr("Near-perfect score: %d %%!") % score_pct;
	if score >= threshold:
		return tr("Good: %d %% (threshold %d %%).") % [score_pct, threshold_pct];
	return tr("Current score: %d %%. Keep practicing to reach %d %%.") % [score_pct, threshold_pct];

func _lesson_status_text(lesson: Dictionary, curriculum: Dictionary, mastery: Dictionary) -> String:
	var score: float = float(mastery.get("score", 0.0));
	var coverage: float = float(mastery.get("coverage", 0.0));
	var has_data: bool = bool(mastery.get("has_data", false));
	var status: String = Tracking.get_mastery_status(score, has_data);
	var parts: PackedStringArray = [];
	parts.append(tr("Score: %d %%") % int(round(score * 100.0)));
	parts.append(tr("Status: %s") % tr(status));
	parts.append(tr("Coverage: %d %%") % int(round(coverage * 100.0)));
	#
	var next_lesson: Dictionary = Lib.get_next_lesson(curriculum, str(lesson.get("id", "")));
	if next_lesson.is_empty():
		parts.append(tr("Final lesson"));
	return " · ".join(parts);

#
func update_display() -> void:
	# Nettoyage
	%Directories_Files_Listing.visible = false;
	%TextContent.visible = false;
	# Affichage du chemin
	_update_path_label();
	#
	for node in %Directories_Files_Listing.get_children():
		node.queue_free();
	#
	if current_file != "":
		%TextContent.text = Lib.load_text_file(current_file);
		%TextContent.visible = true;
		%TextContent.scroll_to_line(0);
		_update_train_button(current_file);
	else:
		_update_train_button("");
		if current_path.size() > 0:
			_add_parent_folder_button();
		var dir_path: String = _explorer_dir_path();
		for dir_elt in Lib.list_files_in_directory(dir_path):
			var dir_elt_split: PackedStringArray = dir_elt.split("/");
			var dir_elt_name: String = dir_elt_split[len(dir_elt_split) - 1];
			#
			if dir_elt.ends_with(".txt"):
				var bt: ButtonFile = BT_FILE_SCENE.instantiate();
				bt.content_return_on_pressed = dir_elt;
				bt.set_display_text(dir_elt_name.substr(0, len(dir_elt_name) - 4).replace("_", " "));
				var mastery: Dictionary = Lib.get_course_mastery(
					dir_elt,
					Global.current_lang_src,
					Global.current_lang_dst
				);
				bt.set_mastery(
					float(mastery.get("score", 0.0)),
					bool(mastery.get("has_data", false)),
					float(mastery.get("coverage", 0.0)),
					_mastery_detail(mastery)
				);
				if bool(mastery.get("has_data", false)):
					bt.set_status(tr("Practice score: %d %%") % int(round(float(mastery.get("score", 0.0)) * 100.0)));
				else:
					bt.set_status(tr("Not practiced yet"));
				bt.bt_pressed.connect(on_file_bt_pressed);
				%Directories_Files_Listing.add_child(bt);
			elif DirAccess.dir_exists_absolute(dir_elt):
				var bt: ButtonDirectory = BT_DIR_SCENE.instantiate();
				bt.content_return_on_pressed = dir_elt_name;
				bt.set_display_text(dir_elt_name.replace("_", " "));
				var mastery: Dictionary = Lib.get_directory_mastery(
					dir_elt,
					Global.current_lang_src,
					Global.current_lang_dst
				);
				bt.set_mastery(
					float(mastery.get("score", 0.0)),
					bool(mastery.get("has_data", false)),
					float(mastery.get("coverage", 0.0)),
					_mastery_detail(mastery)
				);
				bt.bt_pressed.connect(on_directory_bt_pressed);
				%Directories_Files_Listing.add_child(bt);
		%Directories_Files_Listing.visible = true;

func _add_parent_folder_button() -> void:
	var bt: ButtonFile = BT_FILE_SCENE.instantiate();
	bt.content_return_on_pressed = "";
	bt.set_display_text(tr("Parent folder"));
	bt.set_status("");
	bt.get_node("MarginContainer/HBoxContainer/TextureRect").texture = UP_ICON;
	bt.get_node("%KnowledgeDot").visible = false;
	bt.bt_pressed.connect(_on_parent_folder_pressed);
	%Directories_Files_Listing.add_child(bt);

func _update_train_button(course_path: String) -> void:
	%Bt_Entrainer.visible = false;
	%Bt_Entrainer.disabled = false;
	%Bt_Entrainer.text = tr("Practice");
	%BottomBar.visible = false;
	%LessonHintLabel.text = "";
	%LessonStatusLabel.text = "";
	Global.exercise_lesson_id = "";
	Global.exercise_course_path = "";
	Global.exercise_title = "";
	#
	if course_path.is_empty():
		return;
	#
	var curriculum: Dictionary = Lib.load_curriculum(Global.current_lang_src, Global.current_lang_dst);
	if curriculum.is_empty():
		return;
	#
	var lesson: Dictionary = Lib.find_lesson_by_course(
		curriculum,
		course_path,
		Global.current_lang_src,
		Global.current_lang_dst
	);
	if lesson.is_empty():
		return;
	#
	var exercise_data: Dictionary = Lib.load_exercise_data(
		lesson,
		Global.current_lang_src,
		Global.current_lang_dst
	);
	if exercise_data.is_empty():
		return;
	#
	var lesson_id: String = str(lesson.get("id", ""));
	var mastery: Dictionary = _lesson_mastery(lesson);
	#
	%Bt_Entrainer.visible = true;
	%Bt_Entrainer.disabled = false;
	%Bt_Entrainer.text = tr("Practice");
	%BottomBar.visible = true;
	Global.exercise_lesson_id = lesson_id;
	Global.exercise_course_path = course_path;
	Global.exercise_title = str(lesson.get("title", ""));
	%LessonHintLabel.text = _lesson_guidance(lesson, curriculum, mastery);
	%LessonStatusLabel.text = _lesson_status_text(lesson, curriculum, mastery);

func _on_bt_entrainer_pressed() -> void:
	if Global.exercise_lesson_id.is_empty():
		return;
	get_tree().change_scene_to_file("res://pages/menu_principal/Exercices/ExerciceSession.tscn");

#
func _on_bt_retour_pressed() -> void:
	if not current_file.is_empty():
		current_file = "";
		roadmap_course = false;
		_save_view_state();
		_show_current_mode();
	else:
		_save_view_state();
		get_tree().change_scene_to_file("res://pages/menu_principal/MainMenu.tscn");
