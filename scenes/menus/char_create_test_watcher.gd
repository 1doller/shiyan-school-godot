extends Node
## 【临时自测辅助】由 CharCreate 自测模式实例化并挂到 SceneTree.root，
## 切换场景后存活，负责数帧、打第二张截图、退出。正式流程不使用本脚本。

var frames: int = 0
var shot_path: String = ""


func _process(_delta: float) -> void:
	frames += 1
	if frames == 5:
		var current: Node = get_tree().current_scene
		print("[CharCreateTest] 当前场景: %s" % (
			current.scene_file_path if current != null else "(null)"))
		print("[CharCreateTest] GameState: 名字=%s 品种=%s(%s) 性别=%s(%s)" % [
			GameState.player_name,
			GameState.breed, GameState.breed_display_name(),
			GameState.gender, GameState.gender_display_name(),
		])
	if frames == 40:
		var img := get_tree().root.get_texture().get_image()
		img.save_png(shot_path)
		print("[CharCreateTest] 截图2已保存: %s" % shot_path)
		get_tree().quit()
