--[[
	Inside: one house of a ranch from within, only on this phone. Whoever walks up to its door and is a size smaller than the house
	is in: the shell goes, a lining stands in its place (floor, wallpaper, windows, daylight in the door), what is in the house is
	there, and the camera looks in over the near wall. Out through the door again, no button anywhere.

		local inside = Inside.new(ctx, yard)      an Extra of the yard
		inside:Look(slot | nil)                   the same without going in: while one builds
		inside.slot, inside.here                  which one is open; am I in it
		yard.open                                 the slot the yard shows the contents of
]]

local replicated = game:GetService("ReplicatedStorage")
local Config = require(replicated.Systems.Home.Config)
local Rooms = require(replicated.Systems.Home.Rooms)
local Stack = require(replicated.Systems.Home.Stack)
local Things = require(replicated.Systems.Home.Things)

local Nights = require(script.Parent.Nights)
local Portrait = require(script.Parent.Portrait)
local Prompt = require(script.Parent.Prompt)

local Inside = {}
Inside.__index = Inside

local LOOK = 0.1 -- seconds between two looks at the doors
local WAIT = 0.6 -- after coming out; and that very door opens again only for who has stepped away from it
local ROOM = { "roof", "trim", "floor", "comfort", "wall", "coat" } -- what every room is made of
local BARE = { "floor", "wall" } -- without these nobody goes in, however long it takes
local AHEAD = 60 -- studs from a house: its room is asked for
local PATIENT = 2.5 -- seconds before the door until it opens with floor and walls alone
local STEP = 0.32 -- seconds: the hop over the doorstep
local STANDS = 1.5 -- seconds outside the wall of an open room: she does not want in after all
local ASLEEP = 200 -- studs: so far away she has not walked out, a dream has taken her
local TILT = math.rad(-38)
local LAMP = Vector3.new(-4.4, 13.2, -5) -- in a room of twenty studs: aside, so that no window is behind it
local PAPER: { [string]: number } = { -- the wallpaper of each land
	toon = 0x9ED8FF,
	jelly = 0xBFF5D0,
	clay = 0xFFD0A8,
	plush = 0xFFC4DC,
	foil = 0xD9C8FF,
	painted = 0xC9E6FF,
	film = 0xE4DCCB,
	fluff = 0xFFF0F6,
	moon = 0xB9C2FF,
}

local COAT: { [string]: number } = { -- what it has on outside
	toon = 0xFFE9B8,
	jelly = 0x9CEBC4,
	clay = 0xE8A878,
	plush = 0xFFDCEB,
	foil = 0xE6D9FF,
	painted = 0xDCEBFA,
	film = 0xB8B0A2,
	fluff = 0xFFE3F0,
	moon = 0x9AA3E0,
	made_cake = 0xF4C77C,
	made_pumpkin = 0xF39A3C,
}

local ROOF: { [string]: number } = table.clone(Config.HUE) -- and its roof

-- The two that grew at work: sponge under pink icing, and the flesh of a pumpkin.
PAPER.made_cake, ROOF.made_cake = 0xFFE3A8, 0xFF9CC8
PAPER.made_pumpkin, ROOF.made_pumpkin = 0xFFC46B, 0xF08A2C

local function paint(list: { [string]: number }, thing: any): Color3
	return Color3.fromHex(string.format("%06x", list[thing.id] or list[thing.world] or list.toon))
end

function Inside.new(ctx: any, yard: any): any
	return setmetatable({
		ctx = ctx,
		yard = yard,
		look = 0,
		shut = 0,
		kit = {},
		walls = {},
		nooks = {},
		posts = {},
		touches = {},
		floors = {},
		ways = {},
		veiled = {},
	}, Inside)
end

-- ─── The shell ───────────────────────────────────────────────────────────────────────

-- Is it one of the things in this room, or on one of them?
function Inside:_within(slot: string): boolean
	local want = self.yard.want
	for _ = 1, 40 do
		local spot = want[slot]
		if not spot or not spot.on then
			return false
		elseif spot.on == self.slot then
			return (spot.at or "top") ~= "top"
		end
		slot = spot.on
	end
	return false
end

-- What stands on its roof, reaches through the walls from next door, or stands between them and the eye, is not seen from inside.
function Inside:_near(): { any }
	local yard, list = self.yard, {}
	local half = Stack.ROOMS[self.size + 1][1] / 2
	local under, below = {}, yard.want[self.slot]
	for _ = 1, 40 do -- what carries this house stays
		if not below or not below.on then
			break
		end
		under[below.on] = true
		below = yard.want[below.on]
	end
	for slot, piece in yard.pieces do
		local spot = yard.want[slot]
		if spot and slot ~= self.slot and not under[slot] and not piece.gone and not self:_within(slot) then
			local thing = Things.get(spot.recipe)
			local at = self.frame:PointToObjectSpace(piece.At.Position)
			local reach = half + (if thing then thing.radius * piece.Scale else 1)
			if math.abs(at.X) < reach and math.abs(at.Z) < reach then
				table.insert(list, piece)
			end
		end
	end
	return list
end

-- There or not, never half: its skin and its ink are one mesh, and what is half seen through shows the ink of its back, a black house.
local function veil(piece: any, on: boolean)
	for _, part in piece.order do
		for _, one in part.list or {} do
			one.part.LocalTransparencyModifier = if on then 1 else 0
			if on and one.cast == nil then
				one.cast = one.part.CastShadow
				one.part.CastShadow = false
			elseif not on and one.cast ~= nil then
				one.part.CastShadow, one.cast = one.cast, nil
			end
		end
	end
end

-- How much of a thing out of the Kit one sees. It goes back whole: the Kit hands the same meshes out again.
local function show(thing: any, seen: number)
	-- One mesh is a part itself, several are a model; they may have arrived only now.
	local parts = thing:GetDescendants()
	table.insert(parts, thing)
	for _, part in parts do
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = 1 - seen
		end
	end
end

-- A thing goes back to the Kit: whole, for the Kit hands the same meshes out again.
function Inside:Let(piece: any)
	if self.slot and (piece == self.piece or table.find(self.veiled, piece)) then
		veil(piece, false)
	end
end

-- Where a house stands, with all that carries it.
function Inside:_stands(slot: string?): string
	local words = {}
	for _ = 1, 40 do
		local spot = slot and self.yard.want[slot]
		if not spot then
			break
		end
		table.insert(
			words,
			string.format("%g %g %g %s", spot.x or 0, spot.z or 0, spot.turn or 0, tostring(spot.at))
		)
		slot = spot.on
	end
	return table.concat(words, " ")
end

function Inside:_frame(piece: any): CFrame
	return piece.At * CFrame.new(0, Stack.FLOOR, 0)
end

-- Over the windows, from the back wall on: a front looks to -z, so into the room.
function Inside:_hooks(): { CFrame }
	local room, list = Stack.ROOMS[self.size + 1], {}
	for index, turn in { 180, 90, 270 } do
		list[index] = self:_frame(self.piece)
			* CFrame.Angles(0, math.rad(turn), 0)
			* CFrame.new(0, room[2] * 0.85, room[1] * 0.483)
	end
	return list
end

-- The room is behind the front before the front goes: what it is made of is asked for as soon as she comes near, and whoever knocks
-- waits for it. `late`: she has waited long enough, floor and walls will do.
function Inside:_ready(recipe: string, late: boolean?): boolean
	local shape, names = Rooms.shape(recipe), {}
	for index, name in if late then BARE else ROOM do
		names[index] = "toon/home_" .. name .. "_" .. shape
	end
	return self.ctx.World.Kit:Expect(names, 20)
end

function Inside:_ahead(me: Vector3)
	local yard = self.yard
	local best, near = nil, AHEAD
	for slot, piece in yard.pieces do
		local spot = yard.want[slot]
		if spot.size >= 1 and Stack.hollow(spot.recipe) then
			local far = (piece.At.Position - me).Magnitude - piece.Size * piece.Scale
			if far < near then
				best, near = spot.recipe, far
			end
		end
	end
	if best then
		self:_ready(best)
	end
end

function Inside:_open(slot: string, piece: any)
	local ctx, yard = self.ctx, self.yard
	local spot = yard.want[slot]
	local thing = Things.get(spot.recipe) :: any
	self.slot, self.size, self.piece, self.frame = slot, spot.size, piece, self:_frame(piece)
	yard.open = slot
	yard.look = 0
	self.stood = self:_stands(slot)
	local frame, scale = self:_frame(piece), Stack.ROOMS[spot.size + 1][1] / Stack.ROOMS[3][1]
	local shape = Rooms.shape(spot.recipe)
	self.kit = {
		ctx.World.Kit:Put("toon/home_roof_" .. shape, frame, {
			parent = yard.folder,
			scale = scale,
			shadow = false,
			colour = paint(ROOF, thing),
		}),
		ctx.World.Kit:Put(
			"toon/home_trim_" .. shape,
			frame,
			{ parent = yard.folder, scale = scale, shadow = false }
		),
		ctx.World.Kit:Put("toon/home_floor_" .. shape, frame, { parent = yard.folder, scale = scale }),
		ctx.World.Kit:Put(
			"toon/home_comfort_" .. shape,
			frame,
			{ parent = yard.folder, scale = scale, shadow = false }
		),
	}
	self.walls = {}
	for _, turn in Rooms.walls(shape) do
		local at = frame * CFrame.Angles(0, math.rad(turn), 0)
		local wall: any = { turn = turn, seen = 1, things = {}, hung = {} }
		for index, name in { "toon/home_wall_", "toon/home_coat_" } do
			wall.things[index] = ctx.World.Kit:Put(name .. shape, at, {
				parent = yard.folder,
				scale = scale,
				shadow = false,
				colour = paint(if index == 1 then PAPER else COAT, thing),
			})
		end
		table.insert(self.walls, wall)
	end
	if yard.own then
		self.nights = Nights(ctx, yard.folder, self:_hooks(), scale)
	end
	if thing.id == "made_cake" then
		table.insert(
			self.kit,
			ctx.World.Kit:Put("toon/home_stairs_eaten", frame, { parent = yard.folder, scale = scale })
		)
	end
	local lamp = Instance.new("Part")
	lamp.Name = "HomeRoomLamp"
	lamp.Shape = Enum.PartType.Ball
	lamp.Size = Vector3.one * 1.6 * scale
	lamp.CFrame = frame * CFrame.new(LAMP * scale)
	lamp.Material, lamp.Color = Enum.Material.Neon, Color3.fromRGB(255, 226, 160)
	lamp.Anchored, lamp.CanCollide, lamp.CanQuery, lamp.CanTouch, lamp.CastShadow =
		true, false, false, false, false
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = lamp.Color, 22 * scale, 0.8
	light.Shadows = false
	light.Parent = lamp
	lamp.Parent = yard.folder
	self.lamp = lamp
	self:_furnish({})
	self:_cut(math.huge)
	veil(piece, true)
	self.veiled = self:_near()
	for _, one in self.veiled do
		veil(one, true)
	end
	local Land = ctx:Get("Land")
	if Land and Land.Roof then -- no grass through the floor, no rain in the room
		local at, room = frame.Position, Stack.ROOMS[spot.size + 1]
		self.roof = "home_" .. (yard.user or 0)
		Land:Roof(self.roof, { x = at.X, z = at.Z, r = room[1] / 2, low = at.Y - 1, high = at.Y + room[2] })
	end
	piece:Burst("dust", Vector3.new(0, 0.4, 0), { size = piece.Size / 3 }) -- the walls go in a puff
	ctx.Stage.Sound:Play("whoosh", { pitch = 0.8, volume = 0.5, at = frame.Position })
end

-- A stove, a bed, flowers and pictures; `ways` are the passages of this room (_passages).
function Inside:_furnish(ways: { any })
	local ctx, yard = self.ctx, self.yard
	local scale = Stack.ROOMS[self.size + 1][1] / Stack.ROOMS[3][1]
	local roads = {}
	for index, way in ways do
		local to = self.frame:PointToObjectSpace(way.to)
		local long = math.sqrt(to.X ^ 2 + to.Z ^ 2)
		roads[index] = { u = to.X / long, v = to.Z / long, wide = way.wide / scale }
	end
	local list, names = Rooms.furnish(yard.want, self.slot, self.nights ~= nil, roads), {}
	for index, nook in list do
		names[index] = nook.recipe .. (nook.wall or nook.n) -- the same ones: they stay
	end
	local sign = table.concat(names, " ")
	self.roads = ways
	if sign == self.sign then
		return
	end
	self:_strip()
	self.sign = sign
	for _, nook in list do
		local at = CFrame.new(nook.frame.Position * scale) * nook.frame.Rotation
		local thing = ctx.World.Kit:Put(
			nook.recipe,
			self.frame * at,
			{ parent = yard.folder, scale = scale, shadow = false }
		)
		table.insert(self.nooks, { thing = thing, at = at })
		for _, wall in self.walls do
			if wall.turn == nook.wall then
				table.insert(wall.hung, thing)
			end
		end
		if nook.recipe == "toon/home_hearth" then -- warm light out of his belly
			local belly = at * CFrame.new(Vector3.new(0, 2, 2.6) * scale)
			local warm = Instance.new("Part")
			warm.Name, warm.Transparency, warm.Size = "HomeHearth", 1, Vector3.one * 0.2
			warm.Anchored, warm.CanCollide, warm.CanQuery, warm.CanTouch = true, false, false, false
			warm.CFrame = self.frame * belly
			local light = Instance.new("PointLight")
			light.Color, light.Range, light.Brightness = Color3.fromRGB(255, 150, 70), 11 * scale, 1.4
			light.Shadows, light.Parent = false, warm
			warm.Parent = yard.folder
			table.insert(self.nooks, {
				thing = warm,
				at = belly,
				stop = function()
					warm:Destroy()
				end,
			})
		end
		if nook.n then
			table.insert(self.posts, { u = at.X, v = at.Z, r = nook.r * scale })
		end
		if nook.picture and yard.own then
			local board, stop = Portrait(ctx, yard.folder, scale)
			if board then
				board.CFrame = self.frame * at * CFrame.new(0, 0, 0.2 * scale)
				table.insert(
					self.nooks,
					{ thing = board, at = at * CFrame.new(0, 0, 0.2 * scale), stop = stop }
				)
				for _, wall in self.walls do
					if wall.turn == nook.wall then
						wall.board = board
					end
				end
			end
		end
	end
end

function Inside:_strip()
	for _, nook in self.nooks do
		if nook.stop then
			nook.stop()
		else
			show(nook.thing, 1)
			self.ctx.World.Kit:Drop(nook.thing)
		end
	end
	for _, wall in self.walls do
		table.clear(wall.hung)
		wall.board = nil
	end
	table.clear(self.nooks)
	table.clear(self.posts)
	self.sign = nil
end

-- By day the sun lies on the floor, by night the stove and the lamp are what one sees by.
function Inside:_sun()
	local Land = self.ctx:Get("Land")
	local hour = if Land and Land.Hour then Land:Hour() else 12
	local day = hour > 7 and hour < 18.5 and not (Land and Land.Dark and Land:Dark() > 0.3) -- nor in the rain
	if day == (self.sun ~= nil) then
		return
	elseif self.sun then
		self.ctx.World.Kit:Drop(self.sun)
		self.sun = nil
		return
	end
	self.sun = self.ctx.World.Kit:Put(
		"toon/home_sun_" .. Rooms.shape(self.yard.want[self.slot].recipe),
		self.frame,
		{
			parent = self.yard.folder,
			scale = Stack.ROOMS[self.size + 1][1] / Stack.ROOMS[3][1],
			shadow = false,
		}
	)
end

-- The walls between the eye and the room are gone, the others stand: as with a doll's house one walks around.
function Inside:_cut(dt: number)
	local eye, half = workspace.CurrentCamera.CFrame.Position, Stack.ROOMS[self.size + 1][1] / 2
	for _, wall in self.walls do
		local want = if Rooms.before(self.frame, wall.turn, half, eye) then 0 else 1
		wall.seen += math.clamp(want - wall.seen, -dt * 6, dt * 6)
		for _, list in { wall.things, wall.hung } do
			for _, thing in list do
				show(thing, wall.seen)
			end
		end
		if wall.board then
			wall.board.Face.Enabled = wall.seen > 0.5
		end
	end
end

function Inside:_close()
	local piece = self.piece
	if not self.slot then
		return
	end
	for _, one in self.kit do
		self.ctx.World.Kit:Drop(one)
	end
	for _, stop in self.touches do
		stop()
	end
	table.clear(self.touches)
	self:_strip()
	if self.sun then
		self.ctx.World.Kit:Drop(self.sun)
		self.sun = nil
	end
	if self.nights then
		self.nights()
		self.nights = nil
	end
	for _, wall in self.walls do
		for _, one in wall.things do
			show(one, 1)
			self.ctx.World.Kit:Drop(one)
		end
	end
	self.walls = {}
	for _, floor in self.floors do
		floor:Destroy()
	end
	table.clear(self.floors)
	self.lamp:Destroy()
	for _, one in self.veiled do
		if not one.gone then
			veil(one, false)
		end
	end
	if self.roof then
		self.ctx:Get("Land"):Roof(self.roof, nil)
		self.roof = nil
	end
	if not piece.gone then
		veil(piece, false)
		piece:Kick("all", "fat", 0.12)
	end
	self.kit, self.slot, self.piece, self.yard.open = {}, nil, nil, nil
	for slot in table.clone(self.yard.pieces) do
		local spot = self.yard.want[slot]
		if spot and spot.on and self.yard:_hidden(spot) and not self.yard.pieces[slot].held then
			self.yard:_drop(slot)
		end
	end
end

-- ─── In and out ──────────────────────────────────────────────────────────────────────

-- Through whose door do I walk? Whoever only stands before a house wants to look at it.
function Inside:_door(at: Vector3, before: Vector3): (string?, any)
	local yard = self.yard
	local tall, size = yard:_tall()
	for slot, piece in yard.pieces do
		local spot = yard.want[slot]
		if
			spot.size >= 1
			and size <= Rooms.guest(spot.size)
			and Stack.hollow(spot.recipe)
			and not piece.growing
			and not piece.held
		then
			local thing = Things.get(spot.recipe) :: any
			local own = piece.At:PointToObjectSpace(at)
			local rim = thing.radius * piece.Scale + tall * 0.6 + 1
			if
				own.Z > 0
				and piece.At:PointToObjectSpace(before).Z > own.Z + 0.05
				and math.abs(own.X) < math.max(2, rim * 0.3)
				and own.Z < rim
				and own.Y > -1
				and own.Y < tall + 4
			then
				return slot, piece
			end
		end
	end
	return nil, nil
end

-- It has heard her and she is still there: whoever pushes on meanwhile slides along the round front, and still means the door.
function Inside:_still(knock: any, at: Vector3): boolean
	local spot, piece = self.yard.want[knock.slot], knock.piece
	if piece.gone or not spot then
		return false
	end
	local own = piece.At:PointToObjectSpace(at)
	return own.Z > 0 and own.Y > -2 and math.sqrt(own.X ^ 2 + own.Z ^ 2) < knock.rim + 2.5
end

-- Over the doorstep in one hop, wherever along the front she stands: then she is in, and no longer half before an open room.
function Inside:_hop()
	local yard, piece, frame = self.yard, self.piece, self.frame
	local half, me = Stack.ROOMS[self.size + 1][1] / 2, yard.me()
	local own = me and frame:PointToObjectSpace(me)
	if not own or own.Z < half * 0.9 then
		return
	end
	local side = math.clamp(own.X, -half * 0.2, half * 0.2)
	local to = CFrame.lookAt((frame * CFrame.new(side, 0, half * 0.55)).Position, frame.Position)
	local guest = yard.player
	guest.piece, guest.tall = piece, (yard:_tall())
	guest:Ride(
		function()
			return CFrame.new(piece:In(to.Position)) * to.Rotation
		end,
		STEP,
		{
			act = "run",
			fits = true,
			soft = true,
			done = function()
				local now = yard.me()
				if now and self.here and self.piece == piece and not Rooms.left(frame, self.size, now) then
					self.deep = true
				end
			end,
		}
	)
end

-- Where one can walk on to from here: an arch in the wall and a floor to the next house.
function Inside:_passages()
	local yard, frame = self.yard, self.frame
	local half = Stack.ROOMS[self.size + 1][1] / 2
	local _, me = yard:_tall()
	self.ways = {}
	for _, seam in Rooms.seams(yard.want) do
		local slot = if seam.a == self.slot then seam.b elseif seam.b == self.slot then seam.a else nil
		local piece = slot and yard.pieces[slot]
		if piece and seam.way ~= "above" and me <= Rooms.guest(yard.want[slot].size) then
			local other = Stack.ROOMS[yard.want[slot].size + 1][1] / 2
			local thing = Things.get(yard.want[slot].recipe) :: any
			local to = self:_frame(piece).Position
			local wide = math.min(half, other) * 0.4
			local way = (to - frame.Position) * Vector3.new(1, 0, 1)
			local look = CFrame.lookAt(frame.Position, frame.Position + way)
			local long = way.Magnitude - half - other
			table.insert(self.ways, { slot = slot, to = to, wide = wide, shell = thing.radius * piece.Scale })
			table.insert(
				self.kit,
				self.ctx.World.Kit:Put(
					"toon/home_arch",
					look * CFrame.new(0, 0, -half * 0.97),
					{ parent = yard.folder, scale = wide / 2 }
				)
			)
			local floor = Instance.new("Part")
			floor.Name = "HomePassage"
			floor.Size = Vector3.new(wide * 2, 0.3, math.max(1, long + 2))
			floor.CFrame = CFrame.lookAt(frame.Position + way.Unit * half, to - way.Unit * other)
				* CFrame.new(0, -0.17, -long / 2)
			floor.Color, floor.Material = Color3.fromRGB(217, 160, 102), Enum.Material.SmoothPlastic
			floor.Anchored, floor.CanCollide, floor.CanQuery, floor.CanTouch = true, false, false, false
			floor.Parent = yard.folder
			table.insert(self.floors, floor)
		end
	end
end

function Inside:_walls()
	local yard, slot = self.yard, self.slot
	local Mount = self.ctx:Get("Mount")
	if not Mount or not Mount.World then
		return
	end
	local lead = "home" .. (yard.user or 0)
	local shape = Rooms.shape(yard.want[slot].recipe)
	Mount:World(Rooms.world(self.frame, shape, self.size, Mount:Solids(), function(thing)
		local key = type(thing) == "table" and type(thing.id) == "string" and thing.id or ""
		local spot = string.sub(key, 1, #lead) == lead and yard.want[string.sub(key, #lead + 1)]
		return spot and spot.on == slot and spot.at ~= "top"
	end, self.ways, self.posts))
end

-- From this room into that one, without a door between.
function Inside:_go(slot: string, piece: any)
	local middle = self.middle
	self:_close()
	self:_open(slot, piece)
	self.deep, self.middle = true, middle
	self:_passages()
	self:_furnish(self.ways)
	self:_poles()
	self:_walls()
end

-- To the room above and to the one below.
function Inside:_poles()
	local ctx, yard = self.ctx, self.yard
	local above, below = Rooms.poles(yard.want, self.slot, select(2, yard:_tall()))
	for index, slot in { above or false, below or false } do
		local piece = slot and yard.pieces[slot]
		if piece then
			local scale = Stack.ROOMS[self.size + 1][1] / Stack.ROOMS[3][1]
			local at = self.frame * CFrame.new((if index == 1 then Rooms.POLE else Rooms.HATCH) * scale)
			table.insert(
				self.kit,
				ctx.World.Kit:Put(
					if index == 1 then "toon/home_pole" else "toon/home_hatch",
					at,
					{ parent = yard.folder, scale = scale, shadow = false }
				)
			)
			table.insert(
				self.touches,
				Prompt(ctx, {
					At = function()
						return at.Position + Vector3.new(0, 2.5 * scale, 0)
					end,
					Size = 3 * scale,
					Near = 9 * scale,
					Far = 40 * scale,
					Icon = "tower",
					Name = "HomePole" .. slot,
					On = function()
						return self.here and not yard.player.ride
					end,
					Do = function()
						self:Climb(slot, index == 1)
					end,
				})
			)
		end
	end
end

-- Hand over hand up, whee down; in the hole one room shuts and the other opens.
function Inside:Climb(slot: string, up: boolean)
	local ctx, yard = self.ctx, self.yard
	local piece, other = self.piece, yard.pieces[slot]
	if not self.here or not other or not yard.want[slot] then
		return
	end
	local function hold(frame: CFrame, size: number, spot: Vector3): Vector3
		return frame * (spot * Stack.ROOMS[size + 1][1] / Stack.ROOMS[3][1])
	end
	local next, size = self:_frame(other), yard.want[slot].size
	local from = hold(self.frame, self.size, if up then Rooms.POLE else Rooms.HATCH)
	local to = hold(next, size, if up then Rooms.HATCH else Rooms.POLE)
	local off = to:Lerp(next.Position, 0.45)
	local face = CFrame.lookAt(Vector3.zero, (self.frame.Position - from) * Vector3.new(1, 0, 1)).Rotation
	local guest, gone = yard.player, false
	guest.piece, guest.tall = piece, (yard:_tall())
	guest:Free()
	guest:Ride(
		function(share)
			if share > 0.55 and not gone and self.here and self.piece == piece and not other.gone then
				gone = true
				self:_go(slot, other)
			end
			return CFrame.new(piece:In(from:Lerp(to, if up then share else share * share))) * face
		end,
		math.clamp(math.abs(to.Y - from.Y) / (if up then 26 else 44), 0.6, 4),
		{
			act = "stand",
			fits = true,
			out = piece:In(off),
			done = function()
				ctx.Stage.Sound:Play("land", { pitch = 1.2 })
			end,
		}
	)
	if guest.ride then
		ctx.Stage.Sound:Play(if up then "whoosh" else "launch", { pitch = 1.2, volume = 0.6 })
		ctx.Stage.Buzz("medium")
	end
end

-- More in the next house than in this one: that one opens, this one shuts.
function Inside:_onward(me: Vector3)
	local yard = self.yard
	local function share(at: Vector3, shell: number): number
		return ((me - at) * Vector3.new(1, 0, 1)).Magnitude / shell
	end
	local thing = Things.get(yard.want[self.slot].recipe) :: any
	local mine = share(self.frame.Position, thing.radius * self.piece.Scale)
	for _, way in self.ways do
		local piece = yard.pieces[way.slot]
		if piece and share(way.to, way.shell) < mine - 0.12 then
			self:_go(way.slot, piece)
			return
		end
	end
end

function Inside:_enter(slot: string, piece: any)
	local ctx, yard = self.ctx, self.yard
	local Mount = ctx:Get("Mount")
	self:_open(slot, piece)
	self.here = true
	yard.player:Free()
	self.step, self.deep, self.since = self.frame:PointToObjectSpace(yard.me()).Z, false, yard.clock
	self.middle = self.frame.Position
	self:_passages()
	self:_furnish(self.ways)
	self:_poles()
	self:_walls()
	self:_hop()
	local eye = Mount and Mount.Eye and Mount:Eye()
	local yaw = select(2, self.frame:ToOrientation())
	self.camera = ctx.Stage.Camera:Take({
		name = "Home.Inside",
		priority = 9,
		blend = 0.45,
		subject = function()
			local tall = yard:_tall()
			return (yard.me() or self.frame.Position) + Vector3.new(0, tall * 0.5, 0),
				tall,
				Mount and Mount:Body()
		end,
		through = function()
			return true -- the walls before the picture sink by themselves
		end,
		step = function()
			local frame, wide = self.frame, Stack.ROOMS[self.size + 1][1]
			local me = yard.me() or frame.Position
			local turn = CFrame.fromOrientation(TILT, if eye then eye.yaw else yaw, 0)
			local target = self.middle:Lerp(me, 0.4) + Vector3.new(0, wide * 0.14, 0)
			return CFrame.lookAt(target - turn.LookVector * wide * 1.35, target), 55
		end,
	})
end

-- The doorstep lies before the room: one is out again when one has been in, or turned round on the step.
function Inside:_out(me: Vector3): boolean
	if self.deep then
		for _, way in self.ways do -- on the way to the next house is not out, also when that lies before the door
			local to = (way.to - self.frame.Position) * Vector3.new(1, 0, 1)
			local at = (me - self.frame.Position) * Vector3.new(1, 0, 1)
			local along = at:Dot(to.Unit)
			if along > 0 and along < to.Magnitude and (at - to.Unit * along).Magnitude < way.wide + 0.5 then
				return false
			end
		end
		return Rooms.left(self.frame, self.size, me)
	end
	local z = self.frame:PointToObjectSpace(me).Z
	self.deep = z < Stack.ROOMS[self.size + 1][1] / 2
	return z > self.step + 1.2 or not self.deep and self.yard.clock > self.since + STANDS
end

function Inside:_leave()
	if self.here then
		local me, Mount = self.yard.me(), self.ctx:Get("Mount")
		local dreams = not me and Mount ~= nil and Mount:Busy() == "dream" -- as long as that holds her she is nowhere at home
		if dreams or me and (me - self.frame.Position).Magnitude > ASLEEP then
			self.away = { slot = self.slot, size = self.size, till = nil }
		end
		self.here = false
		self.shut = self.yard.clock + WAIT
		self.left = self.slot
		self.camera:Release(0.5)
		self.camera = nil
		if Mount and Mount.World then
			Mount:World(nil)
		end
	end
	self:_close()
end

-- She fell asleep in this room and wakes in it: the walls are there again, no door in between. -> is it still about that?
function Inside:_wakes(me: Vector3): boolean
	local yard, away = self.yard, self.away
	local spot, piece = yard.want[away.slot], yard.pieces[away.slot]
	if not spot or spot.size ~= away.size then
		self.away = nil
		return false
	elseif yard:Far(me) > ASLEEP then
		return true -- dreams on
	elseif not piece then
		return true -- the ranch comes back piece by piece
	end
	local at, half = self:_frame(piece):PointToObjectSpace(me), Stack.ROOMS[away.size + 1][1] / 2
	if math.abs(at.X) > half + 0.8 or math.abs(at.Z) > half + 0.8 then
		self.away = nil -- she woke somewhere else
		return false
	end
	away.till = away.till or yard.clock + PATIENT
	if self:_ready(spot.recipe, yard.clock > away.till) then
		self.away = nil
		self:_enter(away.slot, piece)
		self.deep = true
	end
	return true
end

function Inside:Look(slot: string?)
	if self.here or slot == self.slot then
		return
	end
	self:_close()
	local piece = slot and self.yard.pieces[slot]
	if piece and self.yard.want[slot].size >= 1 and Stack.hollow(self.yard.want[slot].recipe) then
		self:_open(slot, piece)
	end
end

function Inside:Step(dt: number)
	local yard = self.yard
	if self.slot then
		local spot = yard.want[self.slot]
		if self.piece.gone or not spot or spot.size ~= self.size then
			self:_leave() -- it was put away, or grew, or shrank with me in it: out one pops
			return
		end
		veil(self.piece, true) -- its meshes may have arrived only now
		for _, one in self.veiled do
			if not one.gone then
				veil(one, true)
			end
		end
		self:_cut(dt)
		self.look -= dt
		if self.look <= 0 then
			self.look = LOOK
			if self.here and not yard.walks and self:_stands(self.slot) ~= self.stood then
				self:_leave() -- somebody has moved the house: she stands on the lawn where it was
				return
			end
			self:_furnish(self.roads or {})
			self:_sun()
		end
		if self.here then
			local me = yard.me()
			self.middle = self.middle:Lerp(self.frame.Position, 1 - math.exp(-7 * dt)) -- the picture follows to the next room
			if yard.player.ride or not me and yard.posing() then
				return -- on the pole between two rooms, or behind the camera
			end
			if not me or select(2, yard:_tall()) > Rooms.guest(self.size) or self:_out(me) then
				self:_leave()
			else
				self:_onward(me)
			end
		else
			for _, one in self.kit do
				one:PivotTo(self:_frame(self.piece))
			end
			if self.nights then
				self.nights(self:_hooks())
			end
			for _, wall in self.walls do
				local at = self:_frame(self.piece) * CFrame.Angles(0, math.rad(wall.turn), 0)
				for _, one in wall.things do
					one:PivotTo(at)
				end
			end
			local at = self:_frame(self.piece)
			for _, nook in self.nooks do
				nook.thing:PivotTo(at * nook.at)
			end
			if self.sun then
				self.sun:PivotTo(at)
			end
			self.lamp.CFrame = at * CFrame.new(LAMP * Stack.ROOMS[self.size + 1][1] / Stack.ROOMS[3][1])
		end
		return
	end
	self.look -= dt
	if self.look > 0 or yard.quiet or yard.walks or yard.clock < self.shut then
		return
	end
	self.look = LOOK
	local me = yard.me()
	if me and self.away and self:_wakes(me) then
		return
	end
	if me and not yard.player.ride then
		self:_ahead(me)
		local slot, piece = self:_door(me, self.past or me)
		self.past = me
		local knock = self.knock
		if not slot and knock and self:_still(knock, me) then
			slot, piece = knock.slot, knock.piece
		end
		if slot ~= self.left then
			self.left = nil
		end
		if not slot or slot == self.left then
			self.knock = nil
		else
			if not knock or knock.piece ~= piece then
				local thing = Things.get(yard.want[slot].recipe) :: any
				knock = {
					slot = slot,
					piece = piece,
					till = yard.clock + PATIENT,
					rim = thing.radius * piece.Scale + yard:_tall() * 0.6 + 1,
				}
				self.knock = knock
				if not self:_ready(yard.want[slot].recipe) then
					piece:Kick("all", "fat", 0.1) -- it has heard her
				end
			end
			if self:_ready(yard.want[slot].recipe, yard.clock > knock.till) then
				self.knock = nil
				self:_enter(slot, piece)
			end
		end
	end
end

-- He gets up, or lies down: out of the house one comes, to see it.
function Inside:Moved(begins: boolean)
	if begins and self.here then
		self:_leave()
	end
end

function Inside:Destroy()
	self:_leave()
end

return Inside
