extends Control

const AssessmentLibScript = preload("res://global/modules/AssessmentLib.gd");
const LessonPlanLibScript = preload("res://global/modules/LessonPlanLib.gd");

var _cap_lesson_course_path: String = "";


func _ready() -> void:
	# Premier lancement : aucune sauvegarde utilisateur -> page de bienvenue.
	if not FileAccess.file_exists(SettingsLib.SETTINGS_PATH):
		get_tree().change_scene_to_file("res://pages/menu_principal/Welcoming/Welcoming.tscn");
		return;
	#
	var text_path_src: String = "res://res/Flags/" + Global.current_lang_src + ".svg";
	var text_path_dst: String = "res://res/Flags/" + Global.current_lang_dst + ".svg";
	%Lang1.texture = load(text_path_src);
	%Lang2.texture = load(text_path_dst);
	_refresh_level_row();


func _refresh_level_row() -> void:
	var progress: Dictionary = LessonPlanLibScript.evaluate_progression(
		Global.current_lang_src,
		Global.current_lang_dst
	);
	var score: float = float(progress.get("effective_score", -1.0));
	%LevelLabel.text = tr("Current level: %s") % AssessmentLibScript.format_score(score);
	if bool(progress.get("capped", false)):
		%CapLabel.text = tr(
			"Progression score capped by lesson: %s (difficulty %d). "
			+ "Your displayed progression score will not increase further, "
			+ "but you can keep practicing."
		) % [
			str(progress.get("cap_lesson_title", "")),
			int(progress.get("cap_difficulty", 0)),
		];
		_cap_lesson_course_path = str(progress.get("cap_course_path", ""));
		%Bt_CapLesson.visible = not _cap_lesson_course_path.is_empty();
		%CapRow.visible = true;
	else:
		_cap_lesson_course_path = "";
		%CapRow.visible = false;


func _on_bt_cap_lesson_pressed() -> void:
	if _cap_lesson_course_path.is_empty():
		return;
	Global.course_return_path = _cap_lesson_course_path;
	get_tree().change_scene_to_file(
		"res://pages/menu_principal/NotionsImportantes/Cours.tscn"
	);


func _on_bt_level_assessment_pressed() -> void:
	if AssessmentLibScript.prepare_assessment(
		Global.current_lang_src,
		Global.current_lang_dst
	):
		get_tree().change_scene_to_file(
			"res://pages/menu_principal/Quiz/Quiz_ecrire.tscn"
		);
	else:
		%LevelLabel.text = tr("Assessment unavailable for this language pair.");


func _on_bt_quitter_pressed() -> void:
	Tracking.flush();
	get_tree().quit();


func _on_bt_parametres_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/Parametres/MainSettings.tscn");


func _on_bt_notions_importantes_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/NotionsImportantes/Cours.tscn");


func _on_bt_fiches_customs_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/FichesCustom/ListeFiches.tscn");


func _on_bt_quiz_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/Quiz/PrepareQuiz.tscn");


func _on_bt_change_lang_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/Parametres/Change_Languages_To_Learn.tscn");


func _on_bt_more_data_and_tools_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/MoreDataAndTools/MoreDataAndTools.tscn");
