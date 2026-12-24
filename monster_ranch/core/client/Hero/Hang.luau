--!native
--[[
	Hang: something long that hangs on her and lies on whatever is under it: the scarf of wins (systems/hero_wear, Build/OneMore). It
	moves by itself; here it is told what is around it, all of it as large as effects see her (size 1, about her feet).

		local hang = Hang.new(hero)
		hang:Wear(piece?, others?)      a piece for hero:Effect; nil takes it off. others = { hero }: necks its end may go round
		hang:Step(dt, seen, ride?)      after the place of the hero and before her step. ride = what Walker:Carry is told
		hang:Stop()

	It writes hero.Bodies = { { a, b, r } } (the back she rides on), hero.Necks = { { place, r } } and hero.Ground = how high the ground
	is under her monster.
]]

local Fur = require(script.Parent.Fur)

type Any = any

local Hang = {}
Hang.__index = Hang

local V3 = Vector3.new
local BACK = { -0.3, 0.8, 1.9 } -- studs of the rider behind the seat: along these it lies
local THICK = { 1.1, 0.8, 0.5, 0.3 } -- studs of the rider under the skin: the middle of that back; less where she is thin
local NECK = 0.42 -- of a hero, with what she wears there
local LEAVES = 1.2 -- seconds out of sight until it is let go

function Hang.new(hero: Any): Any
	return setmetatable({ hero = hero, piece = nil, one = nil, others = nil, gone = 0 }, Hang)
end

function Hang:Wear(piece: Any?, others: { Any }?)
	self.others = others
	if piece ~= self.piece then
		self.piece = piece
		self:Stop()
	end
end

function Hang:Stop()
	if self.one then
		self.one:Stop(true)
		self.one = nil
		self.hero.Bodies, self.hero.Necks, self.hero.Ground = nil, nil, nil
	end
end

-- The middle of her monster's back behind the seat, as the seat sees it: { { at, r } }.
local function spine(fur: Any): { Any }
	if not fur.spine then
		fur.spine = {}
		for i, z in BACK do
			local skin, out = Fur.near(fur, V3(0, 0.3, z))
			for _, r in THICK do
				fur.spine[i] = { at = skin - out * r, r = r }
				if Fur.skin(fur, fur.spine[i].at) < -0.7 * r then
					break
				end
			end
		end
	end
	return fur.spine
end

function Hang:_around(ride: Any?)
	local hero = self.hero
	if ride and ride.fur and ride.frame then
		local about, k, stud = hero:Feet().Position, hero._k, ride.stud
		local bodies, last = {}, nil
		for _, one in spine(ride.fur) do
			local place, r = about + (ride.frame * (one.at * stud) - about) / k, one.r * stud / k
			if last then
				table.insert(bodies, { a = last.a, b = place, r = math.min(last.r, r) })
			end
			last = { a = place, r = r }
		end
		hero.Bodies = bodies
		hero.Ground = about.Y + (ride.critter.place.Y - about.Y) / k
	else
		hero.Bodies, hero.Ground = nil, nil
	end
	local necks = nil
	for _, other in self.others or {} do
		if not other._gone and other:Ready() and other._k == hero._k then
			necks = necks or {}
			table.insert(necks, { place = other:At("neck"), r = NECK })
		end
	end
	hero.Necks = necks
end

function Hang:Step(dt: number, seen: boolean, ride: Any?)
	if not self.piece then
		return
	end
	self.gone = if seen then 0 else self.gone + dt
	if self.one and self.gone > LEAVES then
		self:Stop()
	elseif not self.one and seen and self.hero:Ready() then
		self:_around(ride)
		self.one = self.hero:Effect(self.piece, true)
	elseif self.one then
		self:_around(ride)
	end
end

return Hang
