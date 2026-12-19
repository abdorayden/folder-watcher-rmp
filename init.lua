--- NOTE:
--- what plugin actually do !!
--- 1. watch audio folder
--- 2. if it detect changes added audio file or removed audio file it will alert in Simple UI with notification
--- 3. check current loaded playlist and ask for update (add new song to current playlist or remove it)

local logerror = raymp.logerror
local format = string.format

require("folder-watcher-rmp.setup")

local FolderWatcherState = require("folder-watcher-rmp.state")
local FolderWatcher = require("folder-watcher-rmp.watcher")

local watcher = FolderWatcher(FolderWatcherState.folder_path)

if not watcher:ok() then
	logerror(format("folder-watcher-rmp plugin %s : %s", FolderWatcherState.folder_path, watcher:getError()))
	return
end

return function()
	raymp:write(FolderWatcherState.folder_path)
    if watcher:watch() then
        print("changes")
    end
end
