@tool
class_name Indicator
extends Node2D

@export var grid_radius := 5

var edges := PackedVector2Array()
var vertices := PackedColorArray()


func _ready() -> void:
	make_grid()


func _physics_process(_delta: float) -> void:
	if not Engine.is_editor_hint():
		position = %TileMapLayers.get_local_mouse_position() # INFO: to avoid un-sync
	var position_old := position
	position = Utils.Chessbroad.to_p3d(Utils.Chessbroad.to_grid_rounded(position))
	if not position.is_equal_approx(position_old):
		if Engine.is_editor_hint():
			make_grid()
		queue_redraw()


func _draw() -> void:
	draw_multiline_colors(edges, vertices)


#func _unhandled_input(event: InputEvent) -> void:
	#if event is InputEventMouseMotion:
		#position = %NodeP3D.get_local_mouse_position()


func make_grid() -> void:
	var fade := func (i: int, j: int) -> float:
		return sqrt(1 - clampf(maxi(absi(i), absi(j)) / (1.0 * grid_radius) , 0, 0.9))
	
	edges = PackedVector2Array()
	vertices = PackedColorArray()
	for i in range(-grid_radius, grid_radius + 1):
		for j in range(-grid_radius, grid_radius + 1):
			edges.append(Vector2(i - 0.5, j) * Utils.Chessbroad.TILE_LEN)
			edges.append(Vector2(i + 0.5, j) * Utils.Chessbroad.TILE_LEN)
			vertices.append(Color(Color.GREEN, fade.call(i, j)))
			edges.append(Vector2(i, j - 0.5) * Utils.Chessbroad.TILE_LEN)
			edges.append(Vector2(i, j + 0.5) * Utils.Chessbroad.TILE_LEN)
			vertices.append(Color(Color.CYAN, fade.call(i, j)))
