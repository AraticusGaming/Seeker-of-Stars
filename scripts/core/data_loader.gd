class_name DataLoader
extends RefCounted
## Loads every resource in a folder (and its subfolders).
## Works in exported builds too, because ResourceLoader.list_directory
## understands Godot's remapped/imported resources.


static func load_all(dir_path: String) -> Array[Resource]:
	var result: Array[Resource] = []
	for entry in ResourceLoader.list_directory(dir_path):
		var path := dir_path.path_join(entry)
		if entry.ends_with("/"):
			result.append_array(load_all(path.trim_suffix("/")))
		elif entry.ends_with(".tres") or entry.ends_with(".res"):
			var res := load(path)
			if res:
				result.append(res)
	return result
