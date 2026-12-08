class_name PortadorArtContract
extends RefCounted

# Validates the technical sprite contract, not artistic anatomy/identity.
# No images are modified. Existing v0.5.4 assets remain a known legacy reference.
const MANIFEST := "res://assets/player/portador_bow_v054/ART_CONTRACT_V055.json"
const REQUIRED_STATES := [
	"idle_ready", "run_forward", "bow_punch", "bow_kick", "bow_shot",
	"bow_draw", "jump_start", "jump_rise", "jump_apex", "jump_fall",
	"dodge", "hit_light"
]

static func read_contract() -> Dictionary:
	if not FileAccess.file_exists(MANIFEST):
		return {}
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	return parsed if parsed is Dictionary else {}

static func validate_contract(data: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	if data.get("schema_version", 0) != 1:
		errors.append("Schema version must be 1")
	if data.get("status", "") != "legacy_reference_not_art_approved":
		errors.append("Legacy atlas must not be represented as approved final art")
	if data.get("source_model_id", "") != "UNASSIGNED" or data.get("art_review_required", false) != true:
		errors.append("Missing or incorrectly claimed canonical art approval")
	var sheets = data.get("sheets", [])
	if not sheets is Array or sheets.size() != 2:
		errors.append("Exactly two legacy sheets required")
		return errors
	var seen := {}
	for entry in sheets:
		if not entry is Dictionary:
			errors.append("Sheet metadata must be an object")
			continue
		var id := str(entry.get("id", ""))
		if seen.has(id):
			errors.append("Duplicate sheet id: " + id)
		seen[id] = true
		var w := int(entry.get("sheet_width", 0))
		var h := int(entry.get("sheet_height", 0))
		var fw := int(entry.get("frame_width", 0))
		var fh := int(entry.get("frame_height", 0))
		var cols := int(entry.get("columns", 0))
		var rows := int(entry.get("rows", 0))
		if w <= 0 or h <= 0 or fw <= 0 or fh <= 0 or cols <= 0 or rows <= 0:
			errors.append(id + ": invalid dimensions")
			continue
		if fw * cols != w or fh * rows != h:
			errors.append(id + ": cells do not fit sheet")
		var pivot = entry.get("foot_pivot", [])
		if not pivot is Array or pivot.size() != 2:
			errors.append(id + ": foot pivot missing")
		elif float(pivot[0]) < 0.0 or float(pivot[0]) > float(fw) or float(pivot[1]) < 0.0 or float(pivot[1]) > float(fh):
			errors.append(id + ": foot pivot is outside the cell")
		if float(entry.get("scale", 0.0)) <= 0.0:
			errors.append(id + ": scale must be positive")
		var path := str(entry.get("path", ""))
		if not path.begins_with("res://assets/player/"):
			errors.append(id + ": invalid sprite path")
	if not seen.has("combo") or not seen.has("charged"):
		errors.append("Missing combo/charged sheet identities")
	var coverage = data.get("animation_coverage", [])
	if not coverage is Array:
		errors.append("Animation coverage must be an array")
		return errors
	var states := {}
	for item in coverage:
		if not item is Dictionary:
			errors.append("Coverage entry must be an object")
			continue
		var state := str(item.get("state", ""))
		if states.has(state):
			errors.append("Duplicate animation state: " + state)
		states[state] = true
		if not ["single_pose", "placeholder", "keyframes_only", "complete"].has(item.get("status", "")):
			errors.append("Unknown animation coverage status: " + state)
	for state in REQUIRED_STATES:
		if not states.has(state):
			errors.append("Missing animation state: " + state)
	return errors
