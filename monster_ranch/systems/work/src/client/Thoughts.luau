--[[
	Thoughts: what will come out, over every place of my own ranch, before it is there: a cloud with the real thing in it, small. Whoever gives
	the worker another size sees a biscuit become buns, a party cake, a cake with a door. Over a place where I could show something
	stands what the monster would make that I ride, in the size it has now. No list, no clock, no number.

		local thoughts = Thoughts.new(ctx)
		thoughts:Sync(crew | nil, asked, size, evening?)      asked = a place where the one I ride would be the worker, size = hers;
		                                                     evening = seen from the lantern: all of them, large, and those who are out
		thoughts:Step(dt)      thoughts:Shown(place) -> work | nil      thoughts:Destroy()
]]
local replicated = game:GetService("ReplicatedStorage")
local Big = require(replicated.Content.Big)
local Works = require(replicated.Content.Works)
local Places = require(replicated.Systems.Work.Places)

local Thoughts = {}
Thoughts.__index = Thoughts

local FAR = { 60, 80, 150, 420 } -- studs, by the size of who thinks it
local HIGH = 12 -- studs over a place; over a large worker it hangs over her head
local TALL = { 3, 3, 9, 9 } -- so high the works are drawn (system made)
local NIGHT = 52 -- studs: from the lantern they look as large as from here
local POP = 0.32 -- seconds

function Thoughts.new(ctx: any): any
	return setmetatable({ ctx = ctx, all = {}, clock = 0 }, Thoughts)
end

local function put(Kit: any, name: string, at: CFrame): any
	local thing = Kit:Put(name, at, { scale = 1, shadow = false })
	return { thing = thing, size = if thing:IsA("Model") then nil else thing.Size }
end

local function show(one: any, scale: number, at: CFrame)
	if one.size then
		one.thing.Size = one.size * scale
	else
		one.thing:ScaleTo(scale)
	end
	one.thing:PivotTo(at)
end

function Thoughts:_drop(place: string)
	local one = self.all[place]
	if one then
		self.all[place] = nil
		self.ctx.World.Kit:Drop(one.cloud.thing)
		self.ctx.World.Kit:Drop(one.picture.thing)
	end
end

function Thoughts:Shown(place: string): any
	local one = self.all[place]
	return one and one.work
end

function Thoughts:Sync(crew: any, asked: string?, size: number?, evening: any?)
	local Kit = self.ctx.World.Kit
	local camera = workspace.CurrentCamera
	local eye = camera and camera.CFrame.Position
	for place in Places.of do
		local slot, spot = nil, nil
		if crew then
			slot, spot = crew:Slot(place)
		end
		local row = crew and crew.rows[place]
		local big = if place == asked
			then size
			elseif evening and row and not row.on then evening:Size(place)
			elseif row and not row.away and not row.done then row.size
			else nil
		local work = if slot and big then Works.At[place][big] else nil
		local at = work and crew.yard:Frame(spot).Position + Vector3.new(0, HIGH, 0)
		if at and big == 3 and place ~= asked then
			local x, z = Places.stand(3)
			at = (crew.yard:Frame(spot) * CFrame.new(x, 0, z)).Position
				+ Vector3.new(0, Big.SIZES[4].studs + 8, 0)
		end
		if
			not work
			or not eye
			or not evening and (at - eye).Magnitude > FAR[big + 1]
			or not Kit:Has("toon/made_" .. work.id)
		then
			self:_drop(place)
		else
			local one = self.all[place]
			if not one or one.work ~= work then
				local first = one == nil
				self:_drop(place)
				one = {
					work = work,
					cloud = put(Kit, "toon/work_thought", CFrame.new(at)),
					picture = put(Kit, "toon/made_" .. work.id, CFrame.new(at)),
					age = 0,
				}
				self.all[place] = one
				if not first then
					self.ctx.Stage.Sound:Play("pop", { at = at, pitch = 1.3 - 0.15 * big, volume = 0.5 })
				end
			end
			local far = if evening then math.max(1, (at - eye).Magnitude / NIGHT) else 1
			one.at, one.scale = at, if big == 3 and place ~= asked then 5 else far
		end
	end
end

function Thoughts:Step(dt: number)
	self.clock += dt
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local eye = camera.CFrame.Position
	for place, one in self.all do
		one.age += dt
		local u = math.min(1, one.age / POP)
		local pop = 1 + 1.6 * (u - 1) ^ 3 + 0.6 * (u - 1) ^ 2 -- a little too large, then right
		local scale = one.scale * math.max(0.05, pop)
		local at = one.at + Vector3.new(0, 0.35 * one.scale * math.sin(self.clock * 1.3 + #place), 0)
		local flat = Vector3.new(eye.X, at.Y, eye.Z)
		if (flat - at).Magnitude > 0.5 then
			local face = CFrame.lookAt(at, flat) * CFrame.Angles(0, math.pi, 0) -- its front, +z, to the eye
			show(one.cloud, scale, face)
			local tall = TALL[one.work.size + 1]
			show(
				one.picture,
				scale * 3.6 / tall,
				face
					* CFrame.new(0, -1.7 * scale, 1.6 * scale)
					* CFrame.Angles(0.12, 0.5 * math.sin(self.clock * 0.8 + #place), 0)
			)
		end
	end
end

function Thoughts:Destroy()
	for place in table.clone(self.all) do
		self:_drop(place)
	end
end

return Thoughts
