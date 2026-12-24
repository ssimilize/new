--[[
	NetClient: the client half of core/server/Net. Names here are full and declared; systems use
	ctx.Net, which adds their prefix and checks the contract.

		local ok, dataOrErr = net:Request("Shop.BuyEgg", { egg = "meadow", amount = 1 })
		net:On("Eggs.Hatched", function(payload) ... end)
		net:On("Wild.Herd", function(data, at) ... end)       a stream: a buffer, and the server time it was sent at

	Requests yield. Patches attached to a response are applied to the Store before the
	request returns, so UI reading the Store right after sees the new values. When an answer gets lost its patches are lost
	with it: the client then asks "Kernel.Again", as often as it takes, and has the values of now (core/server/State).

	Events that come while the systems are still starting wait until net:Open(): the start runs over several frames, and
	nobody may miss what was said meanwhile. Streams do not wait: they are old news by then. A packet that is older than the last
	one of its event is dropped; the pieces of one long buffer carry the same time and all count.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NetClient = {}
NetClient.__index = NetClient

local AGAIN, LONGEST = 1, 8 -- seconds until a lost question is asked again, twice as long each time

function NetClient.new(store)
	local folder = ReplicatedStorage:WaitForChild("KernelRemotes")
	local self = setmetatable({
		_store = store,
		_request = folder:WaitForChild("Request"),
		_handlers = {},
		_pending = {}, -- actions currently in flight (debounce)
		_held = {} :: any, -- { { name, payload } } until Open
		_streamed = {}, -- [event] = the time of its newest packet
		_since = nil :: number?, -- when the oldest call began whose answer never came
		_asking = false,
	}, NetClient)

	folder:WaitForChild("Event").OnClientEvent:Connect(function(name, payload)
		if self._held then
			table.insert(self._held, { name, payload })
		else
			self:_tell(name, payload)
		end
	end)
	folder:WaitForChild("Stream").OnClientEvent:Connect(function(name, packet)
		if not self._held then
			self:_stream(name, packet)
		end
	end)
	folder:WaitForChild("State").OnClientEvent:Connect(function(message)
		if message.kind == "snapshot" then
			store:ApplySnapshot(message.tree)
		elseif message.kind == "patch" then
			store:ApplyPatches(message.patches)
		end
	end)
	return self
end

function NetClient:_tell(name: string, payload: any, at: number?)
	for _, fn in table.clone(self._handlers[name] or {}) do
		task.spawn(fn, payload, at)
	end
end

local ROUND = 4294967296 -- the time in a packet counts milliseconds up to here and begins again (49 days)

function NetClient:_stream(name: string, packet: buffer)
	local now = workspace:GetServerTimeNow()
	local age = (math.floor(now * 1000) - buffer.readu32(packet, 0)) % ROUND
	local at = now - (if age > ROUND / 2 then age - ROUND else age) / 1000
	local last = self._streamed[name]
	if last and at < last - 0.0015 then -- a little less than the clocks of two packets of one moment can differ by rounding
		return
	end
	self._streamed[name] = if last then math.max(at, last) else at
	local data = buffer.create(buffer.len(packet) - 4)
	buffer.copy(data, 0, packet, 4)
	self:_tell(name, data, at)
end

-- Everybody listens now.
function NetClient:Open()
	local held = self._held
	self._held = nil
	for _, one in held or {} do
		self:_tell(one[1], one[2])
	end
end

-- What the server said, its patches already in the Store; nil when nothing came back.
function NetClient:_call(action: string, payload: any?): any
	local ok, response = pcall(function()
		return self._request:InvokeServer(action, payload)
	end)
	if not ok or type(response) ~= "table" then
		return nil
	end
	if response.patches then
		self._store:ApplyPatches(response.patches)
	end
	return response
end

-- A call that began at `since` has no answer: what changed may have left with it. One question at a time, for all of them.
function NetClient:_missed(since: number)
	self._since = math.min(self._since or since, since)
	if self._asking then
		return
	end
	self._asking = true
	task.spawn(function()
		local wait = AGAIN
		while self._since do
			local from = self._since
			self._since = nil
			local response = self:_call("Kernel.Again", os.clock() - from)
			if not response or response.err == "TooFast" then
				self._since = math.min(self._since or from, from)
				task.wait(wait)
				wait = math.min(wait * 2, LONGEST)
			end
		end
		self._asking = false
	end)
end

-- Returns (true, data) or (false, errorMessage). Never throws.
function NetClient:Request(action: string, payload: any?): (boolean, any)
	local began = os.clock()
	local response = self:_call(action, payload)
	if not response then
		self:_missed(began)
		return false, "Connection problem. Try again."
	end
	if response.ok then
		return true, response.data
	end
	return false, response.err
end

-- Like Request, but ignores the call if the same action is already in flight
-- (protects against double taps). Returns (false, "Busy") when skipped.
function NetClient:RequestOnce(action: string, payload: any?): (boolean, any)
	if self._pending[action] then
		return false, "Busy"
	end
	self._pending[action] = true
	local ok, result = self:Request(action, payload)
	self._pending[action] = nil
	return ok, result
end

function NetClient:On(event: string, fn: (any) -> ())
	local list = self._handlers[event]
	if not list then
		list = {}
		self._handlers[event] = list
	end
	table.insert(list, fn)
	return {
		Disconnect = function()
			local i = table.find(list, fn)
			if i then
				table.remove(list, i)
			end
		end,
	}
end

return NetClient
