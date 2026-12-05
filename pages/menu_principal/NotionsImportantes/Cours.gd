extends Control

const BT_FILE_SCENE: PackedScene = preload("res://pages/menu_principal/NotionsImportantes/ButtonFile.tscn");
const BT_DIR_SCENE: PackedScene = preload("res://pages/menu_principal/NotionsImportantes/ButtonDirectory.tscn");

var current_path: PackedStringArray = [];
var current_file: String = "";
var roadmap_mode: bool = false;
var roadmap_course: bool = false;

#
func _ready():
	if not Global.course_return_path.is_empty():
		current_file = Global.course_return_path;
		Global.course_return_path = "";
	#
	_update_tab_labels();
	%Bt_FileExplorer.pressed.connect(_on_bt_file_explorer_pressed);
	%Bt_Roadmap.pressed.connect(_show_roadmap);
	%Bt_Entrainer.pressed.connect(_on_bt_entrainer_pressed);
	%BottomBar.visible = false;
	#
	if not current_file.is_empty():
		roadmap_course = _is_roadmap_course(current_file);
		roadmap_mode = false;
		update_display();
		_show_explorer();
	else:
		roadmap_course = false;
		roadmap_mode = true;
		_show_roadmap();

#
func on_directory_bt_pressed(directory_name: String):
	roadmap_mode = false;
	roadmap_course = false;
	current_path.push_back(directory_name);
	_show_explorer();
	update_display();

#
func on_file_bt_pressed(file_path: String):
	current_file = file_path;
	roadmap_course = false;
	roadmap_mode = false;
	_show_explorer();
	update_display();

func _on_roadmap_file_pressed(file_path: String):
	current_file = file_path;
	roadmap_course = true;
	roadmap_mode = false;
	_show_explorer();
	update_display();

func _on_bt_file_explorer_pressed() -> void:
	if not roadmap_mode and not roadmap_course and not current_file.is_empty():
		current_file = "";
		roadmap_course = false;
		update_display();
	_show_explorer();

func _show_explorer() -> void:
	roadmap_mode = false;
	%ScrollContainer.visible = true;
	%RoadmapScroll.visible = false;
	%BottomBar.visible = not current_file.is_empty();
	_update_path_label();
	_update_tabs();

func _show_roadmap() -> void:
	roadmap_mode = true;
	roadmap_course = false;
	current_file = "";
	update_display();
	%ScrollContainer.visible = false;
	%RoadmapScroll.visible = true;
	%BottomBar.visible = false;
	_update_path_label();
	_update_tabs();
	_build_roadmap();

func _update_tab_labels() -> void:
	var roadmap_label: Label = %Bt_Roadmap.get_node("MarginContainer/Label");
	roadmap_label.text = tr("Parcours d'Apprentissage");
	_update_file_explorer_label();

func _update_file_explorer_label() -> void:
	var explorer_label: Label = %Bt_FileExplorer.get_node("MarginContainer/Label");
	var explorer_course_open: bool = not roadmap_mode and not roadmap_course and not current_file.is_empty();
	explorer_label.text = tr("Revenir au dossier") if explorer_course_open else tr("Tous les cours");

func _update_tabs() -> void:
	var explorer_course_open: bool = not roadmap_mode and not roadmap_course and not current_file.is_empty();
	%Bt_FileExplorer.disabled = not roadmap_mode and not explorer_course_open;
	%Bt_Roadmap.disabled = roadmap_mode;
	_update_file_explorer_label();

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
	if roadmap_mode:
		%Path.text = tr("Roadmap") + ":";
	elif roadmap_course and not current_file.is_empty():
		%Path.text = tr("Roadmap") + ": /" + _roadmap_course_title(current_file);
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
	for child in %Roadmap_Container.get_children():
		if child == %RoadmapHintLabel:
			continue;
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
	var threshold_pct: int = int(round(_green_threshold() * 100.0));
	%RoadmapHintLabel.text = tr(
		"Follow the path: reach %d %% in a lesson to unlock the next one. "
		+ "Unlocked lessons stay unlocked."
	) % threshold_pct;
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
			var lesson_id: String = str(lesson.get("id", ""));
			var mastery: Dictionary = _lesson_mastery(lesson);
			var prerequisites: Dictionary = _prerequisites_status(lesson, curriculum);
			var unlocked: bool = CourseProgress.is_lesson_unlocked(
				lesson_id,
				Global.current_lang_src,
				Global.current_lang_dst
			);
			if not unlocked and bool(prerequisites.get("met", false)):
				CourseProgress.unlock_lesson(
					lesson_id,
					Global.current_lang_src,
					Global.current_lang_dst
				);
				unlocked = true;
			var locked: bool = not unlocked;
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
			bt.set_status(_roadmap_status_text(lesson, curriculum, mastery, unlocked));
			bt.disabled = locked;
			if locked:
				bt.tooltip_text = _lock_tooltip(prerequisites);
			else:
				bt.bt_pressed.connect(_on_roadmap_file_pressed);
				bt.tooltip_text = _unlocked_tooltip(lesson, curriculum, mastery);
			%Roadmap_Container.add_child(bt);

func _prerequisites_status(lesson: Dictionary, curriculum: Dictionary) -> Dictionary:
	var missing: Array[String] = [];
	var prerequisites: Variant = lesson.get("prerequisites", []);
	if typeof(prerequisites) != TYPE_ARRAY:
		return {"met": true, "missing": missing};
	#
	var threshold: float = _green_threshold();
	for raw_prerequisite in prerequisites:
		var prerequisite_id: String = str(raw_prerequisite);
		var prerequisite_lesson: Dictionary = Lib.find_lesson(curriculum, prerequisite_id);
		if prerequisite_lesson.is_empty():
			missing.append(prerequisite_id);
			continue;
		#
		var prerequisite_title: String = str(prerequisite_lesson.get("title", prerequisite_id));
		if not CourseProgress.is_lesson_unlocked(
			prerequisite_id,
			Global.current_lang_src,
			Global.current_lang_dst
		):
			missing.append(tr("%s (not unlocked)") % prerequisite_title);
			continue;
		#
		var prerequisite_mastery: Dictionary = _lesson_mastery(prerequisite_lesson);
		if not bool(prerequisite_mastery.get("has_data", false)):
			missing.append(tr("%s (not practiced)") % prerequisite_title);
		elif float(prerequisite_mastery.get("score", 0.0)) < threshold:
			missing.append(tr("%s (%d %% / %d %%)") % [
				prerequisite_title,
				int(round(float(prerequisite_mastery.get("score", 0.0)) * 100.0)),
				int(round(threshold * 100.0))
			]);
	#
	return {"met": missing.is_empty(), "missing": missing};

func _lock_tooltip(prerequisites: Dictionary) -> String:
	var missing: Variant = prerequisites.get("missing", []);
	if typeof(missing) != TYPE_ARRAY or missing.is_empty():
		return tr("Locked. Complete the previous lesson first.");
	#
	var parts: PackedStringArray = [];
	for item in missing:
		parts.append(str(item));
	return tr("Locked. Complete: %s") % ", ".join(parts);

func _unlocked_tooltip(lesson: Dictionary, curriculum: Dictionary, mastery: Dictionary) -> String:
	var threshold_pct: int = int(round(_green_threshold() * 100.0));
	var score_pct: int = int(round(float(mastery.get("score", 0.0)) * 100.0));
	var next_lesson: Dictionary = Lib.get_next_lesson(curriculum, str(lesson.get("id", "")));
	if not bool(mastery.get("has_data", false)):
		return tr("Unlocked. Do the exercises to reach %d %%.") % threshold_pct;
	if next_lesson.is_empty():
		return tr("Final lesson. Current score: %d %%.") % score_pct;
	if float(mastery.get("score", 0.0)) < _green_threshold():
		return tr("Unlocked. Current score: %d %%; reach %d %% to strengthen it.") % [score_pct, threshold_pct];
	return tr("Mastered with %d %%. Next lesson unlocked.") % score_pct;

func _roadmap_status_text(
	_lesson: Dictionary,
	_curriculum: Dictionary,
	mastery: Dictionary,
	unlocked: bool
) -> String:
	var threshold_pct: int = int(round(_green_threshold() * 100.0));
	var score_pct: int = int(round(float(mastery.get("score", 0.0)) * 100.0));
	var has_data: bool = bool(mastery.get("has_data", false));
	if not unlocked:
		return tr("Locked · reach %d %% in the previous lesson") % threshold_pct;
	if not has_data:
		return tr("Unlocked · not practiced");
	if float(mastery.get("score", 0.0)) >= _green_threshold():
		return tr("Unlocked · mastered %d %%") % score_pct;
	return tr("Unlocked · %d %% / %d %%") % [score_pct, threshold_pct];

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
		return tr("Reach %d %% to complete this final lesson. Your current score is %d %%.") % [threshold_pct, score_pct];
	#
	var next_title: String = str(next_lesson.get("title", next_lesson.get("id", "")));
	var next_id: String = str(next_lesson.get("id", ""));
	var next_unlocked: bool = CourseProgress.is_lesson_unlocked(
		next_id,
		Global.current_lang_src,
		Global.current_lang_dst
	);
	if not has_data:
		return tr("Do the exercises to unlock %s.") % next_title;
	if score < threshold:
		if next_unlocked:
			return tr(
				"%s is already unlocked. Your current score is %d %%; "
				+ "keep practicing to strengthen it."
			) % [next_title, score_pct];
		var gap: float = threshold - score;
		if gap <= 0.15:
			return tr(
				"You are close: %d %% compared to the %d %% threshold. "
				+ "Improve your exercise scores to unlock %s."
			) % [score_pct, threshold_pct, next_title];
		return tr(
			"Your recent training score is %d %%. Reach %d %% to unlock %s; "
			+ "repeat the exercises to improve."
		) % [score_pct, threshold_pct, next_title];
	if score >= 0.95:
		return tr("Near-perfect score: %d %%! %s is unlocked.") % [score_pct, next_title];
	return tr("Good: %d %% (threshold %d %%). %s is unlocked.") % [score_pct, threshold_pct, next_title];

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
	elif CourseProgress.is_lesson_unlocked(
		str(next_lesson.get("id", "")),
		Global.current_lang_src,
		Global.current_lang_dst
	):
		parts.append(tr("Next lesson: unlocked"));
	else:
		parts.append(tr("Next lesson: locked"));
	return " · ".join(parts);

#
func update_display() -> void:
	# Nettoyage
	%Directories_Files_Listing.visible = false;
	%TextContent.visible = false;
	# Affichage du chemin
	_update_path_label();
	_update_tabs();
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
	var threshold: float = _green_threshold();
	var next_lesson: Dictionary = Lib.get_next_lesson(curriculum, lesson_id);
	if not next_lesson.is_empty():
		var next_id: String = str(next_lesson.get("id", ""));
		if bool(mastery.get("has_data", false)) and float(mastery.get("score", 0.0)) >= threshold:
			CourseProgress.unlock_lesson(
				next_id,
				Global.current_lang_src,
				Global.current_lang_dst
			);
	#
	var unlocked: bool = CourseProgress.is_lesson_unlocked(
		lesson_id,
		Global.current_lang_src,
		Global.current_lang_dst
	);
	var prerequisites: Dictionary = _prerequisites_status(lesson, curriculum);
	if not unlocked and bool(prerequisites.get("met", false)):
		CourseProgress.unlock_lesson(
			lesson_id,
			Global.current_lang_src,
			Global.current_lang_dst
		);
		unlocked = true;
	#
	%Bt_Entrainer.visible = true;
	%BottomBar.visible = true;
	Global.exercise_lesson_id = lesson_id;
	Global.exercise_course_path = course_path;
	Global.exercise_title = str(lesson.get("title", ""));
	%LessonHintLabel.text = _lesson_guidance(lesson, curriculum, mastery);
	%LessonStatusLabel.text = _lesson_status_text(lesson, curriculum, mastery);
	if not unlocked:
		%Bt_Entrainer.disabled = true;
		%Bt_Entrainer.text = tr("Locked");
		%LessonHintLabel.text = _lock_tooltip(prerequisites);
		%LessonStatusLabel.text = tr("Locked lesson. You can read the course, but practice is locked.");
	else:
		%Bt_Entrainer.text = tr("Practice");

func _on_bt_entrainer_pressed() -> void:
	if Global.exercise_lesson_id.is_empty():
		return;
	get_tree().change_scene_to_file("res://pages/menu_principal/Exercices/ExerciceSession.tscn");

#
func _on_bt_retour_pressed() -> void:
	if current_file != "":
		current_file = "";
		roadmap_course = false;
		roadmap_mode = false;
		update_display();
	elif len(current_path) > 0:
		current_path.remove_at(len(current_path)-1);
		update_display();
	else:
		get_tree().change_scene_to_file("res://pages/menu_principal/MainMenu.tscn");
