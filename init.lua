--- NOTE:
--- what plugin actually do !!
--- 1. watch audio folder
--- 2. if it detect changes added audio file or removed audio file it will alert in Simple UI with notification
--- 3. check current loaded playlist and ask for update (add new song to current playlist or remove it)

require("folder-watcher-rmp.setup")
local Utils = require("folder-watcher-rmp.utils")
local opts = require("folder-watcher-rmp.ui.win_opt")
local FolderWatcherState = require("folder-watcher-rmp.state")
local FolderWatcher = require("folder-watcher-rmp.watcher")
local UIState = require("folder-watcher-rmp.ui.ui_state")

local api = raymp.api
local KeyMap = api.KeyMap
local max = math.max
local min = math.min
local floor = math.floor
local logerror = raymp.logerror
local format = string.format
local filter_audio_files = Utils.filter_audio_files
local history_lua_code_generation = Utils.history_lua_code_generation
local KEY_ENTER = api.KEY_ENTER
local Path = api.Path
local joinPath = Path.joinPath
local open = io.open

local watcher = FolderWatcher(FolderWatcherState.folder_path)

if not watcher:ok() then
	logerror(format("folder-watcher-rmp plugin %s : %s", FolderWatcherState.folder_path, watcher:getError()))
	return
end

local function current_item_count()
	local change = FolderWatcherState.history_of_changes[UIState.page_number]
	if not change then
		return 0
	end
	return #change.added + #change.removed
end

raymp:onSound(function (sound)
    FolderWatcherState.sound_object = sound
end)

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
        local visible_rows = max(1, floor(options.height) - 5)

        local function cursor_limit()
            return max(1, min(visible_rows, current_item_count()))
        end

        local total = #FolderWatcherState.history_of_changes
        UIState.page_number = max(1, min(UIState.page_number, max(1, total)))
        UIState.list_cursor = max(1, min(UIState.list_cursor, cursor_limit()))

        raymp:onFocuse(function (key)
            if key == KeyMap:get(FolderWatcherState.toggle_key) or key == api.KEY_ESCAPE then
                FolderWatcherState.toggle_ui = not  FolderWatcherState.toggle_ui
            end

            if key == KeyMap:get(UIState.keys.cursor_up) then
                UIState.list_cursor = max(1, UIState.list_cursor - 1)
            end

            if key == KeyMap:get(UIState.keys.cursor_down) then
                UIState.list_cursor = min(cursor_limit(), UIState.list_cursor + 1)
            end

            if key == KeyMap:get(UIState.keys.next_page) then
                local next_page = max(1, min(UIState.page_number + 1, total))
                if next_page ~= UIState.page_number then
                    UIState.page_number = next_page
                    UIState.list_cursor = 1
                end
            end

            if key == KeyMap:get(UIState.keys.prev_page) then
                local prev_page = max(UIState.page_number - 1, 1)
                if prev_page ~= UIState.page_number then
                    UIState.page_number = prev_page
                    UIState.list_cursor = 1
                end
            end

            if key == KeyMap:get(UIState.keys.save_history) then
                local gen = history_lua_code_generation(FolderWatcherState.history_of_changes)
                local saving_path = joinPath(Path:getHomePath(), ".rmp", "plugins", "folder-watcher-rmp", "_history.lua")
                local file, err = open(saving_path, "a")
                if not (err == nil) then
                    logerror("folder-watcher-rmp: could not open history file : " .. err)
                    return
                end
                file, err = file:write(gen)
                if not (err == nil) then
                    logerror("folder-watcher-rmp: could not write history file : " .. err)
                    return
                end
                raymp:notify("history saved it succefully", {
                    status = "message",
                    duration = 3
                })
            end

            if key == KeyMap:get(UIState.keys.load_history) then
                local ok, history_save = pcall(require, "folder-watcher-rmp._history")
                if not ok then
                    logerror("folder-watcher-rmp: could not load history file : " .. history_save)
                    return
                end
                for _, v in ipairs(history_save) do
                    table.insert(FolderWatcherState.history_of_changes, v)
                end

                raymp:notify("history loaded it succefully", {
                    status = "message",
                    duration = 3
                })
            end

            if key == KEY_ENTER then
                local changed_page = FolderWatcherState.history_of_changes[UIState.page_number]

                -- support added type only
                if UIState.list_cursor < #changed_page.added then
                    local file = changed_page.added[UIState.list_cursor]
                    local playlist = FolderWatcherState.sound_object:getPlaylist()
                    for _, track in ipairs(playlist) do
                        if file == track then
                            raymp:notify(format("%s is already exists", file), {
                                status = "warning",
                                duration = 3
                            })
                        end
                    end

                    FolderWatcherState.sound_object:addTrack(file)
                    raymp:notify(format("%s added succefully", file), {
                        status = "message",
                        duration = 3
                    })
                end
            end

        end)

        require("folder-watcher-rmp.ui")(options,UIState,FolderWatcherState)
    end
end
