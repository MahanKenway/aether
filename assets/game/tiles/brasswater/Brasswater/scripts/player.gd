extends CharacterBody2D
## A foot-anchored, four-direction top-down controller.
@export var walk_speed: float = 130.0
@export var run_speed: float = 220.0
var route: PackedVector2Array = PackedVector2Array()
var overview: bool = false
var facing: String = "down"
@onready var sprite: AnimatedSprite2D = $Sprite

func _physics_process(_delta: float) -> void:
    if overview:
        velocity = Vector2.ZERO
        sprite.stop()
        return
    var direction: Vector2 = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    var keys: Vector2 = Vector2(
        float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
        float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
    if keys.length_squared() > 0.0:
        direction = keys.normalized()
    if direction.length_squared() > 0.0:
        route.clear()
    elif not route.is_empty():
        while not route.is_empty() and global_position.distance_to(route[0]) < 6.0:
            route.remove_at(0)
        if not route.is_empty():
            direction = global_position.direction_to(route[0])
    var speed: float = run_speed if Input.is_physical_key_pressed(KEY_SHIFT) else walk_speed
    velocity = direction * speed
    move_and_slide()
    if direction.length_squared() > 0.001:
        if absf(direction.x) > absf(direction.y):
            facing = "right" if direction.x > 0.0 else "left"
        else:
            facing = "down" if direction.y > 0.0 else "up"
        sprite.play(facing)
        sprite.speed_scale = 1.5 if speed == run_speed else 1.0
    else:
        sprite.stop()
        sprite.frame = 0
