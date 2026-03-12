# D:/Project/挂机/脚本/属性系统/AttributeModifier.gd
extends Resource
class_name AttributeModifier

enum Type {
	BASE,        ## 基础数值加成
	RATE,        ## 百分比加成 (例如 +10%，即 0.1)
	FLAT         ## 固定数值加成
}

@export var attribute_name: StringName = &""
@export var value: float
@export var type: Type
@export var source: String = ""## 来源，用于追踪是谁给的加成

