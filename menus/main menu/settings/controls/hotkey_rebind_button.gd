class_name HotkeyRebindButton
extends Control

@onready var label: Label = $HBoxContainer/Label
@onready var button: Button = $HBoxContainer/Button

@export var action_name: String
@export var is_input_keyboard: bool

func _ready():
	set_process_unhandled_key_input(false)
	set_action_name()
	set_text_for_key()
	load_keybinds()


func set_action_name() -> void:
	label.text = "Unassigned"
	
	match action_name:
		"move_left":
			label.text = "Move Left"
		"move_right":
			label.text = "Move Right"
		"move_up":
			label.text = "Move Up"
		"move_down":
			label.text = "Move Down"
		"dash":
			label.text = "Dash"
		"options_menu":
			label.text = "Options Menu"
		"inventory_menu":
			label.text = "Character Menu"

func load_keybinds() -> void:
	rebind_action_key(SettingsDataContainer.get_keybind(action_name))

func set_text_for_key():
	var action_events = InputMap.action_get_events(action_name)
	
	for action_event in action_events:
		if (action_event is InputEventKey) && is_input_keyboard:
			var action_key_code = OS.get_keycode_string(action_event.keycode)
			button.text = str(action_key_code)
			print("Key: " + str(action_key_code))
		#elif (action_event is InputEventMouse) && is_input_keyboard:
		#	var action_mouse_code = action_event.button_mask
		#	button.text = str(action_mouse_code)
		#	print("Mouse: " + str(action_mouse_code))
		elif (action_event is InputEventJoypadButton) && !is_input_keyboard:
			var action_button_index = action_event.button_index
			button.text = str(action_button_index)
			print("Joypad Button: " + str(action_button_index))
		elif (action_event is InputEventJoypadMotion) && !is_input_keyboard:
			var action_axis = action_event.axis
			button.text = str(action_axis)
			print("Joypad Axis: " + str(action_axis))


func _on_button_toggled(button_pressed):
	
	set_process_unhandled_key_input(button_pressed)
	if button_pressed:
		#disable switching between controller/keyboard
		for i in get_tree().get_nodes_in_group("toggle_controller_type_button"):
			i.disabled = true
		
		button.text =  "Press any key to rebind..."
		
		#disable all other rebind buttons until this button is assigned
		for i in get_tree().get_nodes_in_group("hotkey_button"):
			if i.action_name != self.action_name:
				i.button.disabled = true
				i.set_process_unhandled_key_input(false)
		
	else:
		#enable switching between controller/keyboard
		for i in get_tree().get_nodes_in_group("toggle_controller_type_button"):
			i.disabled = false
		
		for i in get_tree().get_nodes_in_group("hotkey_button"):
			if i.action_name != self.action_name:
				i.button.disabled = false
				i.set_process_unhandled_key_input(false)
				
		set_text_for_key()


func _unhandled_key_input(event: InputEvent) -> void:
	rebind_action_key(event)
	button.button_pressed = false


func rebind_action_key(event) -> void:
	var action_events = InputMap.action_get_events(action_name)
	
	for action_event in action_events:
		if (action_event is InputEventKey) && is_input_keyboard:
			InputMap.action_erase_event(action_name, action_event)
			InputMap.action_add_event(action_name, event)
			
		#elif (action_event is InputEventMouse) && is_input_keyboard:
		#	InputMap.action_erase_event(action_name, action_event)
		#	InputMap.action_add_event(action_name, event)
			
		elif (action_event is InputEventJoypadButton) && !is_input_keyboard:
			InputMap.action_erase_event(action_name, action_event)
			InputMap.action_add_event(action_name, event)
			
		elif (action_event is InputEventJoypadMotion) && !is_input_keyboard:
			InputMap.action_erase_event(action_name, action_event)
			InputMap.action_add_event(action_name, event)
	
	#InputMap.action_erase_events(action_name)
	#InputMap.action_erase_event(action_name, event)
	#InputMap.action_add_event(action_name, event)
	
	SettingsDataContainer.on_keybind_set(action_name,event)
	
	set_process_unhandled_key_input(false)
	set_text_for_key()
	set_action_name()
