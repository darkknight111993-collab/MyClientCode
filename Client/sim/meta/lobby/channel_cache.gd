# @orig_class: CChannelCache
# @status: done
class_name ChannelCache
extends RefCounted

var channels: Dictionary = {} # channel_id -> ChannelInfo
var selected_channel_id: int = -1


# @orig_method: 0x0099414D CChannelCache::CChannelCache
func _init() -> void:
	channels = {}
	selected_channel_id = -1


# @orig_method: 0x0158E54D CChannelCache::UpsertChannel
func upsert_channel(info: ChannelInfo) -> void:
	if info == null:
		return
	channels[info.channel_id] = info


func get_channel(channel_id: int) -> ChannelInfo:
	return channels.get(channel_id, null) as ChannelInfo


func get_channels_by_type(channel_type: int) -> Array[ChannelInfo]:
	var out: Array[ChannelInfo] = []
	for ch_val in channels.values():
		var ch: ChannelInfo = ch_val as ChannelInfo
		if ch != null and ch.channel_type == channel_type:
			out.append(ch)
	return out


func clear() -> void:
	channels.clear()
	selected_channel_id = -1
