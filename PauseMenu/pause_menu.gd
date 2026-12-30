
extends CanvasLayer

@onready var pause_button: TextureButton = $PauseButton
@onready var blur_background: ColorRect = $BlurBackground
@onready var menu_panel: Panel = $MenuPanel


# Sets up the pause menu and connects the buttons.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	menu_panel.hide()
	blur_background.hide()

	pause_button.pressed.connect(open_pause_menu)


# Opens the pause menu and pauses the game.
func open_pause_menu() -> void:
	get_tree().paused = true

	pause_button.hide()
	blur_background.show()
	menu_panel.show()


# Closes the pause menu and resumes the game.
func resume_game() -> void:
	menu_panel.hide()
	blur_background.hide()

	pause_button.show()
	get_tree().paused = false


# Allows the Escape key to open or close the pause menu.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if get_tree().paused:
			resume_game()
		else:
			open_pause_menu()

		get_viewport().set_input_as_handled()


func _on_resume_button_button_up() -> void:
	resume_game()


func _on_main_menu_button_button_up() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Homescreen/control.tscn")
