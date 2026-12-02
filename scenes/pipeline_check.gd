extends Control

@onready var probe: Button = $Center/Message/Probe
@onready var status: Label = $Center/Message/Status
@onready var keyboard: Label = $Center/Message/Keyboard
@onready var pointer: Label = $Center/Message/Mouse

var button_count: int = 0
var pointer_count: int = 0
var key_count: int = 0

func _ready() -> void:
	probe.pressed.connect(_on_probe_pressed)

func _on_probe_pressed() -> void:
	button_count += 1
	probe.text = "Test input (%d)" % button_count
	status.text = "Button activation received!"

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		key_count += 1
		keyboard.text = "Keyboard: %s (%d)" % [event.as_text(), key_count]
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pointer_count += 1
		pointer.text = "Pointer: click %d" % pointer_count
