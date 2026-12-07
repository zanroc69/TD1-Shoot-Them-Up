class_name Enemy

extends Area2D

@export var speed: float = 200.0
@export var max_life: int = 2
@export var score_value: int = 100
@export var knockback: float = 300.0
@export var knockback_recovery: float = 900.0
@export var explosion_scene: PackedScene

var life: int
var velocity: Vector2

@onready var sprite: Sprite2D = $Sprite2D
@onready var flash_timer: Timer = $FlashTimer
@export var debris_scene: PackedScene
var scale_tween: Tween

func _ready() -> void:
	life = max_life
	velocity = Vector2.DOWN * speed
	sprite.scale = Vector2.ZERO
	scale_tween = create_tween()
	scale_tween.tween_property(sprite, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# --- 1.4 : descend vers le bas de l'écran, et disparaît une fois sorti
func _physics_process(delta: float) -> void:
	# Juice : après un knockback, on revient progressivement à la vitesse normale
	velocity = velocity.move_toward(Vector2.DOWN * speed, knockback_recovery * delta)
	position += velocity * delta
	# global_position : l'ennemi est enfant du spawner, placé au-dessus de l'écran
	if global_position.y > 800.0:
		queue_free()

func take_damage(amount: int) -> void:
	life -= amount
	if life <= 0:
		die(true)
		return

	# Juice : flash blanc + knockback
	sprite.modulate = Color(10, 10, 10)
	flash_timer.start()
	velocity.y = -knockback
		# Juice : squash & stretch
	if scale_tween:
		scale_tween.kill()
	sprite.scale = Vector2(1.3, 0.7)
	scale_tween = create_tween()
	scale_tween.tween_property(sprite, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

func _on_flash_timer_timeout() -> void:
	sprite.modulate = Color.WHITE

func die(killed_by_player: bool) -> void:
	if killed_by_player:
		GameManager.add_score(score_value)  # 1.5
		spawn_floating_score()

	# Juice : une explosion à la place de l'ennemi
	var explosion: Node2D = explosion_scene.instantiate()
	explosion.global_position = global_position
	get_tree().current_scene.add_child(explosion)
	
	var debris: Node2D = debris_scene.instantiate()
	debris.global_position = global_position
	get_tree().current_scene.add_child(debris)
	
	get_viewport().get_camera_2d().add_trauma(0.45)
	GameManager.hitstop(0.04)
	queue_free()

func spawn_floating_score() -> void:
	var label: Label = Label.new()
	label.text = "+%d" % score_value
	label.add_theme_font_size_override("font_size", 32)
	label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)
	label.z_index = 10
	get_tree().current_scene.add_child(label)
	label.global_position = global_position - label.get_minimum_size() / 2
	var tween: Tween = label.create_tween().set_parallel()
	tween.tween_property(label, "position:y", label.position.y - 80.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, 0.8).set_delay(0.3)
	tween.finished.connect(label.queue_free)

# Contact direct avec le joueur
func _on_area_entered(area: Area2D) -> void:
	if area is Player:
		area.take_damage(1)
		die(false)
