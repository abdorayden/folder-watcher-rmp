# Folder Watcher

- is raymp plugin that notify you when a new audio file added to your folder, showing them in beautiful popup

# Download 

clone repo in raymp plugins configuration folder

# Configuration

```lua
raymp:plug{
    name = "folder-watcher-rmp"
}

raymp.folder_watcher_rmp = {
    audio_folder = "<folder path >",
    filter_extensions = {
		"mp3",
		"ogg",
		"flac",
    },
    -- seconds between full scans (tune 1-5)
    watch_interval_secs = 2,
    -- directories processed per frame slice
    budget = 32,
    -- key for UI
    toggle_key = "<A-c>",
    -- key in UI
    next_page = "n",
    -- key in UI
    prev_page = "p",
    add_to_playlist = "a",
    remove_from_changes = "d",
    cursor_up = "k",
    cursor_down = "j",
    save_history = "s",
    load_history = "l",
    to_start = "g",
    to_end = "G",
}
```
