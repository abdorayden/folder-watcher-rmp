local api = raymp.api
local TextStyle = api.TextStyle
local colorFromHex = api.colorFromHex
local BG = api.BG
local floor = math.floor
local Options = api.Options
local Scroller = api.Scroller
local Utils = require("folder-watcher-rmp.utils")
local concat_2_tables = Utils.concat_2_tables
local options = nil
local scroller = nil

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
        scroller = Scroller(win_opts.height - 5, options)
    else
        scroller:setOptionsObj(options)
        scroller:setHeight(win_opts.height - 5)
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

    local visible_items, _, focus_index = scroller:getVisible()

	for i, v in ipairs(visible_items) do
        local label = i <= #chaged_page.added and "added " or "removed "
		if i == focus_index then
			raymp:writeText(
				win_opts.x + 2,
				win_opts.y + 3 + i,
				label .. v.text,
				colorFromHex(theme.Highlight),
				colorFromHex(theme.BackGround, BG),
				TextStyle.Bold
			)
		else
			raymp:writeText(
				win_opts.x + 2,
				win_opts.y + 3 + i,
				label .. v.text,
				colorFromHex(theme.TitleText),
				colorFromHex(theme.BackGround, BG)
			)
		end
	end

	-- local optioins = Options(folder_watcher_state.history_of_changes[index])
	-- local i = 1
	-- for _, v in ipairs(folder_watcher_state.history_of_changes[index].added) do
	--     if i == ui_state.list_cursor then
	--         raymp:writeText(win_opts.x + 2, win_opts.y + 3 + i, "added "..v, colorFromHex(theme.Highlight), colorFromHex(theme.BackGround, BG), TextStyle.Bold)
	--     else
	--         raymp:writeText(win_opts.x + 2, win_opts.y + 3 + i, "added "..v, colorFromHex(theme.TitleText), colorFromHex(theme.BackGround, BG))
	--     end
	--     i = i + 1
	-- end
	--
	-- for _, v in ipairs(folder_watcher_state.history_of_changes[index].removed) do
	--     if i == ui_state.list_cursor then
	--         raymp:writeText(win_opts.x + 2, win_opts.y + 3 + i, "removed "..v, colorFromHex(theme.Highlight), colorFromHex(theme.BackGround, BG), TextStyle.Bold)
	--     else
	--         raymp:writeText(win_opts.x + 2, win_opts.y + 3 + i, "removed "..v, colorFromHex(theme.TitleText), colorFromHex(theme.BackGround, BG))
	--     end
	--     i = i + 1
	-- end
end
