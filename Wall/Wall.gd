@tool
extends StaticBody2D
var PowerUp = load("res://PowerUp/PowerUp.tscn")


# Can the wall be destroyed
@export var destroyable: bool = false: set = set_destroyable

@export var power_up_chance: int = 25


func set_destroyable(value):
    destroyable = value

    if has_node("AnimatedSprite2D"):
        var sprite = $AnimatedSprite2D

        if destroyable:
            sprite.animation = "wall"
        else:
            sprite.animation = "block"


func destroy(destroyer):
    if !destroyable:
        return

    if randi() % 100 < power_up_chance:
        var power_up = PowerUp.instantiate()
        power_up.bonus_type = power_up.get_random()
        power_up.position = position

        var current_scene = get_tree().get_current_scene()
        current_scene.add_child.call_deferred(power_up)

    queue_free()
