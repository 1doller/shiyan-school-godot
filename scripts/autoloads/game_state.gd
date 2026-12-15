extends Node
## 全局游戏状态：开局捏人界面写入，各关卡/系统读取。
## 作为 autoload 注册（project.godot [autoload] 段，名称 GameState）。

## 玩家（狗）名字，捏人界面 LineEdit 写入，最长 8 字符
var player_name: String = ""

## 品种：&"dahuang" / &"beagle" / &"teddy" / &"golden"
var breed: StringName = &"dahuang"

## 性别：&"male" / &"female"
var gender: StringName = &"male"

const BREED_DISPLAY_NAMES: Dictionary = {
	&"dahuang": "大黄",
	&"beagle": "比格",
	&"teddy": "泰迪",
	&"golden": "金毛",
}

const GENDER_DISPLAY_NAMES: Dictionary = {
	&"male": "男生",
	&"female": "女生",
}


## 品种的中文显示名；传 &"" 时取当前 breed
func breed_display_name(p_breed: StringName = &"") -> String:
	if p_breed == &"":
		p_breed = breed
	return BREED_DISPLAY_NAMES.get(p_breed, str(p_breed))


## 性别的中文显示名；传 &"" 时取当前 gender
func gender_display_name(p_gender: StringName = &"") -> String:
	if p_gender == &"":
		p_gender = gender
	return GENDER_DISPLAY_NAMES.get(p_gender, str(p_gender))


## 恢复默认值（重开一局时调用）
func reset() -> void:
	player_name = ""
	breed = &"dahuang"
	gender = &"male"

# TODO(数值加成，仅设计备忘，暂不实现):
# - 大黄 dahuang: 均衡，移动速度 +10%（野狗跑得快）
# - 比格 beagle: 侦查，气味/线索侦测范围 +50%（鼻子最灵）
# - 泰迪 teddy: 讨食，向学生讨食成功率 +20%（学生最爱）
# - 金毛 golden: 家人线，父母认出自己的判定更宽松（家人线加成）
