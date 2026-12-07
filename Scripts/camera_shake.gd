extends Camera2D


var trauma: float = 0.0
@export var decay: float = 1.5
@export var max_offset: Vector2 = Vector2(30, 20)
@export var max_roll: float = 0.1
@export var noise_speed: float = 60.0

var noise: FastNoiseLite = FastNoiseLite.new()
var noise_time: float = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GameManager.player_life_changed.connect(_on_player_life_changed)
	noise.seed = randi()
	noise.frequency = 0.5


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	trauma = max(trauma - (decay*delta),0.0)
	var shake : float = trauma * trauma
	noise_time += delta * noise_speed
	offset = Vector2(noise.get_noise_2d(noise_time, 0.0), noise.get_noise_2d(noise_time, 100.0)) * max_offset * shake
	rotation = noise.get_noise_2d(noise_time, 200.0) * max_roll * shake
	
func add_trauma(amount: float) -> void:
	trauma = min(trauma + amount, 1.0)

func _on_player_life_changed(life: int) -> void:
	if life <= 0:
		add_trauma(1.0)
	else:
		add_trauma(0.5)
