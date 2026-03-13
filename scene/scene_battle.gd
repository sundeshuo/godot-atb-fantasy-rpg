extends Node2D

@onready var battler_ui: CanvasLayer = $battler_ui
@onready var player_area: Node2D = $PlayerArea
@onready var enemy_area: Node2D = $EnemyArea
@onready var battle_manager: BattleManager = $BattleManager

var current_selected_skill : SkillData

var sprite = preload("res://object/sprite/sprite_battler.tscn")

func _ready() -> void:
	battler_ui.initialize(battle_manager)
	create_battler_sprite()
	battle_manager.start()

func create_battler_sprite() -> void:
	for actor in battle_manager.actors:
		var battler_sprite = sprite.instantiate()
		battler_sprite.set_battler(actor)
		player_area.add_child(battler_sprite)
	for enemy in battle_manager.enemies:
		var battler_sprite = sprite.instantiate()
		battler_sprite.set_battler(enemy)
		enemy_area.add_child(battler_sprite)
