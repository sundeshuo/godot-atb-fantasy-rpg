extends CanvasLayer

# 引用UI元素
@onready var actor_comman: ActionMenu = $ActorComman
@onready var skill_select_menu: SkillSelectMenu = $SkillSelectMenu
@onready var target_selection_menu: TargetSelectionMenu = $TargetSelectionMenu
@onready var info_label: RichTextLabel = %InfoLabel

var battle_manager: BattleManager

func initialize(bm: BattleManager) -> void:
	battle_manager = bm
	
	# 连接角色输入信号
	battle_manager.player_inputed.connect(actor_inputed)
	# 连接攻击指令信号
	actor_comman.attack_pressed.connect(_on_attack_pressed)
	# 连接攻击指令信号
	actor_comman.defend_pressed.connect(_on_defend_pressed)
	# 连接技能指令信号
	actor_comman.skill_pressed.connect(_on_skill_pressed)
	# 连接技能选择信号
	skill_select_menu.skill_selected.connect(_on_skill_selected)
	# 连接技能取消信号
	skill_select_menu.skill_selection_cancelled.connect(_on_skill_cancelled)

func actor_inputed(opts: Dictionary) -> void:
	actor_comman.open(opts)

func _on_attack_pressed() -> void:
	battle_manager.execute_attack()

func _on_defend_pressed() -> void:
	battle_manager.execute_defend()

func _on_skill_pressed() -> void:
	# 请求打开命令窗口时判断过了，如果技能可选那么一定有技能
	skill_select_menu.show_menu(battle_manager.current_battler)

func _on_skill_selected(skill: SkillData) -> void:
	actor_comman.show()
	pass

func _on_skill_cancelled() -> void:
	actor_comman.show()
	pass
