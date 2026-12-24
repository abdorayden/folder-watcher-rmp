--- @alias HistoryChanges  Changes[]

return {
    folder_path = raymp.folder_watcher_rmp.audio_folder,
    filter_extensions = raymp.folder_watcher_rmp.filter_extensions,
    watch_interval_secs = raymp.folder_watcher_rmp.watch_interval_secs,
    budget = raymp.folder_watcher_rmp.budget,
    toggle_key = raymp.folder_watcher_rmp.toggle_key,
    toggle_ui = false,
    --- @type HistoryChanges
    history_of_changes = {},
    sound_object = nil,
    open_ui_when_change_detected = raymp.folder_watcher_rmp.open_ui_when_change_detected,
    auto_save = raymp.folder_watcher_rmp.auto_save,
}
