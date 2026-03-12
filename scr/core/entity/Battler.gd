extends Node
class_name Battler

## 战斗者


enum Forces{ FRIEND, HOSTILE }
var forces: Forces = Forces.FRIEND
## 常规属性
var nickname: String

## 属性
var _hp: int = 0
var _mp: int = 0
## 行动值
var _action_value: float = 0.0
## 运行时角色实际持有的AttributeSet实例
var _attribute_set: AttributeSet = null		
## 状态字典, Key: status_id (StringName), Value: SkillStatusData (运行时实例)
var _statuses: Dictionary = {}
## 可用的技能
var _skills: Array[SkillData] = []

## 当状态效果被应用到角色身上时发出
signal status_applied(status_instance: StatusData)							
## 当状态效果从角色身上移除时发出
signal status_removed(status_id: StringName, status_instance_data_before_removal: StatusData)
## 当状态效果更新时发出 (例如 stacks 或 duration 变化)
signal status_updated(status_instance: StatusData, old_stacks: int, old_duration: int)
## 属性基础值改变
signal attribute_base_value_changed(attribute_instance: Attribute, old_value: float, new_value: float)
## 属性当前值改变
signal attribute_current_value_changed(attribute_instance: Attribute, old_value: float, new_value: float)

## hp改变
signal hp_changed(old_value: int, new_value: int)
## mp改变
signal mp_changed(old_value: int, new_value: int)

#region ----- 属性getter -----

var mhp:
	get:
		return get_attribute_value(&"MHP")
	set(value):
		printerr("cant set mhp")

var mmp:
	get:
		return get_attribute_value(&"MMP")
	set(value):
		printerr("cant set mmp")

var hp:
	get:
		return _hp
	set(value):
		printerr("cant set hp")

var mp:
	get:
		return _mp
	set(value):
		printerr("cant set mp")

var atk:
	get:
		return get_attribute_value(&"ATK")
	set(value):
		printerr("cant set atk")

var def:
	get:
		return get_attribute_value(&"DEF")
	set(value):
		printerr("cant set def")

var speed:
	get:
		return get_attribute_value(&"SSPD")
	set(value):
		printerr("cant set speed")

var action_value:
	get:
		return _action_value
	set(value):
		printerr("cant set action_value")

#endregion

#region ----- 常规部分 -----
func _init():
	_attribute_set = AttributeSet.new()
	_hp = mhp
	_mp = mmp
	
func setup(battler_data: BattlerData) -> void:
	# TODO: 从battler_data中获取数据
	nickname = battler_data.nickname
	_skills = battler_data.skills
	for t in battler_data.traits:
		add_attribute_modifier(t.attribute_name, t)

## 标记为角色
func set_actor() -> void:
	forces = Forces.FRIEND

## 标记为敌人
func set_enemy() -> void:
	forces = Forces.HOSTILE

## 是否是角色
func is_actor() -> bool:
	return forces == Forces.FRIEND

## 是否是敌人
func is_enemy() -> bool:
	return forces == Forces.HOSTILE

## 友方
func friends_battlers() -> Array[Battler]:
	if is_actor():
		return PartyManager.battle_members()
	else:
		return TroopManager.battle_members()

## 敌方
func opponents_battlers() -> Array[Battler]:
	if is_actor():
		return TroopManager.battle_members()
	else:
		return PartyManager.battle_members()

## 获取属性基础值
func get_attribute_base_value(attribute_name: StringName) -> float:
	return _attribute_set.get_base_value(attribute_name)

## 设置属性基础值
func set_attribute_base_value(attribute_name: StringName, value: float) -> void:
	_attribute_set.set_base_value(attribute_name, value)

## 获取属性当前值
func get_attribute_value(attribute_name: StringName) -> float:
	return _attribute_set.get_value(attribute_name)

## 添加属性修饰器
func add_attribute_modifier(attribute_name: StringName, modifier: AttributeModifier) -> void:
	_attribute_set.add_modifier(attribute_name, modifier)

## 移除属性修饰器
func remove_attribute_modifier(attribute_name: StringName, modifier: AttributeModifier) -> void:
	_attribute_set.remove_attribute_modifier(attribute_name, modifier)

## 获取属性修改器
func get_attribute_modifiers(attribute_name: StringName) -> Array[AttributeModifier]:
	return _attribute_set.get_attribute_modifiers(attribute_name)

## 获取属性实例
func get_attribute_instance(attribute_name: StringName) -> Attribute:
	return _attribute_set.get_attribute(attribute_name)

## 获取AttributeSet
func get_attribute_set() -> AttributeSet:
	return _attribute_set

func gain_hp(value: int) -> void:
	var old_value: int = _hp
	_hp = clamp((_hp + value), 0, mhp)
	hp_changed.emit(old_value, _hp)

func gain_mp(value: int) -> void:
	var old_value: int = _mp
	_mp = clamp((_mp + value), 0, mmp)
	mp_changed.emit(old_value, _mp)
#endregion

#region ----- 战斗相关 -----

func compute_action_value(distance: float = 10000.0) -> void:
	_action_value = distance / speed


func gain_action_value(value: float) -> void:
	_action_value += value

#endregion

#region --- 技能管理 ---

## 是否有足够的MP释放任意技能
func can_use_any_skill() -> bool:
	for skill in _skills:
		if _mp >= skill.mp_cost:
			return true
	return false

## 检查是否有足够的MP使用指定技能
func can_use_skill(skill: SkillData) -> bool:
	return _mp >= skill.mp_cost

## 获取所有技能
## [return] 技能数据数组
func get_skills() -> Array[SkillData]:
	return _skills

## 添加技能
func add_skill(skill: SkillData) -> void:
	_skills.append(skill)

## 移除技能
func remove_skill(skill: SkillData) -> void:
	_skills.erase(skill)

## 获取技能
## [param skill_id] 技能ID
## [return] 技能数据
func get_skill(skill_id: StringName) -> SkillData:
	for skill in _skills:
		if skill.skill_id == skill_id:
			return skill
	return null

## 检查是否有指定技能
## [param skill_id] 技能ID
## [return] 是否有指定技能
func has_skill(skill_id: StringName) -> bool:
	return get_skill(skill_id) != null

## 获取技能数量
## [return] 技能数量
func get_skill_count() -> int:
	return _skills.size()

#endregion

#region --- 状态管理 ---

## 获取所有活跃状态
func get_active_statuses() -> Dictionary:
	return _statuses

## 请求添加状态
#func request_add_status(status_template: StatusData, p_source_char: Character, effect_data_from_skill: SkillEffectData) -> Dictionary:
#	if not is_instance_valid(status_template):
#		return {"applied_successfully": false, "reason": "invalid_status_template"}
#	var status_id := status_template.status_id
#	var result_info = {"applied_successfully": false, "reason": "unknown", "status_instance": null}
#	return result_info

## 添加状态效果到角色身上 (由 ApplyStatusProcessor 调用)
## [param effect_data_from_skill] 是那个类型为STATUS的SkillEffectData，用于获取duration_override等
#func apply_status(status_template: StatusData, p_source_char: Character, effect_data_from_skill: SkillEffectData) -> Dictionary:
#	if not is_instance_valid(status_template):
#		return {"applied_successfully": false, "reason": "invalid_status_template"}
#	
#	var status_id := status_template.status_id
#	var result_info = {"applied_successfully": false, "reason": "unknown", "status_instance": null}
#	
#	# 检查状态抵抗
##	if _check_status_resistance(status_template, result_info):
##		return result_info
#	
#	# 处理覆盖状态逻辑
##	_handle_status_override(status_template)
#	
#	# 获取自定义持续时间，如果有
#	var duration_override = effect_data_from_skill.status_duration_override \
#		if effect_data_from_skill and effect_data_from_skill.status_duration_override > 0 \
#		else 0
#	
#	# 计算实际要应用的层数
#	var stacks_to_apply = effect_data_from_skill.status_stacks_to_apply \
#		if effect_data_from_skill and effect_data_from_skill.status_stacks_to_apply > 0 \
#		else 1
#	
#	# 获取或创建运行时状态实例
#	var runtime_status_instance: SkillStatusData
#	
#	if _active_statuses.has(status_id):
#		# 更新已存在的状态
#		runtime_status_instance = _update_existing_status(
#			status_template, p_source_char, duration_override, stacks_to_apply, result_info)
#	else:
#		# 应用新状态
#		runtime_status_instance = _apply_new_status(
#			status_template, p_source_char, duration_override, stacks_to_apply, result_info)
#	
#	result_info["status_instance"] = runtime_status_instance
#	return result_info
