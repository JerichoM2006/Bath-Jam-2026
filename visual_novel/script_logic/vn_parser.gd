# vn_parser.gd
@tool
class_name VNParser
extends RefCounted

# command name -> script + the properties its positional args fill, in order
static var COMMANDS := {
	"bg":    {"script": CMDChangeBackground, "args": ["tex"]},
	"enter": {"script": CMDEnterCharacter,   "args": ["slot", "tex"]},
	"show":  {"script": CMDShowCharacter,    "args": ["slot", "tex"]},
	"hide":  {"script": CMDHideCharacter,    "args": ["slot"]},
	"next":  {"script": CMDNext,             "args": ["vn_script"]},
}

static func parse(text: String) -> VNScript:
	var script := VNScript.new()
	var beat := VNBeat.new()
	var choice: CMDChoice = null
	
	for raw in text.split("\n"):
		var line := raw.strip_edges()
		if line == "" or line.begins_with("#"):
			continue
	
		# "- title -> res://path.vns" lines belong to the open @choice block
		if choice and line.begins_with("- "):
			_add_option(choice, line.substr(2).strip_edges())
			continue
		choice = null
	
		if line == "---":
			_finish_beat(script, beat)
			beat = VNBeat.new()
			continue
	
		if line == "@choice":
			choice = CMDChoice.new()
			beat.commands.append(choice)
			continue
	
		var cmd := _parse_line(line)
		if cmd:
			beat.commands.append(cmd)
	
	_finish_beat(script, beat)
	return script

static func _finish_beat(script: VNScript, beat: VNBeat) -> void:
	if beat.commands.is_empty():
		return
	if beat.has_method("refresh_label"):
		beat.call("refresh_label")
	script.beats.append(beat)

static func _parse_line(line: String) -> VNCommand:
	if line.begins_with("@"):
		return _parse_command(line)

	var cmd := CMDLine.new()
	var idx := line.find(":")
	if idx != -1:
		cmd.speaker = line.left(idx).strip_edges()
		cmd.dialogue = line.substr(idx + 1).strip_edges()
	else:
		cmd.dialogue = line  # no "speaker:" prefix = narration
	return cmd

static func _parse_command(line: String) -> VNCommand:
	var parts := line.substr(1).split(" ", false)
	var cmd_name := parts[0]
	if not COMMANDS.has(cmd_name):
		push_warning("Unknown command: %s" % line)
		return null

	var info: Dictionary = COMMANDS[cmd_name]
	var props: Array = info.args
	var cmd: VNCommand = info.script.new()

	for i in props.size():
		if i + 1 >= parts.size():
			push_warning("Missing argument '%s': %s" % [props[i], line])
			break
		var value := parts[i + 1]
		if i == props.size() - 1:
			value = " ".join(parts.slice(i + 1))
		_set_prop(cmd, props[i], value)
	return cmd

static func _add_option(choice: CMDChoice, text: String) -> void:
	var opt := VNChoice.new()
	var arrow := text.find("->")
	if arrow == -1:
		opt.title = text
	else:
		opt.title = text.left(arrow).strip_edges()
		var path := text.substr(arrow + 2).strip_edges()
		opt.next = load(path) as VNScript
		if opt.next == null:
			push_warning("Couldn't load VNScript: %s" % path)
	choice.choices.append(opt)

static func _set_prop(obj: Object, prop: String, value: String) -> void:
	for p in obj.get_property_list():
		if p.name != prop:
			continue
		if p.type == TYPE_INT and p.hint == PROPERTY_HINT_ENUM:
			obj.set(prop, _enum_value(p.hint_string, value))
		elif p.type == TYPE_OBJECT:
			var res = load(value)
			if res == null:
				push_warning("Couldn't load resource: %s" % value)
			obj.set(prop, res)
		elif p.type == TYPE_INT:
			obj.set(prop, int(value))
		elif p.type == TYPE_FLOAT:
			obj.set(prop, float(value))
		elif p.type == TYPE_BOOL:
			obj.set(prop, value.to_lower() == "true")
		else:
			obj.set(prop, value)
		return
	push_warning("No property '%s' on %s" % [prop, obj])

# Lets scripts say "left" instead of a number, by reading the enum's names
# from the property itself, so you never have to list the Slot values here.
static func _enum_value(hint_string: String, value: String) -> int:
	if value.is_valid_int():
		return int(value)
	var next := 0
	for entry in hint_string.split(","):
		var entry_name := entry
		var entry_val := next
		if ":" in entry:
			var kv := entry.rsplit(":", true, 1)
			entry_name = kv[0]
			entry_val = int(kv[1])
		next = entry_val + 1
		if entry_name.strip_edges().to_lower() == value.to_lower():
			return entry_val
	push_warning("Unknown enum value '%s' (options: %s)" % [value, hint_string])
	return 0
