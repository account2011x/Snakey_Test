extends CanvasLayer

signal restart
signal back_to_menu

func _on_restart_button_pressed() -> void:
	restart.emit()

func _on_menu_button_pressed() -> void:
	back_to_menu.emit()
