extends Node
class_name BattleManager

@onready var hsm: LimboHSM = $atb_hsm

# 战斗参与者
var actors: Array[Battler] = []
var enemies: Array[Battler] = []

# 行动队列
var action_queue: Array[Battler] = []
var current_battler: Battler = null
#var is_player_turn : bool = false :
#	get:
#		return state_manager.current_state == BattleStateManager.BattleState.PLAYER_TURN

# 信号
signal player_inputed()
#signal turn_changed(character)
signal battle_ended(is_victory)
signal battle_info_logged(text)

func _ready():
#	SkillSystem.battle_manager = self
#	state_manager.state_changed.connect(_on_state_changed)
#	state_manager.initialize(BattleStateManager.BattleState.IDLE)
	hsm.init_state_machines(self)
	init_actors_and_enemies()

func test() -> void:
	print("测试通过")

func init_actors_and_enemies() -> void:
	# 初始化角色
	actors = PartyManager.battle_members()
	enemies = TroopManager.battle_members()
	


## 开始战斗
func start() -> void:
	_log_battle_info("[color=yellow][b]===== 战斗开始! =====[/b][/color]")
	
	if actors.is_empty() or enemies.is_empty():
		push_error("无法开始战斗：缺少玩家或敌人!")
		return
	
	# 状态机改变状态
	hsm.dispatch(&"idle_to_start")

func battle_init() -> void:
	_init_battler_action_value()
	hsm.dispatch(&"start_to_turn")

## 开始回合
func start_turn() -> void:
	if action_queue.is_empty():
		_build_action_queue()

	current_battler = action_queue.pop_front()
	hsm.dispatch(&"turn_to_action")

## 在开始battler行动之前
func pre_action() -> void:
	pass
	

## battler行动
func start_action() -> void:
	# 重新跑条
	current_battler.compute_action_value()
	
	_log_battle_info("[color=yellow][战斗系统][/color] {0}行动开始".format([current_battler.nickname]))
	
	if current_battler.is_enemy():
		execute_enemy_ai()
	else:
		player_inputed.emit({"skill": true})
	
	# 检查战斗是否结束
	if check_battle_end_condition():
		return # 战斗已结束

func action_end() -> void:
	hsm.dispatch(&"action_to_turn")

## 初始化战斗成员行动值
func _init_battler_action_value() -> void:
	for battler in alive_member():
		battler.compute_action_value()


## 构筑行动队列
func _build_action_queue() -> void:
	# 清空当前队列
	action_queue.clear()
	
	var member = alive_member()
		
	# 根据速度属性排序
	member.sort_custom(func(a, b): return a.action_value < b.action_value)
	
	var champion = member[0]
	var travel_time: float = champion.action_value
	
	var queue_info = ""
	for battler in member:
		battler.gain_action_value(-travel_time)
		
		if battler.action_value <= 0:
			action_queue.append(battler)
		
		queue_info += battler.nickname + " - " + str(battler.action_value)
	print(queue_info)
	_log_battle_info("[color=yellow][战斗系统][/color] ATB队列: [color=green][b]{0}[/b][/color]".format([queue_info]))
	

## 所有或者的战斗成员
func alive_member() -> Array[Battler]:
	var member: Array[Battler] = []
	for battler in actors:
		if battler.hp > 0:
			member.append(battler)
	for battler in enemies:
		if battler.hp > 0:
			member.append(battler)
	return member

# 执行攻击
func execute_attack() -> void:
	print("执行攻击")
	await get_tree().create_timer(1.0).timeout
	hsm.dispatch(&"action_to_turn")

# 执行防御
func execute_defend() -> void:
	print("执行防御")
	await get_tree().create_timer(1.0).timeout
	hsm.dispatch(&"action_to_turn")

# 执行技能
func execute_skill() -> void:
	pass

# 执行敌人AI
func execute_enemy_ai() -> void:
	# 简单的AI逻辑：总是攻击第一个存活的玩家角色
	var target = null
	for battler in actors:
		if battler.hp > 0:
			target = battler
			break
	if target:
		_log_battle_info("[color=orange][b]{0}[/b][/color] 选择攻击 [color=blue][b]{1}[/b][/color]".format([current_battler.nickname, target.nickname]))
#		current_battler.execute_action(CharacterCombatComponent.ActionType.ATTACK, target)
	else:
		_log_battle_info("[color=red][错误][/color] 敌人找不到可攻击的目标")
	print("怪物攻击")
	await get_tree().create_timer(1.0).timeout
	hsm.dispatch(&"action_to_turn")


## 检查战斗结束条件
func check_battle_end_condition() -> bool:
	# 检查玩家是否全部阵亡
	var all_players_defeated: bool = true
	for battler in actors:
		if battler.hp > 0:
			all_players_defeated = false
			break

	# 检查敌人是否全部阵亡
	var all_enemies_defeated: bool = true
	for battler in enemies:
		if battler.hp > 0:
			all_enemies_defeated = false
			break

	# 判断战斗结果
	if all_players_defeated:
		# 玩家全部阵亡，战斗失败
		#state_manager.change_state(BattleStateManager.BattleState.DEFEAT)
		return true
	if all_enemies_defeated:
		# 敌人全部阵亡，战斗胜利
		#state_manager.change_state(BattleStateManager.BattleState.VICTORY)
		return true
	return false


# 玩家选择行动 - 由BattleScene调用
#func player_select_action(action_type: CharacterCombatComponent.ActionType, target: Battler = null, params: Dictionary = {}) -> void:
#	if not state_manager.is_in_state(BattleStateManager.BattleState.PLAYER_TURN):
#		return
#		
#	print_rich("[color=cyan]玩家选择行动: %s[/color]" % action_type)
#	
#	params.merge({"skill_context": SkillSystem.SkillExecutionContext.new(self)}, true)
#	current_turn_character.execute_action(action_type, target, params)
#
#	# 检查战斗是否结束
#	if check_battle_end_condition():
#		return # 战斗已结束
#	state_manager.change_state(BattleStateManager.BattleState.TURN_END)
#
## 添加和管理角色
func add_actor(actor: Battler) -> void:
	if not actors.has(actor):
		actors.append(actor)
		_log_battle_info("[color=blue][玩家注册][/color] 添加角色: [color=cyan][b]{0}[/b][/color]".format([actor.nickname]))

func add_enemy(enemy: Battler) -> void:
	if not enemies.has(enemy):
		enemies.append(enemy)
		_log_battle_info("[color=red][敌人注册][/color] 添加角色: [color=orange][b]{0}[/b][/color]".format([enemy.nickname]))

#func remove_character(character: Character) -> void:
#	if player_characters.has(character):
#		player_characters.erase(character)
#	if enemy_characters.has(character):
#		enemy_characters.erase(character)
#	if turn_queue.has(character):
#		turn_queue.erase(character)
#		
#	_log_battle_info("[color=gray][b]{0}[/b] 已从战斗中移除[/color]".format([character.character_name]))
#	check_battle_end_condition()
#
## MP检查和消耗
#func check_and_consume_mp(caster: Character, skill: SkillData) -> bool:
#	if caster.current_mp < skill.mp_cost:
#		print_rich("[color=red]魔力不足，法术施放失败！[/color]")
#		return false
#	
#	caster.use_mp(skill.mp_cost)
#	return true
#
## 获取有效的敌方目标列表（过滤掉已倒下的角色）
#func get_valid_enemy_targets(caster : Character = null) -> Array[Character]:
#	if caster == null:
#		caster = current_turn_character
#	var valid_targets: Array[Character] = []
#	
#	var enemies = enemy_characters if caster not in enemy_characters else player_characters
#	for enemy in enemies:
#		if enemy.is_alive and enemy != caster:
#			valid_targets.append(enemy)
#	
#	return valid_targets
#
## 获取有效的友方目标列表
## include_self: 是否包括施法者自己
#func get_valid_ally_targets(include_self: bool = false, caster : Character = null) -> Array[Character]:
#	if caster == null:
#		caster = current_turn_character
#	var valid_targets: Array[Character] = []
#	
#	var allies = player_characters if caster in player_characters else enemy_characters
#	for ally in allies:
#		if ally.is_alive && (include_self || ally != caster):
#			valid_targets.append(ally)
#	
#	return valid_targets
#


## 战斗日志
func _log_battle_info(text: String) -> void:
	pass
	#print_rich(text)
	#battle_info_logged.emit(text)
#
##region 视觉反馈
## 状态效果应用视觉反馈
#func _play_status_effect(target: Character, params: Dictionary = {}) -> void:
#	#var status_type = params.get("status_type", "buff")
#	var is_positive = params.get("is_positive", true)
#	
#	var effect_color = Color(0.7, 1, 0.7) if is_positive else Color(1, 0.7, 0.7)
#	
#	var tween = create_tween()
#	tween.tween_property(target, "modulate", effect_color, 0.2)
#	
#	# 正面状态上升效果，负面状态下沉效果
#	var original_pos = target.position
#	var offset = Vector2(0, -4) if is_positive else Vector2(0, 4)
#	tween.tween_property(target, "position", original_pos + offset, 0.1)
#	tween.tween_property(target, "position", original_pos, 0.1)
#	
#	# 恢复正常颜色
#	tween.tween_property(target, "modulate", Color(1, 1, 1), 0.2)
#	
#	# 如果有指定动画，则播放
#	if target.has_method("play_animation") and "animation" in params:
#		target.play_animation(params["animation"])
#
#func _play_cast_animation(caster: Character) -> void:
#	var tween = create_tween()
#	# 角色短暂发光效果
#	tween.tween_property(caster, "modulate", Color(1.5, 1.5, 1.5), 0.2)
#	tween.tween_property(caster, "modulate", Color(1, 1, 1), 0.2)
#	
#	# 这里可以播放施法音效
#	# AudioManager.play_sfx("spell_cast")
#
### 播放施法动画
#func _play_heal_cast_animation(caster: Character) -> void:
#	_play_cast_animation(caster)
#
### 播放命中动画
#func _play_hit_animation(target: Character):
#	var tween = create_tween()
#	
#	# 目标变红效果
#	tween.tween_property(target, "modulate", Color(2, 0.5, 0.5), 0.1)
#	
#	# 抖动效果
#	var original_pos = target.position
#	tween.tween_property(target, "position", original_pos + Vector2(5, 0), 0.05)
#	tween.tween_property(target, "position", original_pos - Vector2(5, 0), 0.05)
#	tween.tween_property(target, "position", original_pos, 0.05)
#	
#	# 恢复正常颜色
#	tween.tween_property(target, "modulate", Color(1, 1, 1), 0.1)
#	
#	# 这里可以播放命中音效
#	# AudioManager.play_sfx("hit_impact")
#
#func _play_cast_effect(_target: Character, _params: Dictionary = {}) -> void:
#	pass
#
#func _play_heal_cast_effect(_target: Character, _params: Dictionary = {}) -> void:
#	pass
#
## 治疗效果视觉反馈
#func _play_heal_effect(target: Character, _params : Dictionary = {}):
#	var tween = create_tween()
#	
#	# 目标变绿效果（表示恢复）
#	tween.tween_property(target, "modulate", Color(0.7, 1.5, 0.7), 0.2)
#	
#	# 上升的小动画，暗示"提升"
#	var original_pos = target.position
#	tween.tween_property(target, "position", original_pos - Vector2(0, 5), 0.2)
#	tween.tween_property(target, "position", original_pos, 0.1)
#	
#	# 恢复正常颜色
#	tween.tween_property(target, "modulate", Color(1, 1, 1), 0.2)
#
#func _play_hit_effect(_target: Character, _params: Dictionary = {}) -> void:
#	pass
#
#func _play_status_applied_success_effect(_target: Character, _params: Dictionary = {}) -> void:
#	pass
#
##endregion
#
##region 信号处理
#
## 角色死亡信号处理函数
#func _on_character_died(character: Character) -> void:
#	print_rich("[color=purple]" + character.character_name + " 已被击败![/color]")
#	
#	# 从相应列表中移除
#	if player_characters.has(character):
#		player_characters.erase(character)
#	elif enemy_characters.has(character):
#		enemy_characters.erase(character)
#	
#	# 从回合队列中移除
#	if turn_queue.has(character):
#		turn_queue.erase(character)
#	
#	# 如果当前行动者死亡，需要特殊处理
#	if current_turn_character == character:
#		print("当前行动者 " + character.character_name + " 已阵亡。")
#	
#	# 检查战斗是否结束
#	check_battle_end_condition()	
#
### 状态改变处理函数
#func _on_state_changed(_previous_state: BattleStateManager.BattleState, new_state: BattleStateManager.BattleState) -> void:
	## 所有状态下的动作逻辑都在这里
	#match new_state:
		#BattleStateManager.BattleState.START:
			#state_manager.change_state(BattleStateManager.BattleState.ROUND_START)
		#BattleStateManager.BattleState.ROUND_START:
			## 大回合开始，构建回合队列
			#_log_battle_info("[color=yellow][战斗系统][/color] 新的回合开始")
			#if check_battle_end_condition():
				## 战斗已结束，状态已在check_battle_end_condition中切换
				#return
#
			#_build_turn_queue()
			#if action_queue.is_empty():
				#state_manager.change_state(BattleStateManager.BattleState.DEFEAT)
			#else:
				#state_manager.change_state(BattleStateManager.BattleState.TURN_START)
#
		#BattleStateManager.BattleState.TURN_START:
			## 小回合开始，确定当前行动角色
			#if action_queue.is_empty():
				## 所有角色都行动完毕，回合结束
				#state_manager.change_state(BattleStateManager.BattleState.ROUND_END)
				#return
#
			#current_battler = action_queue.pop_front()
			#_log_battle_info("[color=cyan][回合][/color] [color=orange][b]{0}[/b][/color] 的回合开始".format([current_battler.nickname]))
			#current_battler.on_turn_start(self)
			## 根据角色类型决定下一个状态
			#var next_state = BattleStateManager.BattleState.PLAYER_TURN if actors.has(current_battler) else BattleStateManager.BattleState.ENEMY_TURN
			#state_manager.change_state(next_state)
			#turn_changed.emit(current_battler) # 通知UI
#
		#BattleStateManager.BattleState.PLAYER_TURN:
			#pass
#
		#BattleStateManager.BattleState.ENEMY_TURN:
			#await get_tree().create_timer(1.0).timeout
			#execute_enemy_ai()
#
		#BattleStateManager.BattleState.TURN_END:
			## 小回合结束，检查战斗状态
			#if check_battle_end_condition():
				## 战斗已结束，状态已在check_battle_end_condition中切换
				#return
			#current_battler.on_turn_end(self)
			## 进入下一个角色的回合
			#state_manager.change_state(BattleStateManager.BattleState.TURN_START)
#
		#BattleStateManager.BattleState.ROUND_END:
			## 大回合结束，进入新的回合
			#_log_battle_info("[color=yellow][战斗系统][/color] 回合结束")
			#state_manager.change_state(BattleStateManager.BattleState.ROUND_START)
		#BattleStateManager.BattleState.VICTORY:
			#_log_battle_info("[color=green][b]===== 战斗胜利! =====[/b][/color]")
			#battle_ended.emit(true)
		#BattleStateManager.BattleState.DEFEAT:
			#_log_battle_info("[color=red][b]===== 战斗失败... =====[/b][/color]")
			#battle_ended.emit(false)
#endregion
