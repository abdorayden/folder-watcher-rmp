
local FolderWatcherState = require("folder-watcher-rmp.state")

local insert = table.insert

local VALID_EXTENSIONS = FolderWatcherState.filter_extensions

local valid_extension_set = {}
for _, ext in ipairs(VALID_EXTENSIONS) do
    valid_extension_set[ext:lower()] = true
end

--- return the lowercase extension of a path, or nil when it has none
---@param path string
---@return string|nil
local function get_extension(path)
    return path:match("%.([^%./\\]+)$")
end

---@param path string
---@return boolean
local function is_audio_file(path)
    local ext = get_extension(path)
    return ext ~= nil and valid_extension_set[ext:lower()]
end

--- keep only audio file paths from a list
---@param paths string[]
---@return string[]
local function filter_paths(paths)
    local kept = {}
    for _, path in ipairs(paths) do
        if is_audio_file(path) then
            kept[#kept + 1] = path
        end
    end
    return kept
end

return {
    --- check the changed files and keep the audio only, removing
    --- non-audio files from both `added` and `removed`
    ---@param changes Changes
    ---@return Changes changes
    filter_audio_files = function(changes)
        --- paths are full, for example: /home/rayden/Music/test.txt
        changes.added = filter_paths(changes.added or {})
        changes.removed = filter_paths(changes.removed or {})
        return changes
    end,

    ---@param history HistoryChanges
    ---@return string
    history_lua_code_generation = function (history)
        local forRet = "\n"
        for _, change in ipairs(history) do
            forRet = forRet .. "{"
            if change.added then
                forRet = forRet .. "    added = {\n"
                for _, path in ipairs(change.added) do
                    forRet = forRet .. "        \"" .. path .. "\",\n"
                end
                forRet = forRet .. "},"
            end

            if change.removed then
                forRet = forRet .. "    removed = {\n"
                for _, path in ipairs(change.removed) do
                    forRet = forRet .. "        \"" .. path .. "\",\n"
                end
                forRet = forRet .. "},"
            end

            if change.timestamp then
                forRet = forRet .. "    timestamp = \"" .. change.timestamp .. "\"\n"
            end
            forRet = forRet .. "},"
        end
        return forRet
    end,
    concat_2_tables = function (table1, table2)
        local returned_table = {}
        for _, i in ipairs(table1) do
            insert(returned_table, i)
        end
        for _, i in ipairs(table2) do
            insert(returned_table, i)
        end

        return returned_table
    end
}
