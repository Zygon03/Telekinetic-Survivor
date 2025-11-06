class_name NotificationPopup
extends Control

@onready var rich_text_message: RichTextLabel = %RichTextMessage
@onready var title: Label = %Title
@onready var ok_button: Button = %OK_Button
@onready var title_separator: Control = %TitleSeparator


@export var message : String
@export var title_text : String
@export var button_text : String = "OK"
@export var show_title : bool = true

func _ready() -> void:
	ok_button.pressed.connect(ok_pressed)
	init_values()
	handle_show_title()

func init_values():
	rich_text_message.text = message
	title.text = title_text
	ok_button.text = button_text

func handle_show_title():
	if show_title:
		title_separator.visible = true
		title.visible = true
	else:
		title_separator.visible = false
		title.visible = false

func ok_pressed():
	queue_free()
