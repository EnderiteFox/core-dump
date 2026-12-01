extends Node

const SAVE_PATH: String = "user://settings.ini"

var username: String
var server_ip: String
var server_port: String
var sensitivity: float


func _ready() -> void:
	load_settings()
	self.tree_exiting.connect(save_settings)

	# Set settings from command line
	var user_args: PackedStringArray = OS.get_cmdline_user_args()
	for i in range(user_args.size()):
		if user_args[i] == "--username":
			if i + 1 >= user_args.size():
				push_error("Missing username")
			else:
				push_warning("Set username to ", user_args[i + 1])
				username = user_args[i + 1]


func save_settings() -> void:
	var config := ConfigFile.new()
	
	config.set_value("Profile", "username", username)
	config.set_value("Server", "server_ip", server_ip)
	config.set_value("Server", "server_port", server_port)
	config.set_value("Input", "sensitivity", sensitivity)
	
	var error: int = config.save(SAVE_PATH)
	if error:
		push_error("Couldn't save config with error: ", error)


func load_settings() -> void:
	var config := ConfigFile.new()
	var error: int = config.load(SAVE_PATH)
	
	match error:
		Error.OK:
			pass
		Error.ERR_FILE_NOT_FOUND:
			print("Settings not found, using default values")
		_:
			push_error("Failed to load settings")
	
	username = config.get_value("Profile", "username", "")
	server_ip = config.get_value("Server", "server_ip", "127.0.0.1")
	server_port = config.get_value("Server", "server_port", "25765")
	sensitivity = config.get_value("Input", "sensitivity", 15)
