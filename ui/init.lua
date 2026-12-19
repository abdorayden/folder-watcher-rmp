local opts = require("folder-watcher-rmp.ui.win_opt")
local header = require("folder-watcher-rmp.ui.header")

return function (w, h, ui_state, folder_watcher_state)
    local options = opts(w,h)
    raymp:openWin(options)
    header(options, ui_state, folder_watcher_state)
end
