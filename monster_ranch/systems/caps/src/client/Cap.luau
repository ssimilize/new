--[[
	Cap: a nightcap in the colours and with the pattern of a row of content/Firsts. Whoever puts one on a sleeper or on a line takes it here.

	  local cap = Cap.new(row, parent?)         parent: default workspace. Also Caps:Cap(id, parent?)
	  cap:At(cframe, scale?, squash?)           cframe = the crown of the head, front +z, the tip hangs over to +x. As often as you like.
	                                            scale 1 fits a head 2 studs wide and is Cap.HIGH studs tall
	  cap:Show(on)      cap:Destroy()           Destroy before you forget it: its pieces go back to the Kit
	  Cap.names(row) -> { name }                for Kit:Expect, a moment before it is seen

	One shape for all: cloth, trim and one of the felt bands, each only tinted.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rules = require(ReplicatedStorage.Systems.Caps.Rules)

local Cap = {}
Cap.__index = Cap

Cap.HIGH = 2.4 -- studs from the roll to the top of the bend at scale 1
Cap.MIDDLE = Vector3.new(0.45, 0.95, 0) -- of what one sees of it, from the crown

local make: any -- (name, parent, options) -> thing, of Folk

function Cap.Use(fn: any)
	make = fn
end

local function felt(row: any): string
	return "caps/" .. Rules.band(row.cap[3])
end

function Cap.names(row: any): { string }
	return { "caps/cap", "caps/trim", felt(row) }
end

function Cap.new(row: any, parent: Instance?): any
	local colours = { row.cap[1], row.cap[2], row.cap[2] }
	local things = {}
	for n, name in Cap.names(row) do
		things[n] =
			make(name, parent or workspace, { colour = Color3.fromHex(string.format("%06X", colours[n])) })
	end
	return setmetatable({ row = row, things = things }, Cap)
end

function Cap:At(cframe: CFrame, scale: number?, squash: Vector3?)
	for _, thing in self.things do
		thing:At(cframe, scale, squash)
	end
end

function Cap:Show(on: boolean)
	for _, thing in self.things do
		thing:Show(on)
	end
end

function Cap:Destroy()
	for _, thing in self.things do
		thing:Destroy()
	end
	table.clear(self.things)
end

return Cap
