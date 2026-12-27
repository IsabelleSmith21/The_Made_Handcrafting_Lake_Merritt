@tool
extends Node3D

@export var title = ""
@export var description = ""

@export var mesh : Node


func get_title():
	return title

func get_description():
	return description


@export_tool_button("Generate Collision", "Callable") var action_button = generate_collision

func generate_collision():
	print('Generating convex collision')
	mesh.create_convex_collision(true,true)
	#await get_tree().process_frame
	#mesh.find_children("")
