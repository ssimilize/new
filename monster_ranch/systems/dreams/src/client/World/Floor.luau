--[[
	Floor: one floor of a dream in the world. It is dreamt in front of the rider's feet: nothing is there until she comes near, then ground,
	walls and things come up out of nothing, one after the other, and stay.

	  Floor.new(ctx, { place, made, x, z, slot, now?, wish?, last?, past? }) -> floor      wish = row of Wishes, last = here it ends; now = everything is there at once (pictures, reduced motion)
	  floor:Step(dt, seen)       seen = { x, z, size, row = the dream's row or nil }      once a frame
	  floor:Of(role) -> { thing }      thing = { item, room, cframe, body = instance, up = 0..1, set = fn(cframe) }
	  floor:Frame(room) -> CFrame      its beginning, looking ahead (-z)
	  floor:Ready() -> boolean         the ground under and before her is there
	  floor:Destroy()
	Everything lives in the bin of the floor; pieces go back to the kit.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Bin = require(ReplicatedStorage.Packages.Bin)
local Shared = ReplicatedStorage.Systems.Dreams
local Config = require(Shared.Config)
local Fit = require(Shared.Fit)
local Make = require(Shared.Make)
local Plan = require(Shared.Plan)
local Places = require(Shared.Places)

local REACH = { 74, 120, 170, 330 } -- how far ahead of her the world is dreamt, by her size
local RISE = 0.55 -- seconds a thing takes to come up
local DEEP = 46 -- from so far below
local AT_ONCE = 9 -- new things in one frame
local VECTOR = Vector3.new

local Floor = {}
Floor.__index = Floor

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local function part(shape: string, size: Vector3, colour: Color3, solid: boolean): any
	local one: any = Instance.new(if shape == "ramp" then "WedgePart" else "Part")
	one.Anchored, one.CanCollide, one.CanTouch, one.CanQuery = true, solid, false, solid
	one.TopSurface, one.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	one.Material = Enum.Material.SmoothPlastic
	one.Size, one.Color = size, colour
	return one
end

-- Overshoots a little, as everything here does.
local function spring(share: number): number
	local s = 1 - share
	return 1 - s * s * s * math.cos(share * 7)
end

function Floor.new(ctx: any, options: any): any
	local place = Places.ById[options.place]
	local self = setmetatable({
		_ctx = ctx,
		_bin = Bin.new(),
		_now = options.now == true,
		_place = place,
		_folder = Instance.new("Folder"),
		_origin = VECTOR(options.x, Config.HIGH, options.z),
		_things = {},
		_waiting = {},
		_rising = {},
		_roles = {},
		_slot = options.slot,
		Made = options.made,
	}, Floor)
	self._folder.Name = "Dream"
	self._folder.Parent = workspace
	self._bin:Add(self._folder)
	local made = options.made
	self:_plan(Plan.start(place), made.start, 0)
	for index, room in made.rooms do
		self:_plan(Plan.room(room, place), room, index)
	end
	self:_plan(Plan.doors(place), made.doors, #made.rooms + 1)
	if options.past then
		local past = options.past
		local land = Places.ById[past.land] or place
		self:_plan({ Plan.past(past, land) }, made.rooms[past.room], past.room)
	end
	if options.wish then
		local hide = made.hide
		self:_plan({ Plan.wish(options.wish, hide.size, hide.side) }, made.rooms[hide.room], hide.room)
		if options.last then
			self:_plan({ Plan.ending(options.wish) }, made.doors, #made.rooms + 1)
		end
	end
	-- What this floor needs comes first; until then a piece is plain, in its true size.
	local names, known = {}, {}
	for _, thing in self._things do
		local name = if thing.item.shape == "toy" then place.world .. "/" .. place.toy else thing.item.name
		if name and not known[name] then
			known[name] = true
			table.insert(names, name)
		end
	end
	ctx.World.Kit:Expect(names)
	return self
end

function Floor:Frame(frame: any): CFrame
	return CFrame.new(self._origin + VECTOR(frame.x, 0, frame.z))
		* CFrame.Angles(0, -frame.turn * math.pi / 2, 0)
end

function Floor:_plan(list: { any }, frame: any, room: number)
	local base = self:Frame(frame)
	for _, item in list do
		if item.shape == "mark" then
			continue -- only says where something is
		end
		if item.role == "drift" and item.up > 0 and self:_over(frame, item) then
			continue -- it would be the ceiling of another room
		end
		local cframe = base
			* CFrame.new(item.right, item.up, -item.ahead)
			* CFrame.Angles(0, math.rad(item.turn), 0)
			* CFrame.Angles(0, 0, math.rad(item.tilt or 0))
		local thing = { item = item, room = room, cframe = cframe, up = 0, home = cframe }
		table.insert(self._things, thing)
		table.insert(self._waiting, thing)
		if item.role then
			self._roles[item.role] = self._roles[item.role] or {}
			table.insert(self._roles[item.role], thing)
		end
	end
end

-- Does something in the sky of this room hang over another one? Then nobody would see the sleeper.
function Floor:_over(frame: any, item: any): boolean
	local x, z = Make.point(frame, item.right, item.ahead)
	local reach = 70
	for _, room in self.Made.rooms do
		if room ~= frame then
			local right, ahead = Make.inside(room, x, z)
			if
				math.abs(right) < Config.ROOM.wide / 2 + reach
				and ahead > -reach
				and ahead < Config.ROOM.long + reach
			then
				return true
			end
		end
	end
	return false
end

function Floor:Of(role: string): { any }
	return self._roles[role] or {}
end

-- ─── Making ─────────────────────────────────────────────────────────────────────────

local function tone(place: any, name: string): Color3
	if name == "floor" then
		return rgb(place.floor[1])
	elseif name == "other" then
		return rgb(place.floor[2])
	elseif name == "wall" then
		return rgb(place.wall[1])
	elseif name == "water" then
		return rgb(place.water)
	end
	return rgb(place.edge)
end

-- Several parts that move as one; `foot` is where they stand.
local function group(self: any, thing: any, list: { { any } })
	local parts = {}
	for index, row in list do
		row[1].Parent = self._folder
		parts[index] = { row[1], row[2] }
	end
	thing.body = list[1][1]
	thing.parts = parts
	thing.set = function(cframe: CFrame)
		thing.cframe = cframe
		for _, one in parts do
			one[1].CFrame = cframe * one[2]
		end
	end
end

local MAKE: { [string]: (any, any, any, any) -> () } = {
	-- A tile: its body in a deep shade, on it a lighter lid with a joint all round.
	tile = function(self, thing, item, place)
		local colour = tone(place, item.tone)
		local body = part(
			"block",
			VECTOR(item.wide, item.high - 1.2, item.long),
			colour:Lerp(Color3.new(0.3, 0.08, 0.32), 0.38),
			true
		)
		local lid = part("block", VECTOR(item.wide - 1.1, 1.2, item.long - 1.1), colour, true)
		local list = {
			{ body, CFrame.new(0, (item.high - 1.2) / 2, 0) },
			{ lid, CFrame.new(0, item.high - 0.6, 0) },
		}
		if item.rim then -- at the outer side: icing, a curb, a hem
			local rim = part("block", VECTOR(3, 2.4, item.long), rgb(place.edge), false)
			table.insert(list, { rim, CFrame.new(item.rim * (item.wide / 2 - 1), item.high - 0.7, 0) })
		end
		group(self, thing, list)
	end,
	-- Skirting board, wall, rail, and stripes on it.
	wall = function(self, thing, item, place)
		local colour, stripe, edge = tone(place, item.tone), rgb(place.wall[2]), rgb(place.edge)
		local list = {
			{
				part("block", VECTOR(item.wide, item.high, item.long), colour, true),
				CFrame.new(0, item.high / 2, 0),
			},
		}
		if item.high > 12 then
			for _, row in { { 0, item.high * 0.09 }, { item.high * 0.955, item.high * 0.045 } } do
				table.insert(list, {
					part("block", VECTOR(item.wide + 0.4, row[2], item.long + 1.6), edge, false),
					CFrame.new(0, row[1] + row[2] / 2, 0),
				})
			end
			local count = math.max(1, math.floor(item.wide / 13))
			for index = 1, count do
				table.insert(list, {
					part(
						"block",
						VECTOR(item.wide / count * 0.42, item.high * 0.84, item.long + 0.5),
						stripe,
						false
					),
					CFrame.new(((index - 0.5) / count - 0.5) * item.wide, item.high * 0.51, 0),
				})
			end
		end
		group(self, thing, list)
	end,
	block = function(self, thing, item, place)
		group(self, thing, {
			{
				part("block", VECTOR(item.wide, item.high, item.long), tone(place, item.tone), item.solid),
				CFrame.new(0, item.high / 2, 0),
			},
		})
	end,
	ramp = function(self, thing, item, place)
		group(self, thing, {
			{
				part("ramp", VECTOR(item.wide, item.high, item.long), tone(place, item.tone), true),
				CFrame.new(0, item.high / 2, 0),
			},
		})
	end,
	water = function(self, thing, item, place)
		local top = part("block", VECTOR(item.wide, item.high, item.long), tone(place, "water"), false)
		top.Transparency, top.Reflectance = 0.25, 0.08
		group(self, thing, { { top, CFrame.new(0, item.high / 2, 0) } })
	end,
	-- A round plate on a ring: how deep the dent is says how heavy somebody has to be.
	plate = function(self, thing, item, place)
		local list = {}
		for index, row in
			{
				{ item.wide, 0.7, place.wall[2] },
				{ item.wide * 0.86, 1.4, place.edge },
				{ Config.BODY.long[item.weight + 1], 1.7, place.floor[2] },
			}
		do
			local disc = part("block", VECTOR(row[2], row[1], row[1]), rgb(row[3]), index < 3)
			disc.Shape = Enum.PartType.Cylinder
			list[index] = { disc, CFrame.new(0, row[2] / 2, 0) * CFrame.Angles(0, 0, math.pi / 2) }
		end
		group(self, thing, list)
	end,
	wind = function(self, thing, item)
		local box = part("block", VECTOR(item.wide, item.high, item.long), Color3.new(1, 1, 1), false)
		box.Transparency = 1
		group(self, thing, { { box, CFrame.new(0, item.high / 2, 0) } })
	end,
	-- A roof on a post: under it the trouble has no say.
	shelter = function(self, thing, item, place)
		local post = part("block", VECTOR(3, item.high, 3), rgb(place.edge), true)
		local roof = part("block", VECTOR(2, item.wide, item.long), rgb(place.wall[2]), false)
		roof.Shape = Enum.PartType.Cylinder
		local ring = part("block", VECTOR(0.5, item.wide, item.long), rgb(place.floor[2]), false)
		ring.Shape = Enum.PartType.Cylinder
		group(self, thing, {
			{ post, CFrame.new(0, item.high / 2, 0) },
			{ roof, CFrame.new(0, item.high, 0) * CFrame.Angles(0, 0, math.pi / 2) },
			{ ring, CFrame.new(0, 0.3, 0) * CFrame.Angles(0, 0, math.pi / 2) },
		})
	end,
	-- A frame as high as who fits, and a leaf with a handle as high as he reaches.
	door = function(self, thing, item, place)
		local edge, leaf = rgb(place.edge), rgb(if item.size % 2 == 0 then place.wall[1] else place.floor[2])
		local w, h, thick = item.wide, item.high, math.max(0.6, item.wide * 0.12)
		local knob = part("block", VECTOR(1, 1, 1) * math.max(0.5, w * 0.12), rgb(place.water), false)
		knob.Shape = Enum.PartType.Ball
		group(self, thing, {
			{ part("block", VECTOR(w, h, item.long * 0.4), leaf, true), CFrame.new(0, h / 2, 0) },
			{
				part("block", VECTOR(thick, h + thick, item.long), edge, true),
				CFrame.new(-(w + thick) / 2, (h + thick) / 2, 0),
			},
			{
				part("block", VECTOR(thick, h + thick, item.long), edge, true),
				CFrame.new((w + thick) / 2, (h + thick) / 2, 0),
			},
			{
				part("block", VECTOR(w + thick * 2.6, thick, item.long * 1.2), edge, true),
				CFrame.new(0, h + thick / 2, 0),
			},
			{ knob, CFrame.new(w * 0.34, math.min(h * 0.8, item.handle), item.long * 0.34) },
		})
	end,
}

-- `studs` high, but never wider than `most`. It stands on its lowest point, also when its origin is in its middle; what has roots or hangs
-- in the sky is put where the plan says.
local ROOTS = { tall = true, drift = true }
function Floor:_piece(thing: any, name: string, studs: number, most: number?)
	local kit = self._ctx.World.Kit
	local scale, low = Fit.of(name, studs, most)
	-- The front of a recipe is +z, she comes from there.
	-- `big`: whoever stands guard changes its size (Live).
	local lift, turn = if ROOTS[thing.item.role] then 0 else -low, CFrame.Angles(0, math.pi, 0)
	local at = thing.cframe * CFrame.new(0, lift, 0) * turn
	local body = kit:Put(name, at, { scale = scale, parent = self._folder })
	thing.body = body
	thing.set = function(cframe: CFrame)
		thing.cframe = cframe
		body:PivotTo(cframe * CFrame.new(0, lift * (thing.big or 1), 0) * turn)
	end
	thing.drop = function()
		kit:Drop(body)
	end
end

-- What one makes big: `size` is the body it has now, its top level with the ground when it is a bridge.
function Floor:Toy(thing: any, size: number)
	if thing.size == size and thing.body then
		return
	end
	thing.size = size
	if thing.drop then
		thing.drop()
	end
	local studs = Config.BODY.high[size + 1]
	local name = self._place.world .. "/" .. self._place.toy
	local room = self.Made.rooms[thing.room]
	if thing.item.top and size >= room.toy.needs then
		-- A bridge lies down along its longest side and reaches over the whole hole, its back level with the ground.
		local wide, high, long = Fit.size(name)
		local longest = math.max(wide, high, long)
		local scale = (room.wide + 10) / longest
		local turn, deep = CFrame.identity, high
		if longest == high then
			turn, deep = CFrame.Angles(math.pi / 2, 0, 0), long
		elseif longest == wide then
			turn = CFrame.Angles(0, math.pi / 2, 0)
		end
		thing.cframe = thing.home
			* CFrame.new(0, 0.4 - deep * scale / 2, 0)
			* turn
			* CFrame.new(0, -high * scale / 2, 0)
		self:_piece(thing, name, high * scale, math.huge)
	else
		thing.cframe = thing.home * CFrame.new(0, if thing.item.top then -studs else 0, 0)
		self:_piece(thing, name, studs, studs * 1.7)
	end
	thing.body:SetAttribute("Body", string.format("d_%d_%d_%d", self._slot, self.Made.floor, thing.room))
end

function Floor:_make(thing: any)
	local item = thing.item
	if item.shape == "piece" then
		self:_piece(thing, item.name, item.size, item.most)
	elseif item.shape == "toy" then
		self:Toy(thing, item.natural)
	else
		MAKE[item.shape](self, thing, item, self._place)
	end
	local Prefs = self._ctx.Prefs
	if self._now or Prefs and not Prefs.Motion() then -- reduced motion: it is there, nothing shoots up
		thing.up = 1
		thing.set(thing.cframe)
	else
		thing.to = thing.cframe
		thing.spin = (#self._rising % 5 - 2) * 0.12
		self:_lift(thing, 0)
		table.insert(self._rising, thing)
	end
end

function Floor:_lift(thing: any, share: number)
	thing.up = share
	local s = if share >= 1 then 1 else spring(share)
	local to = thing.to
	thing.set(
		to
			* CFrame.new(0, (s - 1) * DEEP, 0)
			* CFrame.Angles(0, (1 - s) * thing.spin * 6, (1 - s) * thing.spin)
	)
	thing.cframe = to
end

function Floor:Step(dt: number, seen: any)
	-- What comes up now: the nearest first.
	local here = VECTOR(seen.x, 0, seen.z)
	local reach = if self._now then math.huge else REACH[seen.size + 1]
	local most = if self._now then math.huge else AT_ONCE
	local made = 0
	for index = #self._waiting, 1, -1 do
		local thing = self._waiting[index]
		local away = thing.cframe.Position - here
		local wide = math.min(thing.item.wide, thing.item.long) / 2
		if math.sqrt(away.X * away.X + away.Z * away.Z) - wide <= reach then
			table.remove(self._waiting, index)
			self:_make(thing)
			made += 1
			if made >= most then
				break
			end
		end
	end
	for index = #self._rising, 1, -1 do
		local thing = self._rising[index]
		self:_lift(thing, math.min(1, thing.up + dt / RISE))
		if thing.up >= 1 then
			table.remove(self._rising, index)
		end
	end
end

function Floor:Ready(): boolean
	return #self._rising == 0
end

function Floor:Destroy()
	for _, thing in self._things do
		if thing.drop then
			thing.drop()
			thing.drop = nil
		end
	end
	table.clear(self._things)
	table.clear(self._waiting)
	table.clear(self._rising)
	table.clear(self._roles)
	self._bin:Destroy()
end

return Floor
