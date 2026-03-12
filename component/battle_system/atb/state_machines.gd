extends LimboHSM

@onready var idle_state: LimboState = $idle_state
@onready var start_state: LimboState = $start_state
@onready var turn_state: LimboState = $turn_state
@onready var action_state: LimboState = $action_state


func init_state_machines(battle_manager: BattleManager) -> void:
	add_transition(idle_state, start_state, &"idle_to_start")
	add_transition(start_state, turn_state, &"start_to_turn")
	add_transition(turn_state, action_state, &"turn_to_action")
	add_transition(action_state, turn_state, &"action_to_turn")
	
	initialize(battle_manager)
	set_active(true)
