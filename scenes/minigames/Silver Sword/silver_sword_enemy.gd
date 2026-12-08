class_name SilverSwordEnemy
extends ChaserEnemy

signal player_touched(player: Node2D)

var _defeated: bool = false


func _on_hurt_area_area_entered(area: Area2D) -> void:
	if _defeated or not area.is_in_group("projectiles"):
		return
	_defeated = true
	GameManager.add_score(10)
	queue_free()


func _on_contact_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("players"):
		player_touched.emit(body)
