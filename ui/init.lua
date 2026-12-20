local header = require("folder-watcher-rmp.ui.header")
local body = require("folder-watcher-rmp.ui.body")

return function (w, h,options,  ui_state, folder_watcher_state)
    raymp:openWin(options)
    header(options, ui_state, folder_watcher_state)
    body(options, ui_state, folder_watcher_state)
end
