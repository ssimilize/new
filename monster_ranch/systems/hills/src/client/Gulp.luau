--[[
	Gulp: the way into a Hollow and out of it. In: the Hill breathes in, off she goes, its mouth shuts, gulp. Out: her fur tickles it,
	ah .. ah .., and it sneezes her far out over the land. Meanwhile the mouth is over the picture, so nobody sees the server's word travel.

		Gulp.new(ctx) -> gulp
		gulp:In(row, ask)            she stands before the open door; ask() = the word to the server, said in the dark
		gulp:Out(row, ask)           she stands at the way out
		gulp:Blow(row)               out without being asked: it shuts
		gulp:Step(now, inside)       every frame; inside = the server's word: is she in it now
		gulp:Busy() -> boolean
		gulp:Destroy()
]]

local Players = game:GetService("Players")
local Hills = game:GetService("ReplicatedStorage").Systems.Hills
local Hollow = require(Hills.Hollow)
local Toss = require(Hills.Toss)

local Gulp = {}
Gulp.__index = Gulp

local LIPS =
	{ g_toon_2 = { 0xFF8FB4, 0xD93A78 }, g_toon_3 = { 0x7A3FD0, 0x2B145E }, other = { 0xFF9AA8, 0xC93B5E } }
local BREATH, TICKLE = 0.38, 0.62 -- seconds until the mouth shuts: in, out
local SHUT, OPEN, LONGEST = 0.16, 0.3, 2.4

function Gulp.new(ctx: any): any
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn = "HollowMouth", true, false
	gui.DisplayOrder, gui.Enabled = 90, false
	local lips = {}
	for i = 1, 4 do -- a lip and what is behind it, above and below
		local half: any = Instance.new("Frame")
		half.AnchorPoint = Vector2.new(0.5, if i % 2 == 1 then 1 else 0)
		half.BorderSizePixel, half.ZIndex = 0, if i < 3 then 1 else 2
		half.Size = UDim2.fromScale(1.6, 1.3)
		half.Parent = gui
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(0.5, 0)
		round.Parent = half
		lips[i] = half
	end
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return setmetatable({ ctx = ctx, gui = gui, lips = lips, shown = -1 }, Gulp)
end

local function colour(hex: number): Color3
	return Color3.fromHex(string.format("%06x", hex))
end

function Gulp:_begin(what: string, row: any, ask: (() -> ())?)
	self.what, self.row, self.ask, self.since, self.opens = what, row, ask, self.ctx:Now(), nil
	local two = LIPS[row.key] or LIPS.other
	for i, half in self.lips do
		half.BackgroundColor3 = colour(two[if i < 3 then 1 else 2])
	end
end

function Gulp:Busy(): boolean
	return self.what ~= nil
end

-- Thrown, whatever speed she has now.
function Gulp:_throw(dx: number, dz: number, up: number, vy: number, most: number)
	local Mount = self.ctx:Get("Mount")
	local seen = Mount:Seen(Players.LocalPlayer.UserId)
	local v = if seen then seen.velocity else Vector3.zero
	local vx, vz = Toss(math.min(Mount:Size(), 1), dx, dz, up, vy, most)
	Mount:Fling(vy, vx - v.X, vz - v.Z)
end

function Gulp:In(row: any, ask: () -> ())
	local Mount, Stage = self.ctx:Get("Mount"), self.ctx.Stage
	if self.what or Mount:Busy() or self.ctx:Now() < (self.rest or 0) then
		return
	end
	self:_begin("in", row, ask)
	local x, z = Hollow.door(row)
	local at = Mount:Place().Position
	local door = Vector3.new(x, at.Y + 5, z)
	Stage.Sound:Voice(row.line, "surprised", { kg = 5000, at = door })
	Stage.Sound:Play("whoosh", { at = door, pitch = 0.7 })
	Stage.Fx:Burst("dust", at, { size = 2.4, ground = at.Y })
	self:_throw(x - at.X, z - at.Z, 1, 24, 34)
end

function Gulp:Out(row: any, ask: () -> ())
	if self.what or self.ctx:Get("Mount"):Busy() then
		return
	end
	self:_begin("out", row, ask)
	self.ctx.Stage.Sound:Voice(row.line, "sneeze", { kg = 4000 })
	self.ctx.Stage.Camera:Shake(0.08)
end

function Gulp:Blow(row: any)
	self:_begin("out", row, nil)
	self.since -= TICKLE + SHUT -- it is dark already
end

function Gulp:_lands(inside: boolean)
	local ctx, row = self.ctx, self.row
	local Stage, at = ctx.Stage, ctx:Get("Mount"):Place().Position
	local _, _, turn = Hollow.door(row)
	local out = Vector3.new(math.sin(turn), 0, math.cos(turn))
	if inside and self.what == "in" then
		Stage.Sound:Play("pop", { pitch = 0.7 })
		Stage.Fx:Burst("dust", at, { size = 2, ground = at.Y })
		self:_throw(-out.X * 9, -out.Z * 9, 0, 26, 30)
	elseif not inside and self.what == "out" then
		Stage.Camera:Shake(0.35)
		Stage.Camera:Kick({ fov = 16, push = -1 })
		Stage.Sound:Play("whoosh", { pitch = 0.9 })
		Stage.Fx:Burst("poof", at, { size = 5, ground = at.Y })
		self:_throw(out.X * 42, out.Z * 42, 0, 48, 60)
	end
end

function Gulp:Step(now: number, inside: boolean)
	local shut = 0
	if self.what then
		local t = now - self.since
		local dark = (if self.what == "in" then BREATH else TICKLE) + SHUT
		if self.what == "out" and not self.ticked and t > TICKLE / 2 then
			self.ticked = true
			self.ctx.Stage.Camera:Shake(0.2)
		end
		if self.opens then
			shut = 1 - math.clamp((now - self.opens) / OPEN, 0, 1)
			shut *= shut
			if shut == 0 then
				self.what, self.ticked = nil, nil
			end
		else
			shut = math.clamp((t - dark + SHUT) / SHUT, 0, 1) ^ 2
			if shut == 1 then
				if self.ask then
					self.ask()
					self.ask = nil
					self.ctx.Stage.Sound:Play("bubble", { pitch = 0.5 })
				end
				-- Once the server has said so and she stands there; or it has said no, then she sees again where she was.
				if (inside == (self.what == "in") and t > dark + 0.12) or t > LONGEST then
					self.opens = now
					self.rest = if self.what == "in" and not inside then now + 5 else 0 -- not again at once
					self:_lands(inside)
				end
			end
		end
	end
	if shut ~= self.shown then
		self.shown = shut
		self.gui.Enabled = shut > 0.002
		for i, half in self.lips do
			local y = shut * (if i < 3 then 0.66 else 0.6) - 0.1
			half.Position = UDim2.fromScale(0.5, if i % 2 == 1 then y else 1 - y)
		end
	end
end

function Gulp:Destroy()
	self.gui:Destroy()
end

return Gulp
