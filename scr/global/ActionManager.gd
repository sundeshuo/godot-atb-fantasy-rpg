extends Node


## 请求执行一个行动
## [param action_context] 行动上下文
func request_execute(action_context: ActionContext) -> Dictionary:
	var user: Battler = action_context.user
	var target: Battler = action_context.target
	var skill: SkillData = action_context.skill
	
	if not is_instance_valid(user) or not skill:
		push_error("Invalid caster or skill_data for skill execution.")
#		skill_failed.emit(user, skill, "invalid_caster_or_skill")
		return {}
	
	# 1. 验证施法条件 (MP, 冷却, 目标等)
	var validation_result: Dictionary = _validate_skill_usability(user, target, skill)
	if not validation_result.is_usable:
		print_rich("[color=orange]Skill '%s' failed validation: %s[/color]" % [skill.skill_name, validation_result.reason])
		return {"error": validation_result.reason}
	
	# 2. 消耗资源 (MP, 物品等)
	_consume_skill_resources(user, skill)
	
	# 3. 异步执行技能效果处理
	var result = await _process_skill_effects_async(user, target, skill)
	
	
	return {}

# 检查技能是否可用
func _validate_skill_usability(user: Battler, target: Battler, skill: SkillData) -> Dictionary:
	var result: Dictionary = {"is_usable": true, "reason": ""}
	
	# 检查MP消耗
	if user.mp < skill.mp_cost:
		result.is_usable = false
		result.reason = "Not enough MP"
		return result
	
	# 检查技能冷却 (如果实现了冷却系统)
	# TODO: 实现冷却系统
	
	# 检查目标选择是否有效
	if not _validate_skill_targets(user, target, skill):
		result.is_usable = false
		result.reason = "Invalid target(s) for skill scope"
		return result
	
	return result

## 验证技能目标
func _validate_skill_targets(user: Battler, target: Battler, skill: SkillData) -> bool:
	match skill.target_type:
		SkillData.TargetType.NONE:
			return true
		SkillData.TargetType.SELF:
			return true
		SkillData.TargetType.ENEMY_SINGLE:
			return user.forces != target.forces
		SkillData.TargetType.ENEMY_ALL:
			return user.forces != target.forces
		SkillData.TargetType.ALLY_SINGLE:
			return user.forces == target.forces and user != target
		SkillData.TargetType.ALLY_ALL:
			return user.forces == target.forces
		SkillData.TargetType.ALLY_SINGLE_INC_SELF:
			return user.forces == target.forces
		SkillData.TargetType.ALLY_ALL_INC_SELF:
			return user.forces == target.forces
		SkillData.TargetType.ENEMY_RANDOM:
			return user.forces != target.forces
		SkillData.TargetType.ALLY_RANDOM:
			return user.forces == target.forces and user != target
		SkillData.TargetType.ALLY_RANDOM_INC_SELF:
			return user.forces == target.forces
		_:
			push_warning("SkillSystem: Unhandled or non-standard skill.target_type in _validate_skill_usability: %s. Skill: %s" % [skill.target_type, skill.skill_name])
			return false

## 消耗技能资源
func _consume_skill_resources(user: Battler, skill: SkillData) -> void:
	if skill.mp_cost > 0:
		user.gain_mp(skill.mp_cost)

## 异步处理技能效果的核心逻辑
func _process_skill_effects_async(user: Battler, target: Battler, skill: SkillData) -> void:
	
	# 通过技能目标类型，确定技能实际生效的目标
	var actual_execution_targets: Array[Battler] = _determine_execution_targets(user, target, skill)
	
	for battler in actual_execution_targets:
		if not is_instance_valid(battler):
			continue # 跳过无效目标
		
		# 处理技能的每个效果
		for effect in skill.effects:
			# 应用单个效果
			var effect_result = await _apply_single_effect(user, battler, effect)

## 确定实际目标
func _determine_execution_targets(user: Battler, target: Battler, skill: SkillData) -> Array[Battler]:
	var targets: Array[Battler] = []

	match skill.target_type:
		SkillData.TargetType.NONE:
			pass
		SkillData.TargetType.SELF:
			targets.append(user)
		SkillData.TargetType.ENEMY_SINGLE:
			targets.append(target)
		SkillData.TargetType.ENEMY_ALL:
			targets.append_array(target.friends_battlers())
		SkillData.TargetType.ALLY_SINGLE:
			targets.append(target)
		SkillData.TargetType.ALLY_ALL:
			targets.append_array(user.friends_battlers())
			targets.erase(user)
		SkillData.TargetType.ALLY_SINGLE_INC_SELF:
			targets.append(target)
		SkillData.TargetType.ALLY_ALL_INC_SELF:
			targets.append_array(user.friends_battlers())
		SkillData.TargetType.ENEMY_RANDOM:
			targets.append_array(_make_random_target(target))
		SkillData.TargetType.ALLY_RANDOM:
			targets.append_array(_make_random_target(user))
		SkillData.TargetType.ALLY_RANDOM_INC_SELF:
			targets.append_array(_make_random_target(user))
		_:
			return []
	return targets

## 制作随机目标
func _make_random_target(target: Battler, amount: int = 4) -> Array[Battler]:
	## 检查参数是否合法
	if amount < 2:
		return []
	var container: Array[Battler] = target.friends_battlers()
	var targets: Array[Battler] = []
	for i in range(amount):
		targets.append(container.pick_random())
	return targets

## 应用单个效果
func _apply_single_effect(user: Battler, target: Battler, effect: SkillEffectData) -> void:
	# 处理效果
	var result = await effect.process_effect(user, target)
