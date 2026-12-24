local Utils = require("folder-watcher-rmp.utils")
local api = raymp.api
local TextStyle = api.TextStyle
local colorFromHex = api.colorFromHex
local BG = api.BG
local floor = math.floor
local Options = api.Options
local Scroller = api.Scroller
local concat_2_tables = Utils.concat_2_tables
local options = nil
local scroller = nil
local max = math.max
local min = math.min
local format = string.format
local open = io.open
local logerror = raymp.logerror
local remove = table.remove

return function(win_opts, ui_state, folder_watcher_state)
	local index = ui_state.page_number
	local theme = raymp:getTheme()

	if #folder_watcher_state.history_of_changes == 0 then
		local label = "No History Changes"
		raymp:moveCursor(
			win_opts.x + floor(win_opts.width / 2) - floor(#label / 2),
			win_opts.y + floor(win_opts.height / 2)
		)
		raymp:write(label)
		return
	end

	local chaged_page = folder_watcher_state.history_of_changes[index]
	local concated = concat_2_tables(chaged_page.added, chaged_page.removed)
	if options == nil then
		options = Options(concated)
	else
		options:setOptions(concated)
	end
	if scroller == nil then
		scroller = Scroller(floor(win_opts.height) - 5, options)
	else
		scroller:setOptionsObj(options)
		scroller:setHeight(floor(win_opts.height) - 5)
	end

	raymp:map_focuse_key(ui_state.keys.cursor_up, function()
		scroller:prevLine()
	end)

	raymp:map_focuse_key(ui_state.keys.cursor_down, function()
		scroller:nextLine()
	end)

	raymp:map_focuse_key(ui_state.keys.to_start, function()
		scroller:toStart()
	end)

	raymp:map_focuse_key(ui_state.keys.to_end, function()
		scroller:toEnd()
	end)

	local total = #folder_watcher_state.history_of_changes
	ui_state.page_number = max(1, min(ui_state.page_number, max(1, total)))

	raymp:map_focuse_key(ui_state.keys.next_page, function()
		local next_page = max(1, min(ui_state.page_number + 1, total))
		if next_page ~= ui_state.page_number then
			ui_state.page_number = next_page
		end
	end)

	raymp:map_focuse_key(ui_state.keys.prev_page, function()
		local prev_page = max(ui_state.page_number - 1, 1)
		if prev_page ~= ui_state.page_number then
			ui_state.page_number = prev_page
		end
	end)

	local visible_items, _, focus_index = scroller:getVisible()

	raymp:map_focuse_key(ui_state.keys.remove_from_changes, function()
		if #visible_items > 1 then
			local file = visible_items[focus_index].text
			for j, c in ipairs(chaged_page.added) do
				if c == file then
					remove(chaged_page.added, j)
                    raymp:notify(format("%s removed succefully", file), {
                        status = "message",
                        duration = 3,
                    })
                    return
				end
			end

            for j, c in ipairs(chaged_page.removed) do
                if c == file then
                    remove(chaged_page.removed, j)
                    raymp:notify(format("%s removed succefully", file), {
                        status = "message",
                        duration = 3,
                    })
                    return
                end
            end
        else
            remove(folder_watcher_state.history_of_changes,  index)
            ui_state.page_number = max(ui_state.page_number - 1, 1)
        end
    end)

	raymp:map_focuse_key(ui_state.keys.add_to_playlist, function()
		local file = visible_items[focus_index].text
		local _, err = open(file)
		if not (err == nil) then
			logerror(format("%s", err))
			return
		end

		local playlist = folder_watcher_state.sound_object:getPlaylist()
		for _, track in ipairs(playlist) do
			if file == track then
				raymp:notify(format("%s is already exists", file), {
					status = "warning",
					duration = 3,
				})
				return
			end
		end

		folder_watcher_state.sound_object:addTrack(file)
		raymp:notify(format("%s added succefully", file), {
			status = "message",
			duration = 3,
		})
	end)

	for i, v in ipairs(visible_items) do
		local label = i <= #chaged_page.added and "added " or "removed "
		if i == focus_index then
			raymp:writeTextClipped(
				win_opts.x + 2,
				win_opts.y + 3 + i,
				label .. v.text,
				floor(win_opts.width - 5),
				colorFromHex(theme.Highlight),
				colorFromHex(theme.BackGround, BG),
				TextStyle.Bold
			)
		else
			raymp:writeTextClipped(
				win_opts.x + 2,
				win_opts.y + 3 + i,
				label .. v.text,
				floor(win_opts.width - 5),
				colorFromHex(theme.TitleText),
				colorFromHex(theme.BackGround, BG)
			)
		end
	end
end
