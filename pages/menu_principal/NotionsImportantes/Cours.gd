extends Control

const BT_FILE_SCENE: PackedScene = preload("res://pages/menu_principal/NotionsImportantes/ButtonFile.tscn");
const BT_DIR_SCENE: PackedScene = preload("res://pages/menu_principal/NotionsImportantes/ButtonDirectory.tscn");

var current_path: PackedStringArray = [];
var current_file: String = "";

#
func _ready():
	update_display();

#
func on_directory_bt_pressed(directory_name: String):
	current_path.push_back(directory_name);
	update_display();

#
func on_file_bt_pressed(file_path: String):
	current_file = file_path;
	update_display();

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
	else:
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
				bt.bt_pressed.connect(on_file_bt_pressed);
				%Directories_Files_Listing.add_child(bt);
			elif DirAccess.dir_exists_absolute(dir_elt):
				var bt: ButtonDirectory = BT_DIR_SCENE.instantiate();
				bt.content_return_on_pressed = dir_elt_name;
				bt.set_display_text(dir_elt_name.replace("_", " "));
				bt.bt_pressed.connect(on_directory_bt_pressed);
				%Directories_Files_Listing.add_child(bt);
		%Directories_Files_Listing.visible = true;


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
