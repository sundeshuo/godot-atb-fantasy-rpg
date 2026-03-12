extends Node

## 敌群管理器
## 负责处理战斗时的敌群生成、刷新、回收等逻辑

var _enemies: Array[Battler] = []

func _init() -> void:
	_init_enemies()
	
func _init_enemies() -> void:
	var test_enemy: Battler = Battler.new()
	var data = load("res://data/enemy/test_enemy.tres")
	test_enemy.setup(data)
	test_enemy.set_enemy()
	_enemies.append(test_enemy)

# 加载敌群
func setup() -> void:
	pass


func battle_members() -> Array[Battler]:
	return _enemies
