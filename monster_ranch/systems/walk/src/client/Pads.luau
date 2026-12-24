--[[
	Pads: how he is told where to go. Beside the gate of my ranch lie cushions, one for each open land, with something of that land on it.
	Stand on one: it sinks, he understands. No list, no words. Only on my own ranch, once he has been up.

		Pads.new(ctx) -> pads
		pads:Step(dt, now, frame, edge, lands, waits)        frame = the ranch (nil: none are there); edge = its rim in studs; lands = ids he can
		                                                     go to; waits = the one he will go to soon
		pads:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Worlds = require(ReplicatedStorage.Content.Worlds)
local Measure = require(ReplicatedStorage.Systems.Home.Measure) :: any

local Pads = {}
Pads.__index = Pads

local NEAR = 150
local HOLD = 1.1 -- seconds one stands on it until he has understood
local HIGH = 4.4 -- studs: the thing on it
local SIGN: { [string]: string } = {
	toon = "toon/sheep",
	plush = "plush/bunny",
	jelly = "jelly/gummy",
	clay = "clay/snail",
	foil = "foil/bell",
	painted = "painted/palette",
	film = "film/reel",
	fluff = "fluff/cat",
	moon = "moon/biscuit",
}

function Pads.new(ctx: any): any
	return setmetatable({ ctx = ctx, pads = {}, asked = -9 }, Pads)
end

function Pads:_clear(land: string)
	local pad = self.pads[land]
	self.ctx.World.Kit:Drop(pad.thing)
	self.ctx.World.Kit:Drop(pad.sign)
	self.pads[land] = nil
end

function Pads:_put(land: string)
	local Kit, size = self.ctx.World.Kit, Measure[SIGN[land]]
	local tall = math.max(size[3] - size[2], size[1] * 1.2)
	self.pads[land] = {
		thing = Kit:Put("toon/umble_pad", CFrame.new(), { colour = Worlds.ById[land].colours.accent }),
		sign = Kit:Put(SIGN[land], CFrame.new(), { scale = HIGH / tall }),
		low = -size[2] * HIGH / tall,
		press = 0,
		held = 0,
	}
end

function Pads:Step(dt: number, now: number, frame: CFrame?, edge: number, lands: { string }, waits: any)
	local eye = workspace.CurrentCamera.CFrame.Position
	local there = frame ~= nil and (eye - frame.Position).Magnitude < NEAR
	for land in table.clone(self.pads) do
		if not there or not table.find(lands, land) then
			self:_clear(land)
		end
	end
	if not there or not frame then
		return
	end
	local ctx = self.ctx
	local Mount, Stage = ctx:Get("Mount"), ctx.Stage
	local place = Mount and Mount:Place()
	for i, land in lands do
		if not self.pads[land] then
			self:_put(land)
		end
		local pad = self.pads[land]
		local a = math.rad(21 + (i - 1) * 13)
		local at = frame
			* CFrame.new(math.sin(a) * (edge + 8), 0, math.cos(a) * (edge + 8))
			* CFrame.Angles(0, a, 0)
		local off = place and at:PointToObjectSpace(place.Position)
		local on = off ~= nil and math.abs(off.X) < 5 and math.abs(off.Z) < 5 and math.abs(off.Y) < 5
		if on and not pad.on then
			Stage.Sound:Play("rustle", { at = at.Position, pitch = 1.2 })
		end
		pad.on = on
		local was = pad.held
		pad.held = if on and waits ~= land then pad.held + dt else 0
		if was < HOLD and pad.held >= HOLD and now - self.asked > 2 then
			self.asked = now
			Stage.Fx:Burst("sparkle", at.Position + Vector3.new(0, 3, 0), { size = 3 })
			Stage.Sound:Play("giant.look", { at = at.Position })
			task.spawn(function()
				ctx.Net:Request("Go", { land = land })
			end)
		end
		pad.press += ((if on then 1.2 else 0) - pad.press) * math.min(dt * 9, 1)
		pad.thing:PivotTo(at * CFrame.new(0, -pad.press, 0))
		-- What lies on it lifts off, turns, and hops when he has said: soon.
		local hop = if waits == land then math.abs(math.sin(now * 5)) * 2 else 0.35 * math.sin(now * 1.8 + i)
		pad.sign:PivotTo(
			at
				* CFrame.new(0, 3 + pad.low + hop + (if on then 5 else 0), 0)
				* CFrame.Angles(0, now * (if on then 3 else 0.6) + i, 0)
		)
	end
end

function Pads:Destroy()
	for land in table.clone(self.pads) do
		self:_clear(land)
	end
end

return Pads
