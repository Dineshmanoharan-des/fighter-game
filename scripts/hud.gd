class_name Hud
extends CanvasLayer

var player: Player
var bar: ProgressBar
var help: Label

func _ready() -> void:
	bar = ProgressBar.new()
	bar.position = Vector2(20, 20)
	bar.size = Vector2(300, 24)
	bar.show_percentage = false
	add_child(bar)
	help = Label.new()
	help.position = Vector2(20, 52)
	help.text = "Stick: move/camera  Square: light  Triangle: heavy  Cross: dodge  L1: block\n(Keyboard: WASD, arrows, J, K, Space, Shift)"
	add_child(help)

func _process(_d: float) -> void:
	if player:
		bar.max_value = player.max_health
		bar.value = player.health
