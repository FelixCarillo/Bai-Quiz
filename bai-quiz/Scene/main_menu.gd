extends Node2D
@onready var file_dialog: FileDialog = $Button_Manager/FileDialog

var quiz_data: Array = []
var questions: Array = []
var file_path: String = ""

var current_question_index = 0
var user_answer: String = ""

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	setup_file_dialog()
	file_dialog.file_selected.connect(_on_file_selected)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_insert_questions_button_pressed() -> void:
	file_dialog.show()
	

func setup_file_dialog():
	file_dialog.access = FileDialog.ACCESS_FILESYSTEM
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.title = "Select File"
	if OS.get_name() == "Android":
		file_dialog.root_subfolder = "/storage/emulated/0"

func _on_file_selected(path: String) -> void:
	var file = FileAccess.open(path, FileAccess.READ_WRITE)
	if file:
		var content = file.get_as_text()
		file.close()
		
		# Parse the JSON content
		var json = JSON.new()
		var error = json.parse(content)
		if error == OK:
			var data = json.get_data()
			if data is Array:
				quiz_data = data
				print("Loaded %d questions" % quiz_data.size())
				file_path = path
				start_quiz()
				for n in quiz_data.size():
					pass
			else:
				print("JSON file does not contain an array at the root")
		else:
			print("Failed to parse JSON: ", json.get_error_message())
	else:
		print("Error opening file: ", path)

func prepare_quiz(index: int) -> void:
	if index < 0 or index >= quiz_data.size():
		return
	var question = quiz_data[index]
	var question_type = question["type"]
	var question_text = question["question"]
	
	print("Question %d: %s" % [index + 1, question_text])
	
	if question_type == "true_false":
		print("Answer: True or False")
		# Show True/False buttons
	elif question_type == "multiple_choice":
		var options = question["options"]
		print("Options: ", options)
		# Show options as buttons
	elif question_type == "type_in":
		print("Type your answer")
		# Show a text input field

func check_answer(user_answer) -> void:
	var q = questions[current_question_index]
	var correct = false
	match q["type"]:
		"true_false":
			correct = (user_answer == q["answer"])
		"multiple_choice":
			correct = (user_answer == q["answer"])  # user_answer should be index
		"type_in":
			# Case-insensitive string comparison
			correct = (user_answer.to_lower() == q["answer"].to_lower())
	
	if correct:
		print("Correct!")
	else:
		print("Wrong...")
	current_question_index += 1
	if current_question_index < questions.size():
		prepare_quiz(current_question_index)
	else:
		print("Quiz finished!")

func start_quiz() -> void:
	# Example: print the first question to verify
	if quiz_data.size() > 0:
		#var first_question = quiz_data[0]
		#print("First question: ", first_question["question"])
		#print(quiz_data)
		print(file_path)
	else:
		print("No questions loaded")
