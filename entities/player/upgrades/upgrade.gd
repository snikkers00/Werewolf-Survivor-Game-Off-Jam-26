extends Resource
class_name Upgrade

enum AttackType {
	NONE,
	CLAW,
	BITE,
	ALL
}

enum StatModified {
	HEALTH,
	DAMAGE,
	ATTACK_SPEED,
	MOVEMENT_SPEED,
	RESOURCE_GAIN,
	XP_GAIN
}

@export var name : String
@export var description : String
@export var stat_modifiers : Dictionary[StatModified, float]
@export var icon : Texture2D
@export var attack_type : AttackType