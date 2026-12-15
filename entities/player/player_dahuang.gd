class_name PlayerDahuang
extends CharacterBody2D
## 主角大黄：键盘/摇杆（ui_* 输入动作）四方向行走。
## 动画：walk_<dir> 两帧循环；静止时播 idle_<dir>（dir 为当前朝向）。

@export var speed: float = 140.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var _facing: StringName = &"down"


func _physics_process(_delta: float) -> void:
	var input_vec: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = input_vec * speed
	move_and_slide()
	_update_animation(input_vec)


func _update_animation(input_vec: Vector2) -> void:
	if input_vec != Vector2.ZERO:
		# |x|>|y| 取左右，否则取上下
		if absf(input_vec.x) > absf(input_vec.y):
			_facing = &"right" if input_vec.x > 0.0 else &"left"
		else:
			_facing = &"down" if input_vec.y > 0.0 else &"up"
		sprite.play(&"walk_" + _facing)
	else:
		sprite.play(&"idle_" + _facing)
