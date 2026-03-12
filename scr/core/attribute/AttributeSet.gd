# D:/Project/挂机/脚本/属性系统/AttributeSet.gd
class_name AttributeSet
extends Resource

## 属性名常量，避免手写字符串出错
const AttributeList := [
	{"attribute_name": &"STR", "display_name": "力量", "value": 5.0},
	{"attribute_name": &"INT", "display_name": "智力", "value": 5.0},
	{"attribute_name": &"CON", "display_name": "体质", "value": 5.0},
	{"attribute_name": &"SPI", "display_name": "精神", "value": 5.0},
	{"attribute_name": &"AGI", "display_name": "敏捷", "value": 5.0},
	{"attribute_name": &"DEX", "display_name": "灵巧", "value": 5.0},
	{"attribute_name": &"MHP", "display_name": "最大生命", "value": 50.0},
	{"attribute_name": &"MMP", "display_name": "最大魔力", "value": 30.0},
	{"attribute_name": &"ATK", "display_name": "攻击力", "value": 5.0},
	{"attribute_name": &"DEF", "display_name": "防御力", "value": 5.0},
	{"attribute_name": &"MAT", "display_name": "魔法攻击力", "value": 5.0},
	{"attribute_name": &"MDF", "display_name": "魔法防御力", "value": 5.0},
	{"attribute_name": &"SSPD", "display_name": "攻击速度", "value": 10.0},
	{"attribute_name": &"ASPD", "display_name": "施法速度", "value": 10.0},
]
## 存储所有属性的字典: { "atk": Attribute实例 }
var _attributes: Dictionary = {}

func _init() -> void:
	# 初始化默认属性
	for opts in AttributeList:
		_initialize_attribute(opts)

## 初始化单个属性
func _initialize_attribute(opts: Dictionary) -> void:
	_attributes[opts.attribute_name] = Attribute.new(opts)

## 设置属性基础值
func set_base_value(name: StringName, value: float) -> void:
	var attr = get_attribute(name)
	if attr:
		attr.set_base_value(value)

## 获取属性对象
func get_attribute(name: StringName) -> Attribute:
	if not _attributes.has(name):
		push_error("Attribute not found: " + name)
		return null
	return _attributes[name]

## 获取属性修饰器
func get_attribute_modifiers(name: StringName) -> Array[AttributeModifier]:
	if not _attributes.has(name):
		push_error("Attribute not found: " + name)
		return []
	return _attributes[name].get_modifiers()

## 获取属性基础值 (快捷方式)
func get_base_value(name: StringName) -> float:
	var attr = get_attribute(name)
	if attr:
		return attr.get_base_value()
	return 0.0

## 获取属性最终值 (快捷方式)
func get_value(name: StringName) -> float:
	var attr = get_attribute(name)
	if attr:
		return attr.get_value()
	return 0.0

## 添加修饰器 (例如：装备了一把剑)
func add_modifier(name: StringName, modifier: AttributeModifier) -> void:
	var attr = get_attribute(name)
	if attr:
		attr.add_modifier(modifier)

## 移除修饰器
func remove_modifier(name: StringName, modifier: AttributeModifier) -> void:
	var attr = get_attribute(name)
	if attr:
		attr.remove_modifier(modifier)

## 移除修饰器通过source
func remove_modifier_by_source(source: String) -> void:
	for attr in _attributes.values():
		# 为了安全地在迭代中移除元素，我们从后往前遍历
		var modifiers : Array[AttributeModifier] = attr.get_modifiers()
		for i in range(modifiers.size() - 1, -1, -1):
			var modifier: AttributeModifier = modifiers[i]
			if modifier.source == source:
				attr.remove_modifier(modifier)

## 返回生成的运行时修改器列表，以便后续移除（脱装备）时使用
#func apply_item_data(item_data: ItemData, source: Object = null) -> Array[AttributeModifier]:
	#var created_modifiers: Array[AttributeModifier] = []
	#
	#for data in item_data.modifiers:
		#var mod = data.create_runtime_modifier(source)
		#add_modifier(data.attribute_name, mod)
		#created_modifiers.append(mod)
		#
	#return created_modifiers
