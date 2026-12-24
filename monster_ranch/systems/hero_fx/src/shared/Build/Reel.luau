--!native
--[[
	Reel: what every awakening film does the same way. The film itself (who, where, when) stays in its piece.

		local reel = Reel.new(kit, { HALL, BORN, { SHUT, DAY } })      in start; the moments are those of Away.soft
		reel:Step(t)                        first thing in step: reel.ground, reel.eye (the camera or nil), reel.lens
		reel:Spot(x, up, near) -> cframe    a place in the room, looking at us: right, up, near, in studs from where she stood
		reel:Line(thing, from, to, wide?)   for what hangs or is stretched between two cframes or places
		reel:Over(thing, x, up, size, roll?, near?)     on the picture itself: the picture is 1.87 to each side and 1.05 up and
		                                    down, whatever the lens is; near > 0 = before what else lies on the picture
		Reel.hide(list)                     everything in it, lists in lists too
		Reel.sound(when, name)              a row
		Reel.short(when, sounds, face?)     the rows of a flight or far version: she awakes at `when`
		Reel.stop(state)                    the stop of every film
]]
local Away = require(script.Parent.Away)
local Toon = require(script.Parent.Toon)

type Any = any
local V = Vector3.new
local rad, pi = math.rad, math.pi

local Reel = {}
Reel.__index = Reel

function Reel.new(kit: Any, cuts: { Any }?): Any
	return setmetatable({ kit = kit, cuts = cuts or {}, soft = Away.soft(kit), lens = 1 }, Reel)
end

function Reel:Step(t: number)
	local eye = workspace and workspace.CurrentCamera
	self.eye = eye
	self.ground = Away.at(self.kit.hero)
	self.lens = if eye then math.tan(rad(eye.FieldOfView or 70) / 2) / 0.7 else 1
	self.soft:Step(eye, t, self.cuts)
end

function Reel:Spot(x: number, up: number, near: number?): CFrame
	local ground = self.ground
	return CFrame.new(ground * V(-x, up, -(near or 0))) * ground.Rotation
end

local function place(what: any): Vector3
	return if typeof(what) == "CFrame" then what.Position else what
end

function Reel:Line(thing: Any, from: any, to: any, wide: number?)
	local a, b = place(from), place(to)
	local long = (b - a).Magnitude
	if long < 0.02 then
		thing:Hide()
		return
	end
	thing:Put(Toon.along(self.kit, a, b), V(wide or 1, long, 0.3))
end

function Reel:Over(thing: Any, x: number, up: number, size: any, roll: number?, near: number?)
	local eye = self.eye
	if not eye then
		thing:Hide()
		return
	end
	local much = if type(size) == "number" then V(size, size, 0.1) else size
	local far = 1.5 - 0.06 * (near or 0)
	thing:Put(
		eye.CFrame
			* CFrame.new(x * far / 1.5, up * far / 1.5, -far / self.lens)
			* CFrame.Angles(0, pi, roll or 0),
		V(much.X * far / 1.5, much.Y * far / 1.5, much.Z)
	)
end

function Reel.hide(list: Any)
	for _, thing in list do
		if thing.Hide then
			thing:Hide()
		else
			Reel.hide(thing)
		end
	end
end

function Reel.sound(when: number, name: string): Any
	return {
		when,
		function(s)
			s:Sound(name)
		end,
	}
end

function Reel.short(when: number, sounds: { string }, face: string?): { Any }
	return {
		{
			0,
			function(s)
				s.hero:Face(face or "smirk")
				s:Sound(sounds[1])
				s:Aura(0)
			end,
		},
		{
			when,
			function(s)
				s:Awake()
				s.hero:Face("laugh", 1.2)
				s:Lift(0.8, 0.15)
				for i = 2, #sounds do
					s:Sound(sounds[i])
				end
			end,
		},
		{
			when + 0.8,
			function(s)
				s:Lift(0.3, 0.4)
				s:Aura(0.8)
			end,
		},
	}
end

function Reel.stop(state: Any)
	local hero = state.kit.hero
	hero.Shift = nil
	hero.Lift = 0
end

return Reel
