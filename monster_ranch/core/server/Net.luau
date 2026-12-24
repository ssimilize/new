--[[
	Net: validated, rate-limited request handling.

	Flow for every client request:
	  ready? → declared in a contract? → handler plugged in? → payload valid? → rate ok?
	  → handler(player, payload) → { ok, data | err, patches }

	`patches` carries the requesting player's pending state changes so the client applies
	them before the request resolves (a RemoteFunction response and a RemoteEvent are not
	ordered relative to each other).

	Stream is for what is told many times a second and is old news at once (herds, riders): a buffer over an unreliable remote.
	The first four bytes say when it was sent (milliseconds, u32), so that the client can drop what comes too late and knows the
	moment it shows. One packet holds Net.Body bytes; a longer buffer goes out as several, cut between rows.

	One action belongs to the kernel itself: "Kernel.Again" with the seconds since the client began a call whose answer
	never came. Its answer carries the patches that got lost with others (State:Again).
]]

local Failure = require(script.Parent.Failure)
local RateLimiter = require(script.Parent.RateLimiter)

local Net = {}
Net.__index = Net

Net.GenericError = "Something went wrong. Please try again."
Net.Again = "Kernel.Again"
Net.Body = 896 -- of the 1,000 bytes the engine lets an unreliable call have: 112 rows of 8

function Net.new(kernel, transport)
	local self = setmetatable({
		_kernel = kernel,
		_transport = transport,
		_handlers = {},
		_limiter = RateLimiter.new(kernel.Clock),
	}, Net)
	transport:OnRequest(function(player, action, payload)
		return self:Invoke(player, action, payload)
	end)
	return self
end

-- `action` is a full, declared name: ctx.Net:Handle checks who owns it.
function Net:Handle(action: string, handler: (any, any) -> any)
	assert(self._handlers[action] == nil, "[Net] action handled twice: " .. action)
	self._handlers[action] = handler
end

function Net:IsHandled(action: string): boolean
	return self._handlers[action] ~= nil
end

local function respond(self, player, response)
	response.patches = self._kernel.State:AnswerPatches(player)
	self._kernel.Traffic:Patches(response.patches)
	return response
end

function Net:Invoke(player: any, action: any, payload: any)
	if type(action) ~= "string" then
		return { ok = false, err = "BadRequest" }
	end
	local kernel = self._kernel
	if not kernel:IsReady(player) then
		return { ok = false, err = "NotReady" }
	end
	if action == Net.Again then
		if type(payload) ~= "number" or payload ~= payload then
			return { ok = false, err = "BadRequest" }
		elseif not self._limiter:Allow(player, action, 1) then
			return { ok = false, err = "TooFast" }
		end
		kernel.State:Again(player, payload)
		return respond(self, player, { ok = true })
	end
	local def = kernel.Contracts.Actions[action]
	if not def then
		return { ok = false, err = "UnknownAction" }
	end
	local handler = self._handlers[action]
	if not handler or kernel:SystemState(def.owner) == "failed" then
		return { ok = false, err = "NotAvailable" }
	end
	local valid, why = def.args(payload)
	if not valid then
		kernel.Log("Net", "rejected %s from %s: %s", action, tostring(player.UserId), tostring(why))
		return { ok = false, err = "BadRequest" }
	end
	if not self._limiter:Allow(player, action, def.rate) then
		return { ok = false, err = "TooFast" }
	end
	local meter = kernel.Traffic
	local began = meter:Now()
	local ok, result = xpcall(handler, function(err)
		if Failure.is(err) then
			return err
		end
		return debug.traceback(tostring(err), 2)
	end, player, payload)
	if began then
		meter:Worked(def.owner, meter:Now() - began)
	end
	if ok then
		kernel.Traffic:Count("answer", action, result)
		return respond(self, player, { ok = true, data = result })
	end
	if Failure.is(result) then
		return respond(self, player, { ok = false, err = result.message })
	end
	warn(string.format("[Net] %s errored: %s", action, tostring(result)))
	return respond(self, player, { ok = false, err = Net.GenericError })
end

function Net:Fire(player: any, event: string, payload: any)
	self._kernel.Traffic:Count("event", event, payload)
	self._transport:Fire(player, event, payload)
end

-- row: how many bytes belong together (default: the whole buffer, which then must fit into one packet).
function Net:Stream(player: any, event: string, data: buffer, row: number?)
	local kernel = self._kernel
	if not kernel:IsReady(player) then
		return
	end
	local length = buffer.len(data)
	local most = Net.Body
	if row then
		most -= most % row
		assert(
			row >= 1 and most > 0 and length % row == 0,
			"[Net] " .. event .. ": the buffer must be whole rows"
		)
	else
		assert(length <= most, "[Net] " .. event .. ": too long for one packet, say how long a row is")
	end
	local sent = math.floor(kernel.Clock.Unix() * 1000) % 4294967296
	local from = 0
	repeat
		local size = math.min(length - from, most)
		local packet = buffer.create(4 + size)
		buffer.writeu32(packet, 0, sent)
		buffer.copy(packet, 4, data, from, size)
		kernel.Traffic:Count("stream", event, packet)
		self._transport:Stream(player, event, packet)
		from += size
	until from >= length
end

function Net:FireAll(event: string, payload: any)
	for _, player in self._kernel:ReadyPlayers() do
		self:Fire(player, event, payload)
	end
end

function Net:Forget(player: any)
	self._limiter:Forget(player)
end

return Net
