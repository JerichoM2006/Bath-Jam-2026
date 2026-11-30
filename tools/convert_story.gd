@tool
extends EditorScript

const SOURCE := "res://tools/intro.txt"
const OUTPUT := "res://tools/intro.tres"

func _run() -> void:
	if not FileAccess.file_exists(SOURCE):
		push_error("Source not found: %s" % SOURCE)
		return
	
	var text := FileAccess.get_file_as_string(SOURCE)
	var script := VNParser.parse(text)
	var err := ResourceSaver.save(script, OUTPUT)
	
	if err == OK:
		print("Saved %s (%d beats)" % [OUTPUT, script.beats.size()])
		EditorInterface.get_resource_filesystem().scan()
	else:
		push_error("Save failed: %s" % error_string(err))
