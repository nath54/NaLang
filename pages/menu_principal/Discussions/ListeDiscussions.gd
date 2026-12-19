extends Control

@onready var ListeDiscussions = %ListeDiscussions;

const BT_DISCUSSION_SCENE: PackedScene = preload(
	"res://pages/menu_principal/Discussions/Bt_Discussion.tscn"
);

func _on_bt_retour_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/MoreDataAndTools/MoreDataAndTools.tscn");

func add_discussion_button(d_name: String, d_path: String, readonly: bool) -> ButtonDiscussion:
	var mbt: ButtonDiscussion = BT_DISCUSSION_SCENE.instantiate();
	mbt.set_title(d_name);
	ListeDiscussions.add_child(mbt);
	#
	mbt.pressed.connect(click_discussion_bt.bind(d_path, readonly));
	#
	return mbt;


func click_discussion_bt(dp: String, _readonly: bool) -> void:
	Global.ouverture_discussion = dp;
	get_tree().change_scene_to_file("res://pages/menu_principal/Discussions/Discussion.tscn");


func _ready() -> void:
	#
	for fp in Lib.get_discussions():
		var langs: Array[String] = Lib.get_discussion_langs(fp);
		#
		if (Global.current_lang_src in langs) and (Global.current_lang_dst in langs):
			#
			add_discussion_button(Lib.get_discussion_nom(fp), fp, true);
	%HintLabel.text = tr("Read the dialogue, then practice its vocabulary in Quiz.");
