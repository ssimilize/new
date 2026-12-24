--!native
--[[
	Come: what every entrance needs. It hides her, remembers where she belongs, and speaks of places as they are in the
	picture: right, up, near, in studs from her feet.

		local come = Come.new(kit)          in start: she is hidden
		come:Step()                         first of all in step; come.t is the time
		come:At(right, up, near?) -> cframe        upright, looking at us; near > 0 = before her
		come:Flat(right, near, turn?) -> cframe     on the ground, its right is the right of the picture (Toon.shade, drawings
		                                    turned with shape:Turn(90, 0, 0))
		come:Once(name, when) -> boolean    true once, when its time has come
		come:Sound(name, volume?)
		come:Here(pose?, face?, seconds?)   she is there from now on
		come:She(right, up, turn?)          moves her away from her place (turn: a CFrame round her middle); come:Home() puts her back
		come:Away()                         in stop: whatever happened, she stands there
]]

local Toon = require(script.Parent.Toon)

type Any = any
local V = Vector3.new
local WAIST = CFrame.new(0, 2.6, 0)

local Come = {}
Come.__index = Come

function Come.new(kit: Any): Any
	kit.hero:Show(0)
	return setmetatable({ kit = kit, t = 0, done = {} }, Come)
end

function Come:Step()
	local kit = self.kit
	self.t = kit.time
	self.place = self.place or kit.hero:Feet()
	self.ground = self.place.Position
	self.face = Toon.upright(kit, self.ground)
end

function Come:At(right: number, up: number, near: number?): CFrame
	return self.face * CFrame.new(-right, up, -(near or 0))
end

function Come:Flat(right: number, near: number, turn: number?): CFrame
	local side = self.face.XVector
	local x = V(side.X, 0, side.Z)
	x = if x.Magnitude > 0.01 then x.Unit else V(1, 0, 0)
	local z = x:Cross(V(0, 1, 0))
	local place = self.ground - x * right - z * near + V(0, 0.045, 0)
	return CFrame.fromMatrix(place, x, V(0, 1, 0), z) * CFrame.Angles(0, turn or 0, 0)
end

function Come:Once(name: string, when: number): boolean
	if self.t >= when and not self.done[name] then
		self.done[name] = true
		return true
	end
	return false
end

function Come:Sound(name: string, volume: number?)
	local kit = self.kit
	if kit.stage then
		kit.stage.Sound:Play(
			name,
			{ at = kit.hero.Parts[1], volume = (volume or 1) * (if kit.own then 1 else 0.35) }
		)
	end
end

function Come:Here(pose: string?, face: string?, seconds: number?)
	local hero = self.kit.hero
	hero:Show(1)
	if pose then
		hero:Pose(pose)
	end
	if face then
		hero:Face(face, seconds or 1)
	end
end

function Come:She(right: number, up: number, turn: CFrame?)
	local side = -self.face.XVector
	local flat = V(side.X, 0, side.Z)
	flat = if flat.Magnitude > 0.01 then flat.Unit else V(1, 0, 0)
	local offset = self.place:VectorToObjectSpace(flat * right + V(0, up, 0))
	self.kit.hero.Shift = CFrame.new(offset) * (if turn then WAIST * turn * WAIST:Inverse() else CFrame.new())
end

function Come:Home()
	self.kit.hero.Shift = nil
end

function Come:Away()
	local hero = self.kit.hero
	hero.Shift = nil
	hero:Face(nil)
	hero:Show(1)
end

return Come
