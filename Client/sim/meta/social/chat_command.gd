# @orig_class: CChatCommand
# @status: done
class_name ChatCommand
extends RefCounted

const CMD_NONE: int = 0
const CMD_WHISPER: int = 1
const CMD_GUILD: int = 2
const CMD_PARTY: int = 3
const CMD_HELP: int = 4
const CMD_IGNORE: int = 5


# @orig_method: 0x0067B33D CChatCommand::Parse
func parse(raw_line: String) -> Dictionary:
	var line: String = raw_line.strip_edges()
	if not line.begins_with("/"):
		return {"cmd": CMD_NONE, "target": "", "body": line}
	var parts: PackedStringArray = line.split(" ", false)
	var verb: String = parts[0].to_lower()
	if (verb == "/w" or verb == "/whisper") and parts.size() >= 3:
		return {"cmd": CMD_WHISPER, "target": parts[1], "body": " ".join(parts.slice(2))}
	if verb == "/g" or verb == "/guild":
		return {"cmd": CMD_GUILD, "target": "", "body": " ".join(parts.slice(1))}
	if verb == "/p" or verb == "/party":
		return {"cmd": CMD_PARTY, "target": "", "body": " ".join(parts.slice(1))}
	if verb == "/ignore" and parts.size() >= 2:
		return {"cmd": CMD_IGNORE, "target": parts[1], "body": ""}
	if verb == "/help":
		return {"cmd": CMD_HELP, "target": "", "body": ""}
	return {"cmd": CMD_NONE, "target": "", "body": line}
