extends CharacterBody2D
var Bomb = load("res://Bomb/Bomb.tscn")


# Moving speed of the player
@export var speed = 75 # (int, 1, 5000)

@export var max_bomb_count = 1 # (int, 1, 500)
@export var power = 2 # (int, 1, 500)

enum SICKNESS {
    NONE,
    INVERSED,
    SLOW,
    WEAK,
    SPAM
}

var screensize
var alive = true
var controlable = true: set = set_controlable
var sickness = SICKNESS.NONE

@export var slow_speed = 40 # (int, 1, 500)

@export var can_kick: bool = false


func _ready():
    screensize = get_viewport_rect().size


func _process(delta):
    animate()


func _physics_process(delta):
    if !alive or !controlable:
        return
    update_velocity()
    if velocity.is_zero_approx():
        return

    move_and_slide()
    for i in range(get_slide_collision_count()):
        var collider = get_slide_collision(i).get_collider()
        if collider is Node:
            collide(collider)


func update_velocity():
    velocity = Vector2()
    if Input.is_action_pressed("ui_right"):
        velocity.x += 1
    if Input.is_action_pressed("ui_left"):
        velocity.x -= 1
    if Input.is_action_pressed("ui_down"):
        velocity.y += 1
    if Input.is_action_pressed("ui_up"):
        velocity.y -= 1

    if sickness == SICKNESS.SLOW:
        velocity = velocity.normalized() * slow_speed
    else:
        velocity = velocity.normalized() * speed

    if sickness == SICKNESS.INVERSED:
        velocity *= -1


func _input(event):
    if !controlable or !alive:
        return
    if event.is_action_pressed("ui_action") or sickness == SICKNESS.SPAM:
        spawn_bomb()


func _on_animation_finished():
    if alive:
        return

    var current_scene = get_tree().get_current_scene()
    current_scene.game_over()

    queue_free()


func set_controlable(value):
    controlable = value

    $AnimatedSprite2D.stop()


func collide(collider):
    if collider.is_in_group("Enemy"):
        die()
    elif collider.is_in_group("Bomb") and can_kick:
        # Kicking direction
        var delta = Vector2(
            position.x - collider.position.x,
            position.y - collider.position.y
        )

        var direction

        if delta.abs().x > 8:
            if delta.x <= 0:
                direction = Vector2(-1, 0)
            else:
                direction = Vector2(1, 0)
        else:
            if delta.y <= 0:
                direction = Vector2(0, -1)
            else:
                direction = Vector2(0, 1)

        collider.kick(direction)


func destroy(destroyer):
    die()


func die():
    var sprite = $AnimatedSprite2D
    sprite.animation = "die"
    sprite.play()

    velocity = Vector2(0, 0)

    alive = false


func animate():
    if !has_node("AnimatedSprite2D") or !alive or !controlable:
        return

    # animation
    var sprite = $AnimatedSprite2D

    if velocity.length() > 0:
        if velocity.x > 0:
            sprite.animation = "right"
        elif velocity.x < 0:
            sprite.animation = "left"
        elif velocity.y > 0:
            sprite.animation = "down"
        elif velocity.y < 0:
            sprite.animation = "up"

        sprite.play()
    else:
        var current_animation = sprite.animation
        if current_animation == "right":
            sprite.animation = "idle_right"
        elif current_animation == "left":
            sprite.animation = "idle_left"
        elif current_animation == "up":
            sprite.animation = "idle_up"
        elif current_animation == "down":
            sprite.animation = "idle_down"

        sprite.stop()


func get_level_position():
    var x = floor((position.x + 8) / 16)
    var y = floor((position.y + 8) / 16)

    return Vector2(x, y)


func spawn_bomb():
    var bomb_count = get_tree().get_nodes_in_group("player_bomb").size()
    if bomb_count >= max_bomb_count:
        return

    var bomb = Bomb.instantiate()

    bomb.position = get_level_position() * 16

    if sickness == SICKNESS.WEAK:
        bomb.power = 1
    else:
        bomb.power = power

    var current_scene = get_tree().get_current_scene()
    current_scene.add_child(bomb)
    bomb.set_owner(current_scene)
    bomb.add_to_group("player_bomb")


func power_up(bonus):
    if sickness != SICKNESS.NONE and bonus != "sick":
        sickness = SICKNESS.NONE
        return

    match bonus:
        "power":
            power += 1
        "speed":
            speed += 35
        "bomb":
            max_bomb_count += 1
        "kick":
            can_kick = true
        "punch":
            print("Not implemented yet")
        "sick":
            var l_sickness = [
                SICKNESS.INVERSED,
                SICKNESS.SLOW,
                SICKNESS.WEAK,
                SICKNESS.SPAM
            ]
            sickness = l_sickness[randi() % l_sickness.size()]
        _:
            print("Wrong power up type: ", bonus)
