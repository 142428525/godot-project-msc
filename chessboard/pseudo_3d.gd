@tool
class_name Pseudo3D
extends CanvasLayer

@export_range(100, 500) var DRAGGING_SPEED := 300
@export var DEFAULT_SCALE := 0.25
@export_range(1, 1.5, 0.01, "exp") var RATIO := 1.1

@export var theta := 0.0
@export var phi := 0.0
@export_range(-15, 15) var scale_level := 0

var dragging: Dictionary[String, DraggingData] = {
	"mmb_default": null,
	"mrb_default": null
}


func _enter_tree() -> void:
	(%CoordGrid as CoordGrid).PSEUDO_3D = self
	DraggingData.PSEUDO_3D = self
	DraggingData.TILE_MAP_LAYERS = %TileMapLayers


func _physics_process(_delta: float) -> void:
	offset = get_viewport().size / 2
	theta = fmod(theta, TAU)
	phi = clampf(phi, 0, 5 * PI / 12)
	%NodeP3D.global_rotation = theta
	scale = get_true_scale()
	scale.y *= cos(phi)
	
	#%Label.text = "offset: %v\nphi: %f\ntps: %f" % [offset, phi, 1 / _delta]


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var e: InputEventMouseButton = event
		
		if e.pressed:
			for k: String in dragging:
				if e.is_action(k) and not dragging[k]:
					dragging[k] = DraggingData.new(k, e.position)
		else:
			for k: String in dragging:
				if e.is_action(k) and dragging[k]:
					dragging[k] = null
		
		if e.is_action_pressed("mwu_default") and scale_level < 15:
			# WARNING: are both of them in viewport coord????? same below
			offset = e.position.lerp(offset, RATIO)
			#%TileMapLayers.global_position = e.position.lerp(%TileMapLayers.global_position, RATIO)
			if DraggingData.is_offset_dragging():
				DraggingData.offset_start = e.position.lerp(DraggingData.offset_start, RATIO)
			scale_level += 1
			scale = get_true_scale()
		elif e.is_action_pressed("mwd_default") and scale_level > -15:
			offset = e.position.lerp(offset, 1 / RATIO)
			#%TileMapLayers.global_position = e.position.lerp(%TileMapLayers.global_position, 1 / RATIO)
			if DraggingData.is_offset_dragging():
				DraggingData.offset_start = e.position.lerp(DraggingData.offset_start, 1 / RATIO)
			scale_level -= 1
			scale = get_true_scale()
	
	if event is InputEventMouseMotion:
		for k: String in dragging:
			if dragging[k]:
				dragging[k].drag(event as InputEventMouseMotion)


func get_true_scale() -> Vector2:
	return Vector2(DEFAULT_SCALE, DEFAULT_SCALE) * RATIO ** scale_level


func get_p3d_transform() -> Transform2D:
	return transform * %NodeP3D.transform
