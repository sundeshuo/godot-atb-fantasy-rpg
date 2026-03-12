extends Node

## 队伍管理器
## 负责处理队伍中的角色，战斗角色，装备，道具，金钱等队伍相关的对象逻辑

var _actors: Array[Battler] = []
var _items: Array = []
var _equipments: Array = []
var _gold: int = 0

var index: int = 0

func _init() -> void:
	_init_actors()
	
func _init_actors() -> void:
	var test_actor: Battler = Battler.new()
	var data = load("res://data/actor/test_actor.tres")
	test_actor.setup(data)
	test_actor.set_actor()
	_actors.append(test_actor)

func members() -> Array[Battler]:
	return _actors

func battle_members() -> Array[Battler]:
	return _actors
	
#func battle_members() -> Array[Battler]:
#	var battle_members: Array[Battler] = []
