local api = raymp.api
local colorFromHex = api.colorFromHex
local Draw = api.Draw
local FG = api.FG
local BG = api.BG
local TextStyle = api.TextStyle
local format = string.format
local Bar_b_to_u_87_5_per = api.Bar_b_to_u_87_5_per
local rep = string.rep

return function (win_opts, ui_state, folder_watcher_state)
    local theme = raymp:getTheme()
    local n = #folder_watcher_state.history_of_changes
    raymp:writeText(
        win_opts.x + 1,
        win_opts.y + 1,
        n == 0 and "0/0" or format("%d/%d at %s", ui_state.page_number, n, folder_watcher_state.history_of_changes[ui_state.page_number].timestamp),
        theme and colorFromHex(theme.TitleText, FG) or nil,
        theme and colorFromHex(theme.TitleBackGround, BG) or nil,
        TextStyle.Bold
    )
    raymp:moveCursor(
        win_opts.x + 1,
        win_opts.y + 2
    )
    raymp:write(rep(Bar_b_to_u_87_5_per, math.floor(win_opts.width - 2)))
end
