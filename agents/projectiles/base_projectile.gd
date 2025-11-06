class_name BaseProjectile
extends Node2D

@onready var projectile_sprite: Sprite2D = %ProjectileSprite

@export var projectile_speed : float = 15000
@export var damage_to_deal : float = 1.0
@export var is_crit : bool = false
@export var max_travel_distance : float = 1200


var travelled_distance : float = 0.0


func _physics_process(delta: float) -> void:
	var direction = Vector2.RIGHT.rotated(rotation)
	position += direction * projectile_speed * delta
	
	travelled_distance += projectile_speed * delta
	if travelled_distance > max_travel_distance:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	queue_free()
	if body.has_method("take_damage"):
		body.take_damage(damage_to_deal, is_crit)
