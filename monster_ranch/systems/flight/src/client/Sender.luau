--[[
	Sender: the flight's side of the telephone. It reports every 0.4 seconds without waiting for answers, and asks the
	three questions (Top, Pick, Land) until somebody answers: again after `wait`, again after a lost call.

		local sender = Sender.new(ctx.Net, plan.id, { Gone = fn })
		sender:Step(dt, leg, 1 | 2)                    every frame of a leg
		sender:Ask("Top", function() return payload end, function(answer) ... end, heard?)
		                                               heard(at): how far the server has judged, with a `wait`
		sender:Known()                                 the server has said yes to the launch. Before that a "gone" only means
		                                               that our call was quicker than the launch's own: it is asked again
		sender:Stop()                                  nothing is heard any more, whatever is still on its way
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Flight.Config)

local OPEN = 4 -- calls on their way at once: a bad line must not fill the queue
local AGAIN = 0.55 -- seconds; two calls a second are allowed
local PATIENCE = 25 -- lost calls in a row: the line is dead

local Sender = {}
Sender.__index = Sender

function Sender.new(net: any, id: number, options: any)
	return setmetatable({
		_net = net,
		_id = id,
		_options = options or {},
		_since = 0,
		_open = 0,
		_over = false,
		_known = false,
	}, Sender)
end

function Sender:_gone()
	if not self._over then
		self._over = true
		if self._options.Gone then
			self._options.Gone()
		end
	end
end

function Sender:Step(dt: number, leg: any, number: number)
	self._since += dt
	if self._over or self._since < Config.REPORT or self._open >= OPEN or leg.Now <= 0 or leg:Answered() then
		return
	end
	self._since = 0
	self._open += 1
	local packet = leg:Packet(self._id, { leg = number })
	task.spawn(function()
		local ok, answer = self._net:Request("Report", packet)
		self._open -= 1
		if self._over or not ok or type(answer) ~= "table" then
			return
		elseif answer.gone then
			if self._known then
				self:_gone()
			end
		else
			leg:Heard(answer.at)
		end
	end)
end

function Sender:Ask(action: string, payload: () -> any, answered: (any) -> (), heard: ((any) -> ())?)
	task.spawn(function()
		local tries = 0
		while not self._over do
			local ok, answer = self._net:Request(action, payload())
			if self._over then
				return
			elseif ok and type(answer) == "table" and (self._known or not answer.gone) then
				if answer.gone then
					self:_gone()
					return
				elseif answer.wait then
					if heard then
						heard(answer.at)
					end
					task.wait(math.clamp(answer.wait + 0.05, AGAIN, 8))
				else
					answered(answer)
					return
				end
			else
				tries += 1
				if tries > PATIENCE then
					self:_gone()
					return
				end
				task.wait(AGAIN)
			end
		end
	end)
end

function Sender:Known()
	self._known = true
end

function Sender:Stop()
	self._over = true
end

return Sender
