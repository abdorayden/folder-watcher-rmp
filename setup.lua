local api = raymp.api
local Path = api.Path
local format = string.format

if raymp.folder_watcher_rmp == nil then
	raymp.folder_watcher_rmp = {}
end

if raymp.folder_watcher_rmp.audio_folder == nil then
	raymp.folder_watcher_rmp.audio_folder = format("%s%sMusic", Path:getHomePath(), Path.getPathSeparator())
end

if raymp.folder_watcher_rmp.filter_extensions == nil then
	raymp.folder_watcher_rmp.filter_extensions = {
		"mp3",
		"ogg",
		"flac",
	}
end

-- seconds between full scans (tune 1-5)
if raymp.folder_watcher_rmp.watch_interval_secs == nil then
	raymp.folder_watcher_rmp.watch_interval_secs = 2
end

-- directories processed per frame slice
if raymp.folder_watcher_rmp.budget == nil then
	raymp.folder_watcher_rmp.budget = 32
end

-- key for UI
if raymp.folder_watcher_rmp.toggle_key == nil then
	raymp.folder_watcher_rmp.toggle_key = "<A-c>"
end

-- key in UI
if raymp.folder_watcher_rmp.next_page == nil then
	raymp.folder_watcher_rmp.next_page = "n"
end

-- key in UI
if raymp.folder_watcher_rmp.prev_page == nil then
	raymp.folder_watcher_rmp.prev_page = "p"
end

-- key in UI
if raymp.folder_watcher_rmp.add_to_playlist == nil then
	raymp.folder_watcher_rmp.add_to_playlist = "a"
end

-- key in UI
if raymp.folder_watcher_rmp.remove_from_changes == nil then
	raymp.folder_watcher_rmp.remove_from_changes = "d"
end

-- key in UI
if raymp.folder_watcher_rmp.cursor_up == nil then
	raymp.folder_watcher_rmp.cursor_up = "k"
end

-- key in UI
if raymp.folder_watcher_rmp.cursor_down == nil then
	raymp.folder_watcher_rmp.cursor_down = "j"
end

if raymp.folder_watcher_rmp.save_history == nil then
	raymp.folder_watcher_rmp.save_history = "s"
end

if raymp.folder_watcher_rmp.load_history == nil then
	raymp.folder_watcher_rmp.load_history = "l"
end

if raymp.folder_watcher_rmp.to_start == nil then
	raymp.folder_watcher_rmp.to_start = "g"
end

if raymp.folder_watcher_rmp.to_end == nil then
	raymp.folder_watcher_rmp.to_end = "G"
end

if raymp.folder_watcher_rmp.open_ui_when_change_detected == nil then
    raymp.folder_watcher_rmp.open_ui_when_change_detected = false
end

if raymp.folder_watcher_rmp.audo_save == nil then
    raymp.folder_watcher_rmp.audo_save = false
end
