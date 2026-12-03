extends Control

const BT_FILE_SCENE: PackedScene = preload("res://pages/menu_principal/NotionsImportantes/ButtonFile.tscn");
const BT_DIR_SCENE: PackedScene = preload("res://pages/menu_principal/NotionsImportantes/ButtonDirectory.tscn");

var current_path: PackedStringArray = [];
var current_file: String = "";

#
func _ready():
	if not Global.course_return_path.is_empty():
		current_file = Global.course_return_path;
		Global.course_return_path = "";
	#
	%Bt_Explorer.text = tr("Explorer");
	%Bt_Roadmap.text = tr("Roadmap");
	%Bt_Explorer.pressed.connect(_show_explorer);
	%Bt_Roadmap.pressed.connect(_show_roadmap);
	%Bt_Entrainer.pressed.connect(_on_bt_entrainer_pressed);
	update_display();
	_build_roadmap();

#
func on_directory_bt_pressed(directory_name: String):
	current_path.push_back(directory_name);
	update_display();

#
func on_file_bt_pressed(file_path: String):
	current_file = file_path;
	_show_explorer();
	update_display();

func _show_explorer() -> void:
	%ScrollContainer.visible = true;
	%RoadmapScroll.visible = false;

func _show_roadmap() -> void:
	%ScrollContainer.visible = false;
	%RoadmapScroll.visible = true;
	_build_roadmap();

func _mastery_detail(mastery: Dictionary) -> String:
	var coverage: float = float(mastery.get("coverage", 0.0));
	return tr("Coverage: %d %%") % int(round(coverage * 100.0));

func _build_roadmap() -> void:
	for child in %Roadmap_Container.get_children():
		child.queue_free();
	#
	var curriculum: Dictionary = Lib.load_curriculum(Global.current_lang_src, Global.current_lang_dst);
	if curriculum.is_empty():
		var no_roadmap: Label = Label.new();
		no_roadmap.text = tr("No roadmap for this language pair.");
		no_roadmap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER;
		%Roadmap_Container.add_child(no_roadmap);
		return;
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
			var course: String = str(lesson.get("course", ""));
			var course_path: String = "res://data/cours/%s_%s/%s" % [
				Global.current_lang_src,
				Global.current_lang_dst,
				course
			];
			var mastery: Dictionary = Lib.get_course_mastery(
				course_path,
				Global.current_lang_src,
				Global.current_lang_dst
			);
			var locked: bool = _is_lesson_locked(lesson, curriculum);
			#
			var bt: ButtonFile = BT_FILE_SCENE.instantiate();
			bt.content_return_on_pressed = course_path;
			bt.set_display_text(str(lesson.get("title", course)));
			bt.set_mastery(
				float(mastery.get("score", 0.0)),
				bool(mastery.get("has_data", false)),
				float(mastery.get("coverage", 0.0)),
				_mastery_detail(mastery)
			);
			bt.disabled = locked;
			if locked:
				bt.tooltip_text = tr("Complete the previous lesson first.");
			else:
				bt.bt_pressed.connect(on_file_bt_pressed);
			%Roadmap_Container.add_child(bt);

func _is_lesson_locked(lesson: Dictionary, curriculum: Dictionary) -> bool:
	var prerequisites: Variant = lesson.get("prerequisites", []);
	if typeof(prerequisites) != TYPE_ARRAY:
		return false;
	#
	var mastery_cfg: Dictionary = Tracking.get_config().get("mastery", {});
	var green_threshold: float = float(mastery_cfg.get("green_threshold", 0.8));
	#
	for raw_prerequisite in prerequisites:
		var prerequisite_id: String = str(raw_prerequisite);
		var prerequisite_lesson: Dictionary = Lib.find_lesson(curriculum, prerequisite_id);
		if prerequisite_lesson.is_empty():
			return true;
		#
		var prerequisite_course: String = str(prerequisite_lesson.get("course", ""));
		var prerequisite_path: String = "res://data/cours/%s_%s/%s" % [
			Global.current_lang_src,
			Global.current_lang_dst,
			prerequisite_course
		];
		var prerequisite_mastery: Dictionary = Lib.get_course_mastery(
			prerequisite_path,
			Global.current_lang_src,
			Global.current_lang_dst
		);
		if not bool(prerequisite_mastery.get("has_data", false)):
			return true;
		if float(prerequisite_mastery.get("score", 0.0)) < green_threshold:
			return true;
	#
	return false;

#
func update_display() -> void:
	# Nettoyage
	%Directories_Files_Listing.visible = false;
	%TextContent.visible = false;
	# Affichage du chemin
	%Path.text = "/" + "/".join(current_path);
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
		# On construit le dossier des cours pour la paire de langues courante.
		var dir_path: String = "res://data/cours/".path_join(Global.current_lang_src + "_" + Global.current_lang_dst);
		for part in current_path:
			dir_path = dir_path.path_join(part);
		dir_path += "/";
		#
		for dir_elt in Lib.list_files_in_directory(dir_path):
			#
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


func _update_train_button(course_path: String) -> void:
	%Bt_Entrainer.visible = false;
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
	%Bt_Entrainer.visible = true;
	Global.exercise_lesson_id = str(lesson.get("id", ""));
	Global.exercise_course_path = course_path;
	Global.exercise_title = str(lesson.get("title", ""));
	%Bt_Entrainer.text = tr("Practice");

func _on_bt_entrainer_pressed() -> void:
	if Global.exercise_lesson_id.is_empty():
		return;
	get_tree().change_scene_to_file("res://pages/menu_principal/Exercices/ExerciceSession.tscn");

#
func _on_bt_retour_pressed() -> void:
	if current_file != "":
		current_file = "";
		update_display();
	elif len(current_path) > 0:
		current_path.remove_at(len(current_path)-1);
		update_display();
	else:
		get_tree().change_scene_to_file("res://pages/menu_principal/MainMenu.tscn");
