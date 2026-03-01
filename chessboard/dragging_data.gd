class_name DraggingData

static var PSEUDO_3D: Pseudo3D ## initialized by parent node `$Pseudo3D`
static var TILE_MAP_LAYERS: Node2D ## initialized by parent node `$Pseudo3D`

static var offset_start: Vector2:
	get:
		## assert that only be called when `dragging["mmb_default"]` is not null
		return (PSEUDO_3D.dragging["mmb_default"].impl as ImplMMB).offset_start
	set(value):
		(PSEUDO_3D.dragging["mmb_default"].impl as ImplMMB).offset_start = value

var mouse_pos_start := Vector2(0, 0)
var impl: ImplBase


static func is_offset_dragging() -> bool:
	return PSEUDO_3D.dragging["mmb_default"] is DraggingData


func _init(event_name: String, mouse_pos: Vector2) -> void:
	mouse_pos_start = mouse_pos
	
	## assert that `event_name` exists in `PSEUDO_3D.dragging`
	match event_name:
		"mmb_default":
			impl = ImplMMB.new(self)
		"mrb_default":
			impl = ImplMRB.new(self)
		_:
			assert(false, "someone forgot to add a factory ctor for %s" % event_name)


func drag(e: InputEventMouseMotion) -> void:
	impl.drag(e.position - mouse_pos_start)



class ImplBase:
	var dd: DraggingData
	
	
	func _init(dragging_data: DraggingData) -> void: ## virtual
		dd = dragging_data
	
	
	func drag(_mouse_pos_delta: Vector2) -> void: ## virtual
		pass



class ImplMMB:
	extends ImplBase
	
	var offset_start := Vector2(0, 0)
	
	
	func _init(dragging_data: DraggingData) -> void:
		super(dragging_data)
		offset_start = dd.PSEUDO_3D.offset
		#offset_start = dd.TILE_MAP_LAYERS.global_position
	
	
	func drag(mouse_pos_delta: Vector2) -> void:
		dd.PSEUDO_3D.offset = offset_start + mouse_pos_delta
		#dd.TILE_MAP_LAYERS.global_position = offset_start + mouse_pos_delta / dd.PSEUDO_3D.scale



class ImplMRB:
	extends ImplBase
	
	var theta_start := 0.0
	var phi_start := 0.0
	
	
	func _init(dragging_data: DraggingData) -> void:
		super(dragging_data)
		theta_start = dd.PSEUDO_3D.theta
		phi_start = dd.PSEUDO_3D.phi
	
	
	func drag(mouse_pos_delta: Vector2) -> void:
		dd.PSEUDO_3D.theta = theta_start - mouse_pos_delta.x / dd.PSEUDO_3D.DRAGGING_SPEED
		dd.PSEUDO_3D.phi = phi_start - mouse_pos_delta.y / dd.PSEUDO_3D.DRAGGING_SPEED
