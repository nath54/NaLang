extends Control

# Session d'exercices pour une leçon de cours.
# Types supportés pour l'instant : mcq, cloze, typing.

const CHOICE_BUTTON_SCENE: PackedScene = preload(
	"res://pages/menu_principal/Exercices/ChoiceButton.tscn"
);

var exercises: Array[Dictionary] = []
var current_index: int = -1
var current_exercise: Dictionary = {}
var current_subtopic_id: String = ""
var current_state: int = 0 # 0 = question, 1 = feedback, 2 = terminé
var question_start_ms: int = 0
var session_scores: Array[float] = []
var selected_choice: int = -1
var displayed_choice_indices: Array[int] = []
var perfect_count: int = 0
var _sheet_validation_available: bool = false


func _ready() -> void:
	%Input.placeholder_text = tr("Your answer here");
	#
	%Bt_Quit.pressed.connect(_on_bt_quit_pressed);
	%Bt_Validate.pressed.connect(_on_bt_validate_pressed);
	%Bt_Next.pressed.connect(_on_bt_next_pressed);
	%Input.text_submitted.connect(_on_input_submitted);
	#
	_load_session();


func _load_session() -> void:
	var lesson_id: String = Global.exercise_lesson_id;
	_sheet_validation_available = (
		not lesson_id.is_empty()
		and Lib.has_lesson_sheet_validation(
			lesson_id,
			Global.current_lang_src,
			Global.current_lang_dst
		)
	);
	if lesson_id.is_empty():
		_show_empty(tr("No exercises available."));
		return;
	#
	exercises = Lib.load_exercises(
		lesson_id,
		Global.current_lang_src,
		Global.current_lang_dst
	);
	if exercises.is_empty():
		_show_empty(tr("No exercises available."));
		return;
	#
	_shuffle_exercises();
	current_index = 0;
	%TitleLabel.text = (
		Global.exercise_title
		if not Global.exercise_title.is_empty()
		else tr("Exercises")
	);
	_start_question();


func _show_empty(message: String) -> void:
	%TitleLabel.text = Global.exercise_title if not Global.exercise_title.is_empty() else tr("Exercises");
	%ProgressLabel.text = "";
	%PromptLabel.text = message;
	%TranslationLabel.text = "";
	%TranslationLabel.visible = false;
	%FeedbackLabel.text = "";
	%ScoreLabel.text = "";
	%Choices.visible = false;
	%Input.visible = false;
	%Bt_Validate.visible = false;
	%Bt_Next.visible = true;
	%BtNextLabel.text = tr("Back to course");
	current_state = 2;
	%Bt_Next.grab_focus();


func _shuffle_exercises() -> void:
	Lib.shuffle_exercises(exercises);


func _start_question() -> void:
	current_state = 0;
	selected_choice = -1;
	current_exercise = exercises[current_index];
	current_subtopic_id = str(current_exercise.get("_subtopic_id", ""));
	#
	%ProgressLabel.text = tr("Question %d/%d") % [current_index + 1, exercises.size()];
	var exercise_type: String = str(current_exercise.get("type", ""));
	%PromptLabel.text = str(current_exercise.get("prompt", ""));
	var translation: String = "";
	if exercise_type == "cloze":
		translation = str(current_exercise.get("translation", ""));
	%TranslationLabel.text = translation;
	%TranslationLabel.visible = (
		not translation.is_empty()
		and translation != %PromptLabel.text
		and not translation.contains("___")
	);
	%FeedbackLabel.text = "";
	%ScoreLabel.text = "";
	%Bt_Next.visible = false;
	%Bt_Validate.visible = false;
	%Bt_Validate.disabled = false;
	%Input.visible = false;
	%Input.editable = true;
	%Input.text = "";
	_clear_choices();
	#
	if exercise_type == "mcq":
		_build_choices();
	else:
		%Input.visible = true;
		%Bt_Validate.visible = true;
		%Input.grab_focus();
	#
	question_start_ms = Time.get_ticks_msec();


func _clear_choices() -> void:
	for child in %Choices.get_children():
		%Choices.remove_child(child);
		child.queue_free();
	displayed_choice_indices.clear();
	%Choices.visible = false;


func _shuffled_indices(size: int) -> Array[int]:
	return Lib.shuffled_indices(size);


func _build_choices() -> void:
	var choices: Variant = current_exercise.get("choices", []);
	if typeof(choices) != TYPE_ARRAY:
		return;
	#
	displayed_choice_indices = _shuffled_indices(choices.size());
	#
	%Choices.visible = true;
	var first_button: Button = null;
	for display_index in range(displayed_choice_indices.size()):
		var original_index: int = displayed_choice_indices[display_index];
		var bt: Button = CHOICE_BUTTON_SCENE.instantiate();
		bt.text = str(choices[original_index]);
		bt.pressed.connect(_on_choice_pressed.bind(display_index));
		%Choices.add_child(bt);
		if first_button == null:
			first_button = bt;
	if first_button != null:
		first_button.grab_focus();


func _on_choice_pressed(display_index: int) -> void:
	if current_state != 0:
		return;
	selected_choice = display_index;
	for child in %Choices.get_children():
		if child is Button:
			child.disabled = true;
	var original_index: int = display_index;
	if display_index >= 0 and display_index < displayed_choice_indices.size():
		original_index = displayed_choice_indices[display_index];
	_submit_answer(_score_mcq(original_index));


func _on_bt_validate_pressed() -> void:
	if current_state != 0:
		return;
	%Input.editable = false;
	%Bt_Validate.disabled = true;
	_submit_answer(_score_text(%Input.text));


func _on_input_submitted(_text: String) -> void:
	_on_bt_validate_pressed();


func _score_mcq(index: int) -> float:
	return Lib.score_exercise_mcq(current_exercise, index);


func _score_text(user_input: String) -> float:
	return Lib.score_exercise_text(current_exercise, user_input);


func _submit_answer(score: float) -> void:
	var elapsed_ms: int = maxi(Time.get_ticks_msec() - question_start_ms, 0);
	Lib.record_exercise_answer(
		Global.exercise_lesson_id,
		current_subtopic_id,
		str(current_exercise.get("id", "")),
		Global.current_lang_src,
		Global.current_lang_dst,
		score,
		elapsed_ms
	);
	session_scores.append(score);
	if score >= 0.999:
		perfect_count += 1;
	current_state = 1;
	#
	%ScoreLabel.text = tr("Score: %d %%") % int(round(score * 100.0));
	%FeedbackLabel.text = tr("Correct answer: %s") % _correct_answer_text();
	var explanation: String = str(current_exercise.get("explanation", ""));
	if not explanation.is_empty():
		%FeedbackLabel.text += "\n" + explanation;
	if score >= 0.999:
		%FeedbackLabel.text += "\n" + tr("Perfect answer! Mastery bonus applied.");
	#
	%Bt_Next.visible = true;
	if current_index + 1 < exercises.size():
		%BtNextLabel.text = tr("Next");
	else:
		%BtNextLabel.text = tr("Finish");
	%Bt_Validate.visible = false;
	%Input.editable = false;
	for child in %Choices.get_children():
		if child is Button:
			child.disabled = true;
	%Bt_Next.grab_focus();


func _correct_answer_text() -> String:
	return Lib.get_exercise_correct_answer(current_exercise);


func _on_bt_next_pressed() -> void:
	if current_state == 1:
		if current_index + 1 >= exercises.size():
			_finish_session();
		else:
			current_index += 1;
			_start_question();
	elif current_state == 2:
		if _sheet_validation_available:
			_start_sheet_validation();
		else:
			_return_to_course();


func _start_sheet_validation() -> void:
	CourseProgress.flush();
	if not Lib.prepare_lesson_sheet_validation(
		Global.exercise_lesson_id,
		Global.exercise_course_path,
		Global.current_lang_src,
		Global.current_lang_dst
	):
		_return_to_course();
		return;
	get_tree().change_scene_to_file("res://pages/menu_principal/Quiz/Quiz_ecrire.tscn");


func _finish_session() -> void:
	current_state = 2;
	var average: float = Lib.average_exercise_score(session_scores);
	#
	%ProgressLabel.text = tr("Session complete");
	%PromptLabel.text = tr("Average score: %.0f %%") % (average * 100.0);
	%TranslationLabel.text = "";
	%TranslationLabel.visible = false;
	%FeedbackLabel.text = tr("You can repeat this session to improve your mastery.");
	if perfect_count > 0:
		%FeedbackLabel.text += "\n" + tr("Perfect answers: %d. Mastery bonus applied.") % perfect_count;
	if _sheet_validation_available:
		%FeedbackLabel.text += "\n" + tr("Now validate the lesson sheet to add these words to your mastered vocabulary.");
	%ScoreLabel.text = "";
	%Choices.visible = false;
	%Input.visible = false;
	%Bt_Validate.visible = false;
	%Bt_Next.visible = true;
	%BtNextLabel.text = tr("Validate lesson sheet") if _sheet_validation_available else tr("Back to course");
	%Bt_Next.grab_focus();
	CourseProgress.flush();


func _return_to_course() -> void:
	CourseProgress.flush();
	Global.course_return_path = Global.exercise_course_path;
	get_tree().change_scene_to_file("res://pages/menu_principal/NotionsImportantes/Cours.tscn");


func _on_bt_quit_pressed() -> void:
	CourseProgress.flush();
	Global.course_return_path = Global.exercise_course_path;
	get_tree().change_scene_to_file("res://pages/menu_principal/NotionsImportantes/Cours.tscn");


func _exit_tree() -> void:
	CourseProgress.flush();
