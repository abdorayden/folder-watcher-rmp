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
