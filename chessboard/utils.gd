extends Object
class_name Utils
## This class is static. DO NOT create any instance of it.
##
## All methods or subclasses are static. All fields are const.

class Chessbroad:
	const TILE_LEN := 256

	static func to_grid_rounded(p3d_pos: Vector2) -> Vector2i:
		return (p3d_pos / TILE_LEN).round()
	
	static func to_grid_ceiled(p3d_pos: Vector2) -> Vector2i:
		return (p3d_pos / TILE_LEN).ceil()
	
	static func to_grid_floored(p3d_pos: Vector2) -> Vector2i:
		return (p3d_pos / TILE_LEN).floor()

	static func to_p3d(grid_pos: Vector2i) -> Vector2:
		return grid_pos * TILE_LEN
