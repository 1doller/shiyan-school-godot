extends Node2D
## 首关「校园总图可行走关卡」。
## 背景 MAP-00 等比缩放铺满 720×1280 视口，无相机（固定视角）。
## 碰撞区全部手画（见场景内各 StaticBody2D 的注释）。

## 碰撞区清单（StaticBody2D，均为矩形，坐标为 720×1280 屏幕坐标）：
##   WallTop          顶部围墙（图最上方矮墙线以上区域）
##   WallLeft         左侧围墙（图左缘纵向砖墙）
##   WallRight        右侧围栏（图右缘纵向围栏）
##   WallBottomLeft   底部围墙·校门以左（操场下方横向砖墙）
##   WallBottomRight  底部围墙·校门以右
##   LakeDeep         深水湖（屎湖）·校门栈桥尽头以下的整片水域
##   BuildingMain     顶部主教学楼楼体
##   BuildingMainStairs 主教学楼中央台阶/门廊（凸出楼体部分）
##   BuildingLeft     左侧副楼（图左侧带附属小屋的建筑）
##   BuildingRight    右侧副楼（图右侧独立建筑）
## 中间的操场跑道、沙坑、球门、单杠等视为可行走装饰，不挡路。

## ---- 自测代码（已停用）----
## 开启方式：把场景根节点的 self_test 勾为 true，再运行
##   Godot --path game --quit-after 400
## 行为：前 100 帧向右走，再 100 帧向下走，第 210 帧截图存到
## screenshot_level.png 并退出。
@export var self_test: bool = false

const SELF_TEST_SAVE_PATH: String = "C:/Users/adoller/Documents/kimi/tasks/2026-09-13/12-14-29-739d17ae/screenshot_level.png"

var _test_frame: int = 0


func _physics_process(_delta: float) -> void:
	if not self_test:
		return
	_test_frame += 1
	if _test_frame <= 100:
		Input.action_press("ui_right")
	elif _test_frame == 101:
		Input.action_release("ui_right")
		Input.action_press("ui_down")
	elif _test_frame == 201:
		Input.action_release("ui_down")
	elif _test_frame == 210:
		# 等当帧渲染完再抓屏，否则可能拿到上一帧
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		var err: Error = img.save_png(SELF_TEST_SAVE_PATH)
		print("[self_test] screenshot saved, err=", err)
		get_tree().quit()
