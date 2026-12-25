--[[
	Data: session-locked player profiles on top of a DataStore adapter.

	Stored value per player:
	  { data = <profile>, lock = { job = JobId, at = unix } | nil, v = 1 }

	Load:  UpdateAsync claims the lock. If another live server holds it (lock younger than
	       LockTimeout) we wait and retry; after `StealAfterAttempts` we take the lock anyway
	       (the old server notices on its next save and kicks its copy of the player).
	Save:  UpdateAsync writes data only while we still own the lock. One that is asked for while another
	       runs is done when that one ends.
	Release: writes data and clears the lock; tried again for five minutes when the store fails.

	One user is on this server only once: who comes back while her last save is still on its way waits for
	it in Load, so an old copy never gets over a newer one.

	What a store cannot keep (Storable) never reaches it: each such place is written as the store has it, or left out, and said
	once with its section and path. Everything else of that save goes through.

	Profile layout:
	  data._hand = what is on its way between two players (Handover)
	  data._meta = { created, lastSeen, joins, playSeconds, versions = { [System] = n } }
	  data.<SystemName> = that system's section (its Profile, ARCHITECTURE.md section 4)
]]

local Storable = require(script.Parent.Storable)

local Data = {}
Data.__index = Data

Data.LockTimeout = 30 * 60
Data.LoadAttempts = 6
Data.StealAfterAttempts = 4
Data.RetryDelay = 3
Data.DoorPauses = { 2, 5, 20, 80, 200 } -- seconds between the six tries of a last save
Data.Hurry = 2 -- seconds between them while somebody waits for it
Data.Patience = 30 -- seconds somebody who comes back waits for her last save
Data.KeyPrefix = "player_"

local STEP = 0.25 -- seconds between two looks while something is waited for

function Data.new(kernel, store, adapters)
	return setmetatable({
		_kernel = kernel,
		_store = store,
		_adapters = adapters,
		_profiles = {}, -- [player] = data
		_saving = {}, -- [player] = true while a save is running
		_again = {}, -- [player] = true when another was asked for meanwhile
		_told = {}, -- [player] = { [path] = true }: what could not be stored and was said
		_holds = {}, -- [userId] = the player whose copy is on this server, from Load until it is forgotten
		_awaited = {}, -- [userId] = how many wait for that copy to be gone
		Closing = false, -- the server closes: last saves hurry
	}, Data)
end

local function key(player): string
	return Data.KeyPrefix .. tostring(player.UserId)
end

function Data:Get(player: any)
	return self._profiles[player]
end

function Data:IsLoaded(player: any): boolean
	return self._profiles[player] ~= nil
end

-- Waits until no other copy of this user is on the server. False when it takes too long.
function Data:_hold(player: any): boolean
	local id = player.UserId
	if self._holds[id] then
		self._awaited[id] = (self._awaited[id] or 0) + 1
		for _ = 1, Data.Patience / STEP do
			self._adapters.Wait(STEP)
			if not self._holds[id] then
				break
			end
		end
		self._awaited[id] = if self._awaited[id] > 1 then self._awaited[id] - 1 else nil
		if self._holds[id] then
			return false
		end
	end
	self._holds[id] = player
	return true
end

function Data:Load(player: any): (any?, string?)
	if not self:_hold(player) then
		return nil, "We could not find your ranch just now. Please come in again."
	end
	local jobId = self._adapters.JobId
	local now = self._kernel.Clock.Now()
	for attempt = 1, Data.LoadAttempts do
		local blocked = false
		local ok, result = self._store:Update(key(player), function(old)
			old = old or { v = 1 }
			local lock = old.lock
			if
				lock
				and lock.job ~= jobId
				and now - lock.at < Data.LockTimeout
				and attempt < Data.StealAfterAttempts
			then
				blocked = true
				return nil -- abort the write; someone else holds the lock
			end
			old.lock = { job = jobId, at = now }
			return old
		end)
		if ok and not blocked and result then
			local data = result.data or {}
			self._profiles[player] = data
			return data, nil
		end
		if not ok then
			warn(
				string.format(
					"[Data] load attempt %d for %d failed: %s",
					attempt,
					player.UserId,
					tostring(result)
				)
			)
		end
		self._adapters.Wait(Data.RetryDelay)
	end
	self:Forget(player)
	return nil, "We could not find your ranch just now. Please come in again."
end

function Data:_storable(player: any, data: any, good: any): any
	return Storable.fit(data, good, function(path, why)
		local told = self._told[player] or {}
		self._told[player] = told
		if not told[path] then
			told[path] = true
			warn(
				string.format(
					"[Data] save of %d: %s %s; that is not written, the rest is",
					player.UserId,
					path,
					why
				)
			)
		end
	end)
end

-- Writes the profile once. "lost": another server took the lock (and may have given it back), so nothing was written.
function Data:_write(player: any, release: boolean?): "saved" | "lost" | "failed"
	local data = self._profiles[player]
	if not data then
		return "lost"
	end
	local jobId = self._adapters.JobId
	local now = self._kernel.Clock.Now()
	local lost = false
	local ok, err = self._store:Update(key(player), function(old)
		lost = old ~= nil and (old.lock == nil or old.lock.job ~= jobId)
		if lost then
			return nil
		end
		old = old or { v = 1 }
		old.data = self:_storable(player, data, old.data)
		old.lock = if release then nil else { job = jobId, at = now }
		return old
	end)
	if not ok then
		warn(string.format("[Data] save for %d failed: %s", player.UserId, tostring(err)))
		return "failed"
	end
	return if lost then "lost" else "saved"
end

-- The last save of somebody who leaves: tried again after each of DoorPauses, and every Hurry seconds while somebody waits
-- for it (she is back already, or the server closes).
function Data:_release(player: any): boolean
	self._again[player] = nil -- this one writes all of it
	for _ = 1, 60 / STEP do
		if not self._saving[player] then
			break
		end
		self._adapters.Wait(STEP) -- the running one would take the lock back after this one
	end
	self._saving[player] = true
	local result = self:_write(player, true)
	for _, pause in Data.DoorPauses do
		local since = 0
		for _ = STEP, pause, STEP do
			if result ~= "failed" then
				break
			end
			self._adapters.Wait(STEP)
			since += STEP
			if since >= Data.Hurry and (self.Closing or self._awaited[player.UserId]) then
				result, since = self:_write(player, true), 0
			end
		end
		if result == "failed" and since > 0 then
			result = self:_write(player, true)
		end
	end
	if result == "failed" then
		warn(string.format("[Data] gave up the last save of %d", player.UserId))
	end
	self:Forget(player)
	return result == "saved"
end

-- Saves the profile. `release` also clears the session lock (player leaving / shutdown), tries for minutes when the store
-- fails and forgets the profile then. nil: a save is running already; when it ends the profile is saved once more.
function Data:Save(player: any, release: boolean?): boolean?
	if release then
		return self:_release(player)
	end
	if self._saving[player] then
		self._again[player] = true
		return nil
	end
	if not self._profiles[player] then
		return false
	end
	self._saving[player] = true
	local saved = false
	repeat
		self._again[player] = nil
		local result = self:_write(player, false)
		if result == "saved" then
			saved = true
			self._kernel:_onSaved(player)
		elseif result == "lost" and self._profiles[player] then
			warn(string.format("[Data] lost session lock for %d; kicking this copy", player.UserId))
			self._profiles[player] = nil
			self._adapters.Players.Kick(
				player,
				"Your ranch was opened somewhere else. Everything is safe there."
			)
		end
	until not self._again[player] or not self._profiles[player]
	self._again[player] = nil
	self._saving[player] = nil
	return saved
end

-- Gives the lock back without writing the profile: the stored data stays exactly as it was. For a
-- profile that was loaded but could not be used (a migration that failed).
function Data:Abandon(player: any)
	self._profiles[player] = nil
	local jobId = self._adapters.JobId
	self._store:Update(key(player), function(old)
		if not old or not old.lock or old.lock.job ~= jobId then
			return nil
		end
		old.lock = nil
		return old
	end)
	self:Forget(player)
end

function Data:Forget(player: any)
	self._profiles[player] = nil
	self._saving[player] = nil
	self._again[player] = nil
	self._told[player] = nil
	if self._holds[player.UserId] == player then
		self._holds[player.UserId] = nil
	end
end

-- True while a profile is on this server: being loaded, played with, or on its way out.
function Data:IsBusy(): boolean
	return next(self._holds) ~= nil
end

return Data
