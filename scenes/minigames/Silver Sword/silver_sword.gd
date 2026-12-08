extends TopDownMinigame
## Silver Sword: arena superviviente de vista cenital.

signal game_over
signal life_lost(new_lives: int)
signal score_changed(new_score: int)

const SPAWN_MARGIN: float = 32.0
const DAMAGE_COOLDOWN: float = 0.8

@onready var _spawner: EnemySpawner = $EnemySpawner
@onready var _score_label: Label = $HUD/ScoreLabel
@onready var _lives_label: Label = $HUD/LivesLabel
@onready var _damage_timer: Timer = $DamageTimer

var _displayed_lives: int = 3
var _game_over: bool = false


func _ready() -> void:
	super._ready()
	_player.speed = 190.0
	_player.add_to_group("players")
	_player.global_position = get_viewport_rect().size * 0.5

	_spawner.enemy_spawned.connect(_on_enemy_spawned)
	_create_spawn_points()
	_damage_timer.wait_time = DAMAGE_COOLDOWN
	_displayed_lives = GameManager.lives

	if not GameManager.score_changed.is_connected(_on_score_changed):
		GameManager.score_changed.connect(_on_score_changed)
	_score_label.text = "Puntos: %d" % GameManager.score
	_lives_label.text = "Vidas: %d" % GameManager.lives
	queue_redraw()


func _draw() -> void:
	var arena_size := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, arena_size), Color("#172a28"))
	for x in range(24, int(arena_size.x), 48):
		draw_line(Vector2(x, 0), Vector2(x, arena_size.y), Color("#29413a"), 1.0)
	for y in range(24, int(arena_size.y), 48):
		draw_line(Vector2(0, y), Vector2(arena_size.x, y), Color("#29413a"), 1.0)
	draw_rect(Rect2(Vector2(8, 8), arena_size - Vector2(16, 16)), Color("#a5c5a5"), false, 3.0)


func _create_spawn_points() -> void:
	var size := get_viewport_rect().size
	var positions: Array[Vector2] = [
		Vector2(SPAWN_MARGIN, SPAWN_MARGIN),
		Vector2(size.x - SPAWN_MARGIN, SPAWN_MARGIN),
		Vector2(SPAWN_MARGIN, size.y - SPAWN_MARGIN),
		Vector2(size.x - SPAWN_MARGIN, size.y - SPAWN_MARGIN),
	]
	for point in positions:
		var marker := Marker2D.new()
		marker.position = point
		_spawner.add_child(marker)


func _on_enemy_spawned(enemy: Node) -> void:
	if enemy is SilverSwordEnemy:
		enemy.player_touched.connect(_on_enemy_player_touched)


func _on_enemy_player_touched(player: Node2D) -> void:
	if _game_over or player != _player or not _damage_timer.is_stopped():
		return
	_damage_timer.start()
	GameManager.lose_life()


func _on_score_changed(new_score: int) -> void:
	_score_label.text = "Puntos: %d" % new_score
	score_changed.emit(new_score)


func _on_lives_changed(new_lives: int) -> void:
	_lives_label.text = "Vidas: %d" % new_lives
	if new_lives < _displayed_lives:
		life_lost.emit(new_lives)
	_displayed_lives = new_lives
	if new_lives <= 0 and not _game_over:
		_game_over = true
		game_over.emit()
