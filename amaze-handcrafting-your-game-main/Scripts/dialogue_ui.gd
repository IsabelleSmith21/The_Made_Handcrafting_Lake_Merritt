extends CanvasLayer

@export var title : Label
@export var description : Label

func is_bubble_visible():
	return self.is_visible()

func show_bubble(_title, _description):
	title.text = _title
	description.text = _description
	
	self.visible = true

func hide_bubble():
	title.text = ""
	description.text = ""
	self.visible = false
	
