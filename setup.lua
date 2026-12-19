local api = raymp.api
local Path = api.Path
local format = string.format

if raymp.folder_watcher_rmp == nil then
    raymp.folder_watcher_rmp = {}
end

if raymp.folder_watcher_rmp.audio_folder == nil then
    raymp.folder_watcher_rmp.audio_folder = format("%s%sMusic", Path:getHomePath(), Path.getPathSeparator())
end
