@tool
class_name CoordGrid
extends Node2D

var PSEUDO_3D: Pseudo3D ## initialized by parent node `$Pseudo3D`

var vertices_1s := PackedVector2Array()
var vertices_10s := PackedVector2Array()
var vertices_100s := PackedVector2Array()

var p3d_transform := Transform2D.IDENTITY ## from grid to viewport
var p3d_transform_inv := Transform2D.IDENTITY ## from viewport to grid


func _physics_process(_delta: float) -> void:
	if PSEUDO_3D:
		var p3d_transform_old := p3d_transform
		p3d_transform = PSEUDO_3D.get_p3d_transform()
		if not p3d_transform.is_equal_approx(p3d_transform_old):
			p3d_transform_inv = p3d_transform.affine_inverse()
			make_grid()
			queue_redraw()


func _draw() -> void:
	var w := sqrt(clampf(PSEUDO_3D.get_true_scale().x, 0, 1))
	draw_multiline(vertices_1s, Color.SLATE_GRAY.lerp(Color.TRANSPARENT, sqrt(1 - w)))
	if vertices_10s.size() != 0:
		var w_tens := clampf(PSEUDO_3D.get_true_scale().x * 4, 0, 1)
		draw_multiline(vertices_10s, Color.DARK_GRAY.lerp(Color.SLATE_GRAY, 1 - w_tens))
	if vertices_100s.size() != 0:
		draw_multiline(vertices_100s, Color.DARK_GRAY)


func make_grid() -> void:
	vertices_1s = PackedVector2Array()
	vertices_10s = PackedVector2Array()
	vertices_100s = PackedVector2Array()
	
	## orthogonal unsigned bounding box of viewport rect projection
	var rect := (p3d_transform_inv * get_viewport_rect()).abs()
	
	var grid_position := Utils.Chessbroad.to_grid_floored(rect.position)
	var grid_end := Utils.Chessbroad.to_grid_ceiled(rect.end)
	var grid_x_count := grid_end.x - grid_position.x
	var grid_y_count := grid_end.y - grid_position.y
	
	var magnitude := func (x: float, n: int) -> bool:
		return is_equal_approx(fmod(x, 10 ** n), 0)
	var choose_target := func (x: float) -> PackedVector2Array:
		if magnitude.call(x, 2):
			return vertices_100s
		elif magnitude.call(x, 1):
			return vertices_10s
		else:
			return vertices_1s
	
	var tmp := PackedVector2Array()
	for i in range(0, grid_x_count + 1):
		var pos := grid_position + Vector2i.RIGHT * i
		tmp = choose_target.call(pos.x)
		tmp.append(Utils.Chessbroad.to_p3d(pos))
		tmp.append(tmp[-1] + Vector2.DOWN * grid_y_count * Utils.Chessbroad.TILE_LEN)
	for j in range(0, grid_y_count + 1):
		var pos := grid_position + Vector2i.DOWN * j
		tmp = choose_target.call(pos.y)
		tmp.append(Utils.Chessbroad.to_p3d(pos))
		tmp.append(tmp[-1] + Vector2.RIGHT * grid_x_count * Utils.Chessbroad.TILE_LEN)
