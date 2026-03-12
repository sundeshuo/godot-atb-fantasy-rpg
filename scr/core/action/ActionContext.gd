extends RefCounted
class_name ActionContext

## 行动上下文

## 行动发起者
var user: Battler = null
## 选定的目标
var target: Battler = null
## 技能
var skill: SkillData = null

func _init(_user: Battler, _target: Battler, _skill: SkillData):
	user = _user
	target = _target
	skill = _skill
