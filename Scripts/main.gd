extends Node
class_name Main

@onready var snake_apple_layer: TileMapLayer = $SnakeApple
@onready var crunch: AudioStreamPlayer2D = $Crunch
@onready var game_over_controls: Control = $CanvasLayer/GameOverControls

@export var snake_head_tile: Vector2i

const SNAKE_HEAD_RIGHT = Vector2i(2,0)
const SNAKE_BODY_SQUARE = Vector2i(7,0)
const APPLE = Vector2i(0,0)
const SNAKE_HEAD_SOURCE_ID = 3
const APPLE_SOURCE_ID = 2

var snake_body = [Vector2i(13,10),Vector2i(14,10), Vector2i(15,10)]
var snake_direction = Vector2i(-1,0)
var apple_position
var add_apple = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GlobalSignal.restart.connect(reset)
	_place_apple()
	_draw_apple()
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	_check_game_over()
	
func _check_apple_eaten():
	if(apple_position == snake_body[0]):
		_place_apple()
		add_apple = true
		GlobalSignal.update_score.emit(snake_body.size()-2)
		crunch.play()

func _check_game_over():
	var head = snake_body[0]
	if(head.x > 20 || head.y < 0 || head.x < 0 || head.y > 20):
		GlobalSignal.game_end.emit(snake_body.size()-3)
		game_over()
	
	for block in snake_body.slice(1,snake_body.size()-1):
		if block == head:
			GlobalSignal.game_end.emit(snake_body.size()-3)
			game_over()
		
func reset():
	game_over_controls.visible = false
	snake_body = [Vector2i(13,10),Vector2i(14,10), Vector2i(15,10)]
	snake_direction = Vector2i(-1,0)
	GlobalSignal.update_score.emit(0)
	

func _place_apple():
	randomize()
	var x = randi_range(0, 19)
	var y = randi_range(1, 19)
	apple_position = Vector2i(x,y)
	
	while snake_body.has(apple_position):
		x = randi_range(0, 19)
		y = randi_range(1, 19)
		apple_position = Vector2i(x,y)
		
func _draw_apple():
	snake_apple_layer.set_cell(apple_position,APPLE_SOURCE_ID, APPLE)
	
func _draw_snake():
	for block_index in snake_body.size():
		var block = snake_body[block_index]
		if block_index == 0:
			var head_dir = relation2(block, snake_body[1])
			if head_dir == 'left':
				snake_apple_layer.set_cell(block,SNAKE_HEAD_SOURCE_ID, Vector2i(3,1))
			if head_dir == 'right':
				snake_apple_layer.set_cell(block,SNAKE_HEAD_SOURCE_ID, Vector2i(2,0))
			if head_dir == 'up':
				snake_apple_layer.set_cell(block,SNAKE_HEAD_SOURCE_ID, Vector2i(2,1))
			if head_dir == 'down':
				snake_apple_layer.set_cell(block,SNAKE_HEAD_SOURCE_ID, Vector2i(3,0))
		elif block_index == snake_body.size()-1:
			var tail_dir = relation2(snake_body[-1], snake_body[-2])
			if tail_dir == 'left':
				snake_apple_layer.set_cell(block,SNAKE_HEAD_SOURCE_ID, Vector2i(0,0))
			if tail_dir == 'right':
				snake_apple_layer.set_cell(block,SNAKE_HEAD_SOURCE_ID, Vector2i(1,0))
			if tail_dir == 'up':
				snake_apple_layer.set_cell(block,SNAKE_HEAD_SOURCE_ID, Vector2i(0,1))
			if tail_dir == 'down':
				snake_apple_layer.set_cell(block,SNAKE_HEAD_SOURCE_ID, Vector2i(1,1))
		else:
			var previous_block = snake_body[block_index-1] - block
			var next_block = snake_body[block_index + 1] - block
			if(previous_block.x == next_block.x):
				snake_apple_layer.set_cell(block,SNAKE_HEAD_SOURCE_ID, Vector2i(4,1))
			elif (previous_block.y == next_block.y):
				snake_apple_layer.set_cell(block,SNAKE_HEAD_SOURCE_ID, Vector2i(4,0))
			elif (previous_block.x == -1 && next_block.y == -1 || previous_block.y == -1 && next_block.x == -1):
				snake_apple_layer.set_cell(block,SNAKE_HEAD_SOURCE_ID,Vector2i(6,1))
			elif (previous_block.x == 1 && next_block.y == 1 || previous_block.y == 1 && next_block.x == 1):
				snake_apple_layer.set_cell(block,SNAKE_HEAD_SOURCE_ID,Vector2i(5,0))
			elif (previous_block.x == -1 && next_block.y == 1 || previous_block.y == 1 && next_block.x == -1):
				snake_apple_layer.set_cell(block,SNAKE_HEAD_SOURCE_ID,Vector2i(6,0))
			elif (previous_block.x == 1 && next_block.y == -1 || previous_block.y == -1 && next_block.x == 1):
				snake_apple_layer.set_cell(block,SNAKE_HEAD_SOURCE_ID,Vector2i(5,1))
			
func relation2(first_block: Vector2i, second_block: Vector2i):
	var block_relation = second_block - first_block
	if block_relation == Vector2i(1,0):
		return 'left'
	if block_relation == Vector2i(-1,0):
		return 'right'
	if block_relation == Vector2i(0,1):
		return 'up'
	if block_relation == Vector2i(0,-1):
		return 'down'	
	
func _move_snake():
	if add_apple:
		_clear_snake_tiles()
		var new_head = snake_body[0] + snake_direction
		snake_body.insert(0, new_head)
		add_apple = false
	else:
		_clear_snake_tiles()
		var new_head = snake_body[0] + snake_direction
		snake_body.insert(0, new_head)
		snake_body.pop_back()
	
func _clear_snake_tiles():
	var snake_blocks = snake_apple_layer.get_used_cells_by_id(SNAKE_HEAD_SOURCE_ID)
	for block in snake_blocks:
		snake_apple_layer.set_cell(block,-1)

func _on_move_snake_timeout() -> void:
	_move_snake()
	_draw_apple()
	_draw_snake()
	_check_apple_eaten()

func _input(event: InputEvent) -> void:
	if event.is_action("ui_up"):
		if not snake_direction == Vector2i(0,1):
			snake_direction = Vector2i(0,-1)
	if event.is_action("ui_down"):
		if not snake_direction == Vector2i(0,-1):
			snake_direction = Vector2i(0,1)
	if event.is_action("ui_left"):
		if not snake_direction == Vector2i(1,0):
			snake_direction = Vector2i(-1,0)
	if event.is_action("ui_right"):
		if not snake_direction == Vector2i(-1,0):
			snake_direction = Vector2i(1,0)
			
func game_over():
	game_over_controls.visible = true
