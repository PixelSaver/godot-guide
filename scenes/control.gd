extends Control


func _ready() -> void:
	await get_tree().process_frame
	position = get_viewport_rect().size / 0.2
	size = Vector2(200, 100)
	get_rect().size.
