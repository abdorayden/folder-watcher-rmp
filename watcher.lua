local OOP = require("rmp.oop")
local api = raymp.api
local Promise = raymp.Promise
local Path = api.Path
local joinPath = Path.joinPath
local remove = table.remove
local FolderWatcherState = require("folder-watcher-rmp.state")

--- @class Changes
--- @field added string[]
--- @field removed string[]
--- @field timestamp string

local SLICE_DELAY_MS = 1

--- @alias Path table
--- it's actually from api.Path

--- @alias FolderMap table

--- @class FolderWatcher
--- @field path Path
--- @field folder_path string
--- @field budget integer
--- @field interval integer
--- @field map_folder FolderMap
--- @field _ok boolean
--- @field _scanning boolean
--- @field _pending_change table|nil
local FolderWatcher = OOP.class("FolderWatcher")
do
    ---comment
    ---@param self self
    ---@param folder_path string
	function FolderWatcher.constructor(self, folder_path)
        self.folder_path = folder_path
		self.path = Path(folder_path)
		self._ok = nil
        self.map_folder = {}

        -- watch tuning
        self.interval   = FolderWatcherState.watch_interval_secs
        self.budget     = FolderWatcherState.budget
        self._next_scan = 0
        self._scanning  = false
        self._pending_change = nil

		if not self.path:exists() then
			self._ok = "folder not exists"
            return self
		end

        local is_ok, res = pcall(self._scan_sync, self)
        if is_ok then
            self.map_folder = res
        else
            self._ok = res
        end
		-- initialize mapping of the folder
		return self
	end

    ---comment
    ---@param folder_path string
    ---@return table state
    local function new_scan_state(folder_path)
        return {
            snapshot = {},
            stack = { folder_path },
            path_obj = Path(),
        }
    end

    ---comment
    ---scan at most `budget` directories; returns true when the stack is empty
    ---@param state table
    ---@return boolean done
    function FolderWatcher:_scan_slice(state)
        local n = self.budget

        while n > 0 and #state.stack > 0 do
            local dir = remove(state.stack)
            state.path_obj:setPath(dir)

            local entries = state.path_obj:listDir()
            if entries then
                local files = {}
                for _, info in ipairs(entries) do
                    if info.is_file then
                        files[info.name] = true
                    else
                        state.stack[#state.stack + 1] = joinPath(dir, info.name)
                    end
                end
                state.snapshot[dir] = files
            end

            n = n - 1
        end

        return #state.stack == 0
    end

    ---comment
    ---run the scan to completion synchronously (used by the constructor)
    ---@return table snapshot
    function FolderWatcher:_scan_sync()
        local state = new_scan_state(self.folder_path)
        while not self:_scan_slice(state) do end
        return state.snapshot
    end

    ---comment
    ---scan one slice per frame using Promise.sleep between slices.
    ---Promise.runner() is pumped by the engine, so no manual pumping here.
    ---@return table promise resolving to the snapshot
    function FolderWatcher:_scan_async()
        local state = new_scan_state(self.folder_path)

        return Promise.async(function()
            while not self:_scan_slice(state) do
                Promise.await(Promise.sleep(SLICE_DELAY_MS))
            end
            return state.snapshot
        end)()
    end

    ---comment
    ---compare a fresh snapshot with the previous one
    ---@param snapshot table
    ---@return Changes? change  { added = {...}, removed = {...} }
    function FolderWatcher:_diff(snapshot)
        local old = self.map_folder
        local added, removed = {}, {}

        for dir, files in pairs(snapshot) do
            local old_files = old[dir]
            for name in pairs(files) do
                if not old_files or not old_files[name] then
                    added[#added + 1] = joinPath(dir, name)
                end
            end
        end

        for dir, old_files in pairs(old) do
            local new_files = snapshot[dir]
            for name in pairs(old_files) do
                if not new_files or not new_files[name] then
                    removed[#removed + 1] = joinPath(dir, name)
                end
            end
        end

        self.map_folder = snapshot

        if #added > 0 or #removed > 0 then
            return { added = added, removed = removed , timestamp = os.date("%c")}
        end
        return nil
    end

	function FolderWatcher.ok(self)
		return self._ok == nil
	end

	function FolderWatcher.getError(self)
		return self._ok
	end

    ---comment
    ---call once per frame. Cheap on most frames: only a clock check.
    ---@return Changes? change  { added = {...}, removed = {...} } when changes are found
	function FolderWatcher.watch(self)
        -- Deliver a change produced by a scan that finished this frame.
        if self._pending_change ~= nil then
            local change = self._pending_change
            self._pending_change = nil
            return change
        end

        -- A scan is already running; its slices are driven by Promise.runner().
        if self._scanning then
            return nil
        end

        -- Hot path: one wall-clock check, no allocations.
        if os.time() < self._next_scan then
            return nil
        end

        self._scanning = true
        self._next_scan = os.time() + self.interval

        self:_scan_async():tthen(
            function(snapshot)
                self._scanning = false
                self._pending_change = self:_diff(snapshot)
                return nil
            end,
            function(err)
                self._scanning = false
                self._ok = err
                return nil
            end
        )

        return nil
	end
end

return FolderWatcher
