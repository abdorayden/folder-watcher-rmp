local api = raymp.api
local Options = api.Options
local TextStyle = api.TextStyle
local colorFromHex = api.colorFromHex
local BG = api.BG
local floor = math.floor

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
	-- local optioins = Options(folder_watcher_state.history_of_changes[index])
    local i = 1
    for _, v in ipairs(folder_watcher_state.history_of_changes[index].added) do
        if i == ui_state.list_cursor then
            raymp:writeText(win_opts.x + 2, win_opts.y + 3 + i, "added "..v, colorFromHex(theme.Highlight), colorFromHex(theme.BackGround, BG), TextStyle.Bold)
        else
            raymp:writeText(win_opts.x + 2, win_opts.y + 3 + i, "added "..v, colorFromHex(theme.TitleText), colorFromHex(theme.BackGround, BG))
        end
        i = i + 1
    end

    for _, v in ipairs(folder_watcher_state.history_of_changes[index].removed) do
        if i == ui_state.list_cursor then
            raymp:writeText(win_opts.x + 2, win_opts.y + 3 + i, "removed "..v, colorFromHex(theme.Highlight), colorFromHex(theme.BackGround, BG), TextStyle.Bold)
        else
            raymp:writeText(win_opts.x + 2, win_opts.y + 3 + i, "removed "..v, colorFromHex(theme.TitleText), colorFromHex(theme.BackGround, BG))
        end
        i = i + 1
    end
end
