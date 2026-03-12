# D:/Project/挂机/脚本/属性系统/AttributeModifier.gd
class_name AttributeModifier
extends Resource

enum Type {
	BASE,        ## 基础数值加成
	RATE,        ## 百分比加成 (例如 +10%，即 0.1)
	FLAT         ## 固定数值加成
}

@export var attribute_name: StringName = &""
@export var value: float
@export var type: Type
@export var source: String = ""## 来源，用于追踪是谁给的加成

func _init(_attribute_name: StringName, _value: float, _type: Type = Type.FLAT, _source: String = "") -> void:
	attribute_name = _attribute_name
	value = _value
	type = _type
	source = _source
