local api = raymp.api
local colorFromHex = api.colorFromHex
local FG = api.FG
local BG = api.BG
local TextStyle = api.TextStyle
local format = string.format

return function (win_opts, ui_state, folder_watcher_state)
    local theme = raymp:getTheme()
    local n = #folder_watcher_state.history_of_changes
    raymp:writeText(
        win_opts.x + 1,
        win_opts.y + 1,
        n == 0 and "0/0" or format("%d/%d", ui_state.page_number, n),
        theme and colorFromHex(theme.TitleText, FG) or nil,
        theme and colorFromHex(theme.TitleBackGround, BG) or nil,
        TextStyle.Bold
    )
end
