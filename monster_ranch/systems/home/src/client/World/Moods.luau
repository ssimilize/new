--[[
	Moods: three lanterns beside my gate. Hold one for a second and it keeps how large everything is just now; touch it and the ranch
	becomes that again, in a wave from the gate to the far edge. No words: a lantern that keeps something burns. An Extra of the yard.

		local moods = Moods.new(ctx, yard)
		moods:Take(n)       the ranch as lantern n keeps it         moods:Keep(n)       it keeps the ranch as it is
]]

local replicated = game:GetService("ReplicatedStorage")
local Config = require(replicated.Systems.Home.Config)

local Moods = {}
Moods.__index = Moods

local FROM = 2 -- the home step at which they come: before that there is nothing to keep
local SEEN = 150
local APART = 3.2
local GLASS = Vector3.new(0, 5.4, 0)
local HOLD = 0.75 -- after the 0.25 of the finger: a second in all

function Moods.new(ctx: any, yard: any): any
	return setmetatable({ ctx = ctx, yard = yard, clock = 0, look = 0, all = {}, busy = false }, Moods)
end

function Moods:_frame(n: number): CFrame
	local gate = Config.GATE
	local flat = self.yard.plot * CFrame.new(gate.x + 8.5 + APART * (n - 1), 0, gate.z + 4 - 0.6 * n)
	if self.yard.walks then
		return flat
	end
	local Land, at = self.ctx:Get("Land"), flat.Position
	return flat.Rotation + Vector3.new(at.X, if Land then Land:Height(at.X, at.Z) else 0, at.Z)
end

function Moods:_glass(one: any, lit: boolean)
	local Kit = self.ctx.World.Kit
	if one.glass then
		Kit:Drop(one.glass)
	end
	one.lit = lit
	one.glass = Kit:Put(
		"toon/home_mood_" .. one.n .. (if lit then "_lit" else "_dull"),
		one.frame * CFrame.new(GLASS),
		{ parent = self.yard.folder, shadow = false }
	)
end

function Moods:_kept(n: number): boolean
	return self.ctx.Store:Get("profile.Home.moods.m" .. n) ~= nil
end

function Moods:_put(n: number)
	local ctx = self.ctx
	local frame = self:_frame(n)
	local one: any = { n = n, frame = frame, held = nil }
	one.post = ctx.World.Kit:Put("toon/home_mood_" .. n, frame, { parent = self.yard.folder })
	self:_glass(one, self:_kept(n))
	one.stop = ctx.UI.Touch({
		At = function()
			return one.frame * GLASS
		end,
		Size = 3,
		Near = 16,
		Far = 60,
		Icon = "home",
		Name = "HomeMood" .. n,
		On = function()
			return not self.yard.quiet
		end,
		Do = function()
			task.spawn(function()
				self:Take(n)
			end)
		end,
		Hold = function(on)
			one.held = if on then self.clock else nil
		end,
	})
	self.all[n] = one
end

function Moods:_ask(n: number, keep: boolean): boolean
	if self.busy then
		return false
	end
	self.busy = true
	local ok, why = self.ctx.Net:Request("Mood", { n = n, keep = keep })
	self.busy = false
	if not ok then
		self.ctx.UI.Toast({ Text = tostring(why), Icon = "home", Kind = "bad" })
	end
	return ok
end

function Moods:Take(n: number)
	local ctx, one = self.ctx, self.all[n]
	self.yard:Wave() -- the sizes may be here before the answer
	if self:_ask(n, false) and one then
		ctx.Stage.Sound:Play("size", { body = 2, was = 0, at = one.frame.Position, volume = 0.6 })
		ctx.Stage.Fx:Burst("sparkle", one.frame * GLASS, { size = 2 })
		ctx.Stage.Buzz("medium")
	end
end

function Moods:Keep(n: number)
	local ctx, one = self.ctx, self.all[n]
	if self:_ask(n, true) and one and self.all[n] == one then
		self:_glass(one, true)
		ctx.Stage.Fx:Burst("stars", one.frame * GLASS, { size = 1.6 })
		ctx.Stage.Sound:Play("unlock", { at = one.frame.Position })
		ctx.Stage.Buzz("medium")
	end
end

function Moods:Moved()
	for n, one in self.all do
		one.frame = self:_frame(n)
		one.post:PivotTo(one.frame)
		one.glass:PivotTo(one.frame * CFrame.new(GLASS))
	end
end

function Moods:_clear()
	for n, one in self.all do
		one.stop()
		self.ctx.World.Kit:Drop(one.post)
		self.ctx.World.Kit:Drop(one.glass)
		self.all[n] = nil
	end
end

function Moods:Step(dt: number)
	self.clock += dt
	for n, one in self.all do
		if one.held then
			local share = math.min(1, (self.clock - one.held) / HOLD)
			one.glass:PivotTo(one.frame * CFrame.new(GLASS + Vector3.new(0, 0.5 * share, 0)))
			if share == 1 then
				one.held = nil
				task.spawn(function()
					self:Keep(n)
				end)
			end
			one.up = true
		elseif one.up then
			one.up = nil
			one.glass:PivotTo(one.frame * CFrame.new(GLASS))
		end
	end
	self.look -= dt
	if self.look > 0 then
		return
	end
	self.look = 0.5
	local at = self.yard.at
	local near = at
		and ((self.yard.plot.Position - at) * Vector3.new(1, 0, 1)).Magnitude < SEEN
		and (self.ctx.Store:Get("profile.Home.step") or 1) >= FROM
	if not near then
		self:_clear()
	else
		for n = 1, 3 do
			local one = self.all[n]
			if not one then
				self:_put(n)
			elseif one.lit ~= self:_kept(n) then
				self:_glass(one, not one.lit)
			end
		end
	end
end

function Moods:Destroy()
	self:_clear()
end

return Moods
