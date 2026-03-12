extends Node2D
class_name Sprite_battler

@onready var sprite: Sprite2D = $Sprite2D
@onready var hp_bar: ProgressBar = $ui/hp_bar
@onready var hp_label: Label = $ui/hp_bar/hp_label
@onready var mp_bar: ProgressBar = $ui/mp_bar
@onready var mp_label: Label = $ui/mp_bar/mp_label
@onready var nickname_label: Label = $nickname_label

enum Direction {LEFT, RIGHT}

var battler: Battler
var direction: Direction:
	set(value):
		if value == Direction.LEFT:
			sprite.flip_h = false
		else:
			sprite.flip_h = true

func _ready() -> void:
	refresh_direction()
	refresh_name_label()

func set_battler(_battler: Battler) -> void:
	battler = _battler
	if !battler.hp_changed.is_connected(_on_hp_changed):
		battler.hp_changed.connect(_on_hp_changed)
	

func refresh_direction() -> void:
	if battler.forces == battler.Forces.FRIEND:
		direction = Direction.LEFT
	else:
		direction = Direction.RIGHT
	

func refresh_name_label() -> void:
	nickname_label.text = battler.nickname

func _on_hp_changed(new_hp : int, maximum_hp: int) -> void:
	if not hp_bar:
		return
	hp_bar.max_value = maximum_hp
	hp_bar.value = new_hp
	hp_label.text = "HP: " + str(battler.hp) + "/" + str(battler.mhp)
	# 根据血条百分比改变颜色
	if hp_bar.ratio <= 0.25:
		hp_bar.self_modulate = Color.RED
	elif hp_bar.ratio <= 0.5:
		hp_bar.self_modulate = Color.YELLOW
	else:
		hp_bar.self_modulate = Color.GREEN
