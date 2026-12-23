--[[
	Bus: server-side publish/subscribe between systems, by full topic name ("Seesaw.Landed"). Which
	names exist is decided by the contracts (ctx.Bus checks them); a topic nobody publishes, because
	its system is switched off, simply never fires.
	Handlers run synchronously and are isolated: one failing handler never blocks others.
]]

local Signal = require(game:GetService("ReplicatedStorage").Packages.Signal)

local Bus = {}
Bus.__index = Bus

function Bus.new()
	return setmetatable({ _signals = {} }, Bus)
end

function Bus:Publish(topic: string, player: any, detail: { [string]: any }?)
	local signal = self._signals[topic]
	if signal then
		signal:Fire(player, detail or {})
	end
end

function Bus:Subscribe(topic: string, fn: (any, { [string]: any }) -> ())
	local signal = self._signals[topic]
	if not signal then
		signal = Signal.new()
		self._signals[topic] = signal
	end
	return signal:Connect(fn)
end

return Bus
