--[[
	Net: validated, rate-limited request handling.

	Flow for every client request:
	  ready? → declared in a contract? → handler plugged in? → payload valid? → rate ok?
	  → handler(player, payload) → { ok, data | err, patches }

	`patches` carries the requesting player's pending state changes so the client applies
	them before the request resolves (a RemoteFunction response and a RemoteEvent are not
	ordered relative to each other).

	One action belongs to the kernel itself: "Kernel.Again" with the seconds since the client began a call whose answer
	never came. Its answer carries the patches that got lost with others (State:Again).
]]

local Failure = require(script.Parent.Failure)
local RateLimiter = require(script.Parent.RateLimiter)

local Net = {}
Net.__index = Net

Net.GenericError = "Something went wrong. Please try again."
Net.Again = "Kernel.Again"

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
	local ok, result = xpcall(handler, function(err)
		if Failure.is(err) then
			return err
		end
		return debug.traceback(tostring(err), 2)
	end, player, payload)
	if ok then
		return respond(self, player, { ok = true, data = result })
	end
	if Failure.is(result) then
		return respond(self, player, { ok = false, err = result.message })
	end
	warn(string.format("[Net] %s errored: %s", action, tostring(result)))
	return respond(self, player, { ok = false, err = Net.GenericError })
end

function Net:Fire(player: any, event: string, payload: any)
	self._transport:Fire(player, event, payload)
end

function Net:FireAll(event: string, payload: any)
	for _, player in self._kernel:ReadyPlayers() do
		self._transport:Fire(player, event, payload)
	end
end

function Net:Forget(player: any)
	self._limiter:Forget(player)
end

return Net
