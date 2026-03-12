extends Resource
class_name BattlerData

@export var nickname: String = "英雄"
@export_multiline var description: String = "一个勇敢的战士。"


@export_group("技能列表")
@export var skills: Array[SkillData] = [] # 存储角色拥有的技能

@export_group("特性列表")
@export var traits: Array[AttributeModifier] = [] # 存储角色初始拥有的属性修饰器
