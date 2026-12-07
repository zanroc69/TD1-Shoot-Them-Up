class_name Bullet

extends Area2D

@export var speed: float = 900.0
@export var damage: int = 1
@export var hit_effect_scene: PackedScene
@export var trail_length: int = 8
@export var trail_color: Color = Color(0.4, 0.8, 1.0)

var trail: Line2D

func _ready() -> void:
	trail = Line2D.new()
	trail.width = 8.0
	trail.top_level = true
	trail.z_index = -1
	var gradient: Gradient = Gradient.new()
	gradient.set_color(0, Color(trail_color, 0.0))
	gradient.set_color(1, Color(trail_color, 0.7))
	trail.gradient = gradient
	trail.begin_cap_mode = Line2D.LINE_CAP_ROUND
	trail.end_cap_mode = Line2D.LINE_CAP_ROUND
	add_child(trail)

# --- 1.3 : le tir avance tout droit, dans la direction de sa rotation
func _physics_process(delta: float) -> void:
	position += Vector2.UP.rotated(rotation) * speed * delta
	trail.add_point(global_position)
	if trail.get_point_count() > trail_length:
		trail.remove_point(0)
	if abs(position.y) > 1000.0:
		queue_free()

# --- 1.4 : ce sont les layers/masks qui décident qui on peut toucher
func _on_area_entered(area: Area2D) -> void:
	if area.has_method("take_damage"):
		area.take_damage(damage)

	# Juice : étincelles à l'impact
	if hit_effect_scene:
		var hit_effect: Node2D = hit_effect_scene.instantiate()
		hit_effect.global_position = global_position
		get_tree().current_scene.add_child(hit_effect)
	queue_free()
