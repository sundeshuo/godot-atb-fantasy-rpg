# D:/Project/挂机/脚本/属性系统/Attribute.gd
class_name Attribute
extends Resource

enum Type {
	BASE,        ## 基础数值加成
	RATE,        ## 百分比加成 (例如 +10%，即 0.1)
	FLAT         ## 固定数值加成
}

var attribute_name: StringName = &""
var display_name: String = ""
var description: String = ""

## 当属性值发生变化时发出信号 (当前值, 最大值/旧值)
signal value_changed(new_value: float)

var _base_value: float = 0.0
var _modifiers: Array[AttributeModifier] = []

## 缓存的最终值
var _cached_value: float = 0.0
## 脏标记：如果为 true，说明需要重新计算
var _is_dirty: bool = true

func _init(opts: Dictionary) -> void:
	_base_value = opts.value
	attribute_name = opts.attribute_name
	display_name = opts.display_name
	#description = opts.description

## 设置基础值
func set_base_value(value: float) -> void:
	if not is_equal_approx(_base_value, value):
		_base_value = value
		_set_dirty()

func get_base_value() -> float:
	return _base_value

## 获取全部修饰器
func get_modifiers() -> Array[AttributeModifier]:
	return _modifiers

## 添加修饰器
func add_modifier(modifier: AttributeModifier) -> void:
	_modifiers.append(modifier)
	_set_dirty()

## 移除修饰器
func remove_modifier(modifier: AttributeModifier) -> void:
	if modifier in _modifiers:
		_modifiers.erase(modifier)
		_set_dirty()

## 获取最终值 (自动处理缓存)
func get_value() -> float:
	if _is_dirty:
		_recalculate()
	return _cached_value

## 标记为脏，通知监听者
func _set_dirty() -> void:
	_is_dirty = true
	# 如果需要实时更新UI，可以在这里预先计算或者发出信号
	# 这里选择在获取时计算，但发出信号通知值已改变（需要重新获取）
	value_changed.emit(get_value())

## 核心计算公式
func _recalculate() -> void:
	var base_bonus: float = 0.0
	var rate_bonus: float = 0.0
	var flat_bonus: float = 0.0
	
	for mod in _modifiers:
		match mod.type:
			Type.BASE:
				base_bonus += mod.value
			Type.FLAT:
				flat_bonus += mod.value
			Type.RATE:
				rate_bonus += mod.value
	
	# 公式：(基础值 + 固定加成) * (1 + 百分比加成)
	# 这种公式防止了指数爆炸，是RPG通用的做法
	var final_val: float = (_base_value + base_bonus) * (1.0 + rate_bonus) + flat_bonus
	
	_cached_value = final_val
	_is_dirty = false
