--- NOTE:
--- what plugin actually do !!
--- 1. watch audio folder
--- 2. if it detect changes added audio file or removed audio file it will alert in Simple UI with notification
--- 3. check current loaded playlist and ask for update (add new song to current playlist or remove it)

require("folder-watcher-rmp.setup")
local api = raymp.api
local KeyMap = api.KeyMap
local max = math.max
local min = math.min

local logerror = raymp.logerror
local format = string.format

local Utils = require("folder-watcher-rmp.utils")
local opts = require("folder-watcher-rmp.ui.win_opt")

local filter_audio_files = Utils.filter_audio_files

local FolderWatcherState = require("folder-watcher-rmp.state")
local FolderWatcher = require("folder-watcher-rmp.watcher")
local UIState = require("folder-watcher-rmp.ui.ui_state")

local watcher = FolderWatcher(FolderWatcherState.folder_path)

if not watcher:ok() then
	logerror(format("folder-watcher-rmp plugin %s : %s", FolderWatcherState.folder_path, watcher:getError()))
	return
end

return function()

	local changes = watcher:watch()

	if changes then
        changes = filter_audio_files(changes)
        raymp:notify(format("Folder changes detected (added: %d, removed: %d)", #changes.added , #changes.removed),{
            status = "message",
            duration = 3
        })
        table.insert(FolderWatcherState.history_of_changes, changes)
	end

    raymp:onKeyboard(function (key)
        if key == KeyMap:get(FolderWatcherState.toggle_key) then
            FolderWatcherState.toggle_ui = not  FolderWatcherState.toggle_ui
        end
    end)

    if FolderWatcherState.toggle_ui then
        local w,h = raymp:getSize()
        local options = opts(w,h)
        raymp:onFocuse(function (key)
            if key == KeyMap:get(FolderWatcherState.toggle_key) or key == api.KEY_ESCAPE then
                FolderWatcherState.toggle_ui = not  FolderWatcherState.toggle_ui
            end

            if key == KeyMap:get(UIState.keys.cursor_up) then
                UIState.list_cursor = max ( 1, UIState.list_cursor - 1)
            end

            if key == KeyMap:get(UIState.keys.cursor_down) then
                UIState.list_cursor = min ( 
                    min(options.height - 3, #FolderWatcherState.history_of_changes + 1
                    ),
                    UIState.list_cursor + 1)
            end

            if key == KeyMap:get(UIState.keys.next_page) then
                UIState.page_number = min(UIState.page_number + 1 , #FolderWatcherState.history_of_changes)
            end

            if key == KeyMap:get(UIState.keys.prev_page) then
                UIState.page_number = max(UIState.page_number - 1 , 1)
            end

        end)

        require("folder-watcher-rmp.ui")(w,h,options, UIState,FolderWatcherState)
    end
end
