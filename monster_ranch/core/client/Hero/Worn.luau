--!native
--[[
	Worn: the effects she has put on (look.effects), where they belong in the game and not only in the studio: the aura while she
	stands and goes, quieter when she runs; footsteps when she walks; the trail when she leaps and flies; the entrance when she
	comes home; the awakening when she is asked for it. Whoever holds her (Walker, Flyer) says what she does.

		local worn = Worn.new(hero, { own? })
		worn:Step(dt, { seen, ground, moving, near? = studs to who looks, hot? = the fever of a flight })
		worn:Under(ride, dt)            before the step of the hero: she rides, and her footsteps come from under its paws (Paws);
		                                nil: she does not
		worn:Arrive() -> boolean        her entrance, once; false when she wears none
		worn:Awaken({ short?, done? }) -> show?      the film for herself, the cheap one for others, short = 1.6 s for the flight
		worn:Free()                     an entrance ends now: she walks away
		worn:Busy() -> boolean          an entrance or an awakening is playing: it poses her, nobody else does
		worn:Home()                     an awakening is over: her own clothes again
		worn:Stop(at_once?)
		Worn.Quality = fn() -> 1..3     set by systems/hero; without it 3

	A thing nobody sees is let go after a moment. Of others only the nearest few wear theirs, in the light version.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Make = require(script.Parent.Make)
local Paws = require(script.Parent.Paws)

type Any = any

local Worn = {}
Worn.__index = Worn
Worn.Quality = function(): number
	return 3
end

local FAR = 52 -- studs: further away nobody sees what glitters around somebody else
local LEAVES = 1.6 -- seconds a thing is kept when it is not needed
local OTHERS = { 0, 2, 4 } -- heroes of others with effects at once, by quality

local wearing = 0 -- others with effects, now

-- systems/hero_fx tells every piece in three qualities, and an awakening three times.
local versions: Any = nil
local function version(piece: Any, as: string?, quality: number): Any
	if versions == nil then
		local folder = ReplicatedStorage:FindFirstChild("Systems")
		local fx = folder and folder:FindFirstChild("HeroFx")
		local file = fx and fx:FindFirstChild("Versions")
		versions = file and require(file) :: any or false
	end
	return if versions then versions.of(piece, as, quality) else piece
end

local function find(path: string?): Any
	if not path then
		return nil
	end
	local fine, piece = pcall(Make.here, path) -- nil while it is on its way: asked again in the next step
	return if fine then piece else nil
end

function Worn.new(hero: Any, options: Any?): Any
	return setmetatable({
		hero = hero,
		own = options ~= nil and options.own == true,
		on = {}, -- [slot] = { one, left }
		look = nil,
		counted = false,
		loud = 0,
	}, Worn)
end

function Worn:_count(on: boolean)
	if self.own or self.counted == on then
		return
	end
	self.counted = on
	wearing += if on then 1 else -1
end

function Worn:Stop(at_once: boolean?)
	for slot, one in self.on do
		self.on[slot] = nil
		one.effect:Stop(at_once)
	end
	self:_count(false)
end

-- as: whom it takes for her (Paws). Another one, and it begins anew; what lies there may fade.
function Worn:_keep(slot: string, path: string?, want: boolean, dt: number, strength: number, as: Any?)
	local one = self.on[slot]
	if one and one.as ~= as then
		self.on[slot] = nil
		one.effect:Stop()
		one = nil
	end
	if want and path then
		if not one then
			local piece = find(path)
			if not piece then
				return
			end
			local quality = if self.own then Worn.Quality() else 1
			one = {
				effect = self.hero:Effect(version(piece, nil, quality), true, as),
				as = as,
				left = 0,
				strength = 0,
			}
			one.effect.kit.shy = true
			self.on[slot] = one
		end
		one.left = LEAVES
	elseif one then
		strength = 0
		one.left -= dt
		if one.left <= 0 then
			self.on[slot] = nil
			one.effect:Stop()
			return
		end
	end
	if one then
		one.strength += (strength - one.strength) * (1 - math.exp(-dt * 5))
		one.effect.kit.strength = one.strength
	end
end

function Worn:Under(ride: Any?, dt: number)
	local paws = self.paws
	if not ride or not self.look or not self.look.effects or not self.look.effects.steps then
		self.paws, self.treads = nil, false
		return
	end
	if not paws or paws.size ~= ride.size then
		paws = Paws.new(self.hero, ride.size)
		self.paws = paws
	end
	paws:Step(dt, ride)
	self.treads = ride.speed > 3 and not ride.air and not ride.climbs and (ride.swim or 0) < 0.3
end

function Worn:Step(dt: number, now: Any)
	local hero = self.hero
	local paws = self.paws
	-- An awakened hero keeps her own effects; only the aura is that of her awakening.
	local show = hero._show
	local look = if show then show._own else hero._look
	if look ~= self.look then -- other clothes, other effects, other colours
		self:Stop()
		self.look = look
	end
	local effects = look and look.effects
	if not effects then
		return
	end
	local seen = now.seen and hero:Ready() and not (show and not show.Done) and not self.coming
	if seen and not self.own then
		local near = (now.near or 0) < FAR * (if paws then math.max(1, Paws.LARGE[paws.size + 1]) else 1)
		seen = near and (self.counted or wearing < OTHERS[Worn.Quality()])
		self:_count(seen and next(effects) ~= nil)
	end
	local flying = not now.ground and now.flying
	-- An aura is for whoever stands and shows herself; while she runs it only smoulders. In a flight the fever wakes it.
	local loud = if flying then (if now.hot then 1 else 0) elseif now.moving then 0.5 else 1
	self:_keep("aura", effects.aura, seen and loud > 0 and not show, dt, loud)
	if paws then
		self:_keep("steps", effects.steps, seen and self.treads, dt, 1, paws)
	else
		self:_keep("steps", effects.steps, seen and now.ground and now.moving, dt, 1)
	end
	local trails = now.trails
	if trails == nil then
		trails = not now.ground
	end
	self:_keep("trail", effects.trail, seen and trails, dt, 1)

	local coming = self.coming
	if coming then
		coming.left -= dt
		if coming.left <= 0 or not now.seen then
			self:Free()
		end
	end
end

function Worn:Arrive(): boolean
	local look = self.hero._look
	local piece = find(look and look.effects and look.effects.entrance)
	if not piece or self.coming or not self.hero:Ready() then
		return false
	end
	self:Stop(true)
	self.hero:Show(0) -- every entrance shows her itself, when it is her moment: not one frame of her before it
	local quality = if self.own then Worn.Quality() else 1
	self.coming = { effect = self.hero:Effect(version(piece, nil, quality), true), left = piece.seconds or 2 }
	return true
end

function Worn:Free()
	local coming = self.coming
	if coming then
		self.coming = nil
		coming.effect:Stop()
		self.hero.Shift = nil
		self.hero:Show(1)
	end
end

function Worn:Busy(): boolean
	local show = self.hero._show
	return self.coming ~= nil or show ~= nil and not show.Done
end

function Worn:Home()
	local show = self.hero._show
	if show then
		show:Home()
	end
end

function Worn:Awaken(options: Any?): Any
	local o = options or {}
	local look = self.hero._look
	local piece = find(look and look.effects and look.effects.awakening)
	if not piece or self.hero._show or not self.hero:Ready() then
		return nil
	end
	self:Free()
	self:Stop(true)
	local as = if o.short then "flight" elseif self.own then "film" else "far"
	return self.hero:Awaken(version(piece, as, if self.own then Worn.Quality() else 1), {
		film = as == "film",
		done = o.done,
	})
end

return Worn
