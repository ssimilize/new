--[[
	Place: the ranch itself: its edge of stones and flowers, the gate, the eye of the giant it lies on, the village under the
	doorstep, and its lights at night. A home step is no menu: the eye opens and looks, one touches it, the ground heaves and the
	edge runs outward. An Extra of the yard (World/Yard).

		local place = Place.new(ctx, yard)
		place:Grow() -> ok, why           what the offer at the eye does
		place:Rise()                      the one underneath stirs for the first time: everything on him hops
		place:Lights(lines)               the lights of these families come flying out of their land
		place:Look(seconds)               the eye opens for so long (the first evening, somebody comes home)
		place:Peek(seconds)               the same for something small: not before its night in the story
		place.step                        the step that is shown
]]

local replicated = game:GetService("ReplicatedStorage")
local Lands = require(replicated.Content.Lands)
local Lines = require(replicated.Content.Lines)
local Piece = require(replicated.Systems.Decor.World.Piece)
local Config = require(replicated.Systems.Home.Config)
local Kinds = require(replicated.Systems.Home.Kinds)
local Stack = require(replicated.Systems.Home.Stack)
local Rules = require(replicated.Systems.Home.Rules)

local Place = {}
Place.__index = Place

local V = Vector3.new
local MADE = 40 -- studs: for this edge the ring was made
local FULL = 260 -- studs: so far edge, gate and village are seen
local EVENING, MORNING = 18.6, 5.8
local DARK = 0.3
local LAMPS = 24 -- at most on one ranch
local STAR = 0.009 -- a light is never smaller than this share of the way to it
local WARM, HEART = Color3.fromRGB(255, 200, 92), Color3.fromRGB(255, 96, 128)
local SHINE: { [string]: Color3 } = { -- the bell flowers, in the colours of their lands
	toon = Color3.fromRGB(255, 211, 63),
	jelly = Color3.fromRGB(255, 122, 198),
	clay = Color3.fromRGB(255, 150, 80),
	plush = Color3.fromRGB(190, 150, 255),
	foil = Color3.fromRGB(110, 170, 255),
	painted = Color3.fromRGB(255, 170, 60),
	film = Color3.fromRGB(246, 231, 193),
	fluff = Color3.fromRGB(191, 230, 255),
	moon = Color3.fromRGB(255, 241, 168),
}
local LOOK = 0.5
local TENANTS = 7 -- in the village, one for each small house
local SMALL = 1.1 -- studs: so high is a tenant

local function brow(edge: number): any
	return { x = -11, z = edge + 6, turn = 0 }
end

local function row(id: string, size: number, parts: { any }): any
	return { id = id, world = "toon", size = size, parts = parts }
end

-- selene: allow(mixed_table)
local RIM = row("home_rim", 4, { { "body", 0, 0, 0, recipe = "toon/home_rim" } })
-- selene: allow(mixed_table)
local GATE = row("home_gate", 7, { { "body", 0, 0, 0, recipe = "toon/home_gate" } })
-- selene: allow(mixed_table)
local TOWN = row("home_village", 4, { { "body", 0, 0, 0, recipe = "toon/home_village" } })
local GIANT = row("home_eye", 4, {
	-- selene: allow(mixed_table)
	{ "body", 0, 0, 0, recipe = "toon/home_eye" },
	-- selene: allow(mixed_table)
	{ "lid", 0, 2, 2.1, recipe = "toon/home_eye_lid" },
	-- selene: allow(mixed_table)
	{ "collar", 0, 0, 0, recipe = "toon/home_collar" },
})

local TOUCH = {
	gate = {
		touch = function(p)
			p:Kick("body", "roll", 2)
			p:Burst("petals", V(0, 11, 0), { size = 2 })
			p:Sound("rustle", 1, 0.6)
		end,
	},
	town = {
		touch = function(p)
			-- Somebody walks over their sky: lights, whispering, one sneezes.
			p:Kick("body", "up", 0.15)
			p:Burst("sparkle", V(0, 1.6, 1.4), { size = 0.7 })
			p:Sound(if p.clock % 2 < 1 then "giggle" else "sneeze", 1.9, 0.35)
		end,
	},
	eye = {
		touch = function(p)
			p:Kick("body", "fat", 0.08)
			p:Sound("purr", 0.5, 0.7)
			if p.State.secret then
				p:Burst("zzz", V(0, 1.6, 1.4), { size = 1 }) -- it sleeps on: what is under the lid comes later
			else
				p.State.open = p.clock + 6
			end
		end,
	},
}

function Place.new(ctx: any, yard: any): any
	return setmetatable({
		ctx = ctx,
		yard = yard,
		pieces = {},
		spots = {}, -- where they stand, in the frame of the ranch
		lamps = {},
		tenants = {},
		beads = {},
		clock = 0,
		look = 0,
		step = nil,
		smoke = 0,
	}, Place)
end

-- Eight lamps on his collar: as many burn as the home has lights. With all of them he gets up at the next Hill that does.
function Place:_collar()
	local eye = self.pieces.eye
	if not eye then
		for _, bead in self.beads do
			bead:Destroy()
		end
		table.clear(self.beads)
		return
	end
	local most = Config.GIANT.lights
	local lit = if self.yard.own then self.ctx.Store:Get("session.Home.lights") or 0 else 2 * self:_step() + 1 -- of a neighbour one knows no more than that
	for index = 1, most do
		local bead = self.beads[index]
		if not bead then
			bead = Instance.new("Part")
			bead.Name, bead.Shape = "HomeCollarLamp", Enum.PartType.Ball
			bead.Size = V(1, 1, 1)
			bead.Anchored, bead.CanCollide, bead.CanQuery, bead.CanTouch, bead.CastShadow =
				true, false, false, false, false
			bead.Parent = self.yard.folder
			self.beads[index] = bead
		end
		local on = index <= lit
		bead.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
		bead.Color = if on then Color3.fromRGB(255, 226, 160) else Color3.fromRGB(74, 66, 92)
		bead.CFrame = eye.At * CFrame.new(Rules.lamp(index, most))
	end
end

function Place:_step(): number
	local ctx, yard = self.ctx, self.yard
	if yard.own then
		return ctx.Store:Get("profile.Home.step") or 1
	end
	local site = ctx.Store:Get("global.Home.sites." .. yard.site.id)
	return site and site.step or 1
end

function Place:_build()
	local yard, edge = self.yard, Config.STEPS[self:_step()].edge
	self.step = self:_step()
	local gate = Config.GATE
	local function put(name: string, what: any, spot: any, scale: number?)
		self.spots[name] = spot
		self.pieces[name] =
			Piece.new(yard, what.id, yard:Frame(spot), { row = what, act = TOUCH[name] or {}, scale = scale })
	end
	put("rim", RIM, { x = 0, z = 0, turn = 0 }, edge / MADE)
	put("gate", GATE, { x = gate.x, z = gate.z + 3, turn = 0 })
	put("town", TOWN, { x = Config.TOWN.x, z = Config.TOWN.z, turn = 0 })
	if yard.walks then
		self.spots.eye = brow(edge) -- on his feet he has a head of his own (walk)
	else
		put("eye", GIANT, brow(edge))
		self.pieces.eye.State.shut = 1
	end
end

function Place:_clear()
	for name, piece in self.pieces do
		piece:Destroy()
		self.pieces[name] = nil
	end
	self.inside = {}
	self:_tenants(nil)
	self:_collar()
end

-- On her first evening nobody knows yet what lies there: until the eye has had its night (story), it opens for nothing small.
function Place:_secret(): boolean
	local store = self.ctx.Store
	local story = store:Get("profile.Story")
	return self.yard.own and story ~= nil and not (story.seen or {}).eye and self:_step() == 1
end

function Place:Peek(seconds: number)
	if not self:_secret() then
		self:Look(seconds)
	end
end

function Place:Look(seconds: number)
	local eye = self.pieces.eye
	if eye then
		eye.State.open = eye.clock + seconds
	end
end

-- ─── A step ──────────────────────────────────────────────────────────────────────────

function Place:_heave(step: number)
	local ctx, rim, plot = self.ctx, self.pieces.rim, self.yard.plot
	local edge = Config.STEPS[step].edge
	self.step = step
	if not rim then
		return
	end
	rim:Resize(edge / MADE)
	self.spots.eye = brow(edge)
	if self.pieces.eye then
		self.pieces.eye:Move(self.yard:Frame(self.spots.eye))
	end
	local at = rim.At.Position
	ctx.Stage.Ground:Jolt(at, 1)
	ctx.Stage.Camera:Shake(0.35, at)
	ctx.Stage.Sound:Play("size", { body = 3, was = 2, at = at })
	for i = 0, 11 do
		rim:After(i * 0.03, function()
			local a = i / 12 * 2 * math.pi
			local way = plot:VectorToWorldSpace(V(math.cos(a) * edge, 0.5, math.sin(a) * edge))
			ctx.Stage.Fx:Burst(if i % 2 == 0 then "dust" else "petals", at + way, { size = 3 })
		end)
	end
	self:Look(9)
end

function Place:_can(): boolean
	local store = self.ctx.Store
	local step = self:_step()
	if not Config.STEPS[step + 1] or store:Get("session.Home.held") then
		return false
	end
	local stuffs = {}
	for _, land in Lands.List do
		stuffs[land.stuff] = store:Get("profile.Bag.stuff." .. land.stuff) or 0
	end
	local cost = Rules.cost(step + 1, stuffs, store:Get("session.Home.stones"))
	return cost ~= nil and (store:Get("profile.Bag.star.all") or 0) >= cost.stars
end

-- He gives one of his lights: it rises from beside his eye and goes to her.
function Place:_gift(from: Vector3)
	local ctx, yard = self.ctx, self.yard
	self:Look(12)
	ctx.Stage.Fx:Burst("stars", from + V(0, 4, 0), { size = 3 })
	ctx.Stage.Fx:Fly({
		from = from + V(0, 5, 0),
		to = function()
			return (yard.me() or from) + V(0, 2, 0)
		end,
		count = 1,
		kind = "star",
		size = 64,
		seconds = 1.2,
		done = function()
			ctx.Stage.Sound:Play("light.pour", { count = 5, over = 0.1 })
			ctx.Stage.Buzz("heavy")
			local me = yard.me()
			if me then
				ctx.Stage.Fx:Burst("sparkle", me + V(0, 3, 0), { size = 2.5 })
			end
		end,
	})
end

-- The first time he wants to get up: the eye wide open, a breath, and a wave from the eye over all that stands on him. What follows
-- (up he gets, and off) is played by walk.
function Place:Rise()
	local ctx, yard, eye = self.ctx, self.yard, self.pieces.eye
	if not eye then
		return
	end
	local from = eye.At.Position
	self:Look(16)
	eye:Kick("body", "fat", 0.16)
	ctx.Stage.Sound:Play("giant.look", { at = from })
	yard.later(1.4, function()
		ctx.Stage.Ground:Jolt(from, 1)
		ctx.Stage.Camera:Shake(0.5, from)
		ctx.Stage.Buzz("heavy")
		ctx.Stage.Sound:Play("giant.stand", { at = from })
		ctx.Stage.Fx:Burst("dust", from, { size = 6 })
	end)
	for _, piece in yard.pieces do
		local far = ((piece.At.Position - from) * V(1, 0, 1)).Magnitude
		yard.later(1.4 + far / 60, function()
			if not piece.gone then
				piece:Kick("all", "fat", 0.18)
				piece:Kick("all", "up", 0.6 + piece.Size * 0.12)
			end
		end)
	end
end

-- One after the other over the sky from where they were at home, into the eye of the ranch they live on.
function Place:Lights(lines: { string })
	local ctx, eye = self.ctx, self.pieces.eye
	if not eye then
		return
	end
	local to = eye.At.Position + V(0, 5, 0)
	self:Look(6 + #lines)
	for index, line in lines do
		local row = Lines.ById[line]
		local land = row and Lands.ById[row.world]
		if land then
			local way = (V(land.x, 0, land.z) - to) * V(1, 0, 1)
			local from = to + (if way.Magnitude > 1 then way.Unit else V(0, 0, 1)) * 240 + V(0, 110, 0)
			self.yard.later(0.35 * index, function()
				ctx.Stage.Fx:Fly({
					from = from,
					to = to,
					count = 1,
					kind = "star",
					size = 56,
					seconds = 1.6,
					done = function()
						ctx.Stage.Sound:Play("light", { count = math.min(index, 8), at = to })
						ctx.Stage.Fx:Burst("sparkle", to, { size = 1.6 })
					end,
				})
			end)
		end
	end
end

function Place:Grow(): (boolean, any)
	if self.busy then
		return false, "Not just now."
	end
	self.busy = true
	local ok, news = self.ctx.Net:Request("Step", { to = self:_step() + 1 })
	self.busy = false
	if not ok then
		self.ctx.UI.Toast({ Text = tostring(news), Icon = "home", Kind = "bad" })
	else
		self.ctx.Stage.Buzz("heavy")
		if news.light and self.pieces.eye then
			self:_gift(self.pieces.eye.At.Position)
		end
	end
	return ok, news
end

function Place:_ask()
	local Hud = self.ctx:Get("Hud")
	if not Hud or not self.yard.own then
		return
	end
	local can = self.pieces.eye ~= nil and self:_can()
	if can then
		self:Look(2)
	end
	if can == (self.offer ~= nil) then
		return
	end
	if self.offer then
		self.offer()
		self.offer = nil
	else
		local at = self.pieces.eye.At.Position
		self.offer = Hud:Offer("home.step", {
			icon = "home",
			at = function()
				local eye = self.pieces.eye
				return eye and eye.At.Position + V(0, 7, 0)
			end,
			x = at.X,
			z = at.Z,
			reach = 16,
			order = 3,
			new = true,
			fn = function()
				task.spawn(function()
					self:Grow()
				end)
			end,
		})
	end
end

-- ─── The village under the doorstep ─────────────────────────────────────────────────

-- In every thing as small as a kitten near the plank somebody moves in, a stud high, and goes about its business.
function Place:_tenants(at: Vector3?)
	local yard = self.yard
	local town = self.pieces.town
	local close = at and town and ((town.At.Position - at) * V(1, 0, 1)).Magnitude < 60
	local houses = if close then Rules.village(yard.want) else {}
	local there = {}
	for index = 1, math.min(#houses, TENANTS) do
		there[houses[index]] = index
	end
	for slot, one in table.clone(self.tenants) do
		if not there[slot] or not yard.want[slot] then
			one.critter:Destroy()
			self.tenants[slot] = nil
		end
	end
	for slot in there do
		if not self.tenants[slot] then
			local number, lands = tonumber(string.sub(slot, 2)) or 1, Rules.lands()
			local spot = yard.want[slot]
			local critter = self.ctx.Critters.New({
				line = Lines.List[number * 7 % #Lines.List + 1].id,
				form = 1,
				stuff = lands[number % #lands + 1].stuff,
				size = SMALL,
				own = false,
				parent = yard.folder,
			})
			critter:Place(yard:Frame(spot) * CFrame.new(0, 0, 2.6))
			self.tenants[slot] = { critter = critter, next = self.clock + 0.5 * there[slot] }
			break -- one moves in at a time
		end
	end
	for slot, one in self.tenants do
		if self.clock > one.next then
			one.next = self.clock + 4 + there[slot] % 3
			one.turn = (one.turn or there[slot]) + 1
			local critter = one.critter
			local me = at :: Vector3
			if (critter.place.Position - me).Magnitude < 9 then
				critter:Face(me)
				critter:Do(if one.turn % 2 == 0 then "wave" else "hop")
			elseif one.turn % 3 == 0 then
				critter:Do("sit")
			else -- to a neighbour, to the plank, home again
				local goal = if one.turn % 3 == 1 then houses[one.turn % #houses + 1] else slot
				local spot = yard.want[goal]
				if spot then
					critter:WalkTo((yard:Frame(spot) * CFrame.new(one.turn % 2 * 2 - 1, 0, 2.6)).Position)
				end
			end
		end
	end
end

-- ─── Night ───────────────────────────────────────────────────────────────────────────

-- Every house has a lantern at its door, as large as the house, every bell flower a light in its bell, the gate its heart.
-- The light itself never gets smaller to the eye than a star: from the horizon a home is a handful of lights, no two alike.
local function bead(folder: any, colour: Color3): any
	local part = Instance.new("Part")
	part.Name = "HomeGlow"
	part.Shape = Enum.PartType.Ball
	part.Material, part.Color = Enum.Material.Neon, colour
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow =
		true, false, false, false, false
	part.Parent = folder
	return part
end

-- What shines on this piece: where (before scaling), how large, which colour, with a lantern or not.
local function shine(piece: any, high: boolean): (any, number, Color3?, boolean)
	local bloom = string.match(piece.Id, "^home_bloom_(%a+)")
	if bloom then
		return V(-2.4, 5.4, 0), 1.6, SHINE[bloom] or WARM, false
	elseif Stack.hollow(piece.Id) or Kinds.of(piece.Id) == "house" or string.find(piece.Id, "^work_") then
		local grow = math.clamp(piece.Size / 7, 0.4, 3)
		if high then -- up in a tower a post would stand on air: a lit window
			return V(0, piece.Size * 0.55, piece.Size), 0.9 * grow, WARM, false
		end
		return V(piece.Size * 0.62 + grow, 2.6 * grow, piece.Size * 0.8), 0.9 * grow, WARM, true
	end
	return nil, 0, nil, false
end

function Place:_dark(slot: string)
	local lamp = self.lamps[slot]
	if lamp.thing then
		self.ctx.World.Kit:Drop(lamp.thing)
	end
	lamp.bead:Destroy()
	self.lamps[slot] = nil
end

-- The lamp where its piece is now.
function Place:_hold(lamp: any)
	local at = lamp.piece.At
	lamp.at = at
	lamp.bead.CFrame = CFrame.new((at * CFrame.new(lamp.spot * lamp.scale)).Position)
	if lamp.thing then
		lamp.thing:PivotTo(at * lamp.foot)
	end
end

function Place:_lamps(at: Vector3)
	local yard, Land = self.yard, self.ctx:Get("Land")
	local hour = if Land and Land.Hour then Land:Hour() else 12
	-- In the rain and under the shadow at noon they burn as well.
	local night = if Land and Land.Dark then Land:Dark() > DARK else hour >= EVENING or hour < MORNING
	local count = 0
	for slot, lamp in self.lamps do
		local piece = if slot == "gate" then self.pieces.gate else yard.pieces[slot]
		if
			not night
			or piece ~= lamp.piece
			or piece.At ~= lamp.at and lamp.thing and not yard.walks
			or math.abs(piece.grown.Goal - lamp.scale) > 0.01
			or yard.open == slot
		then
			self:_dark(slot)
		else
			count += 1
			if piece.At ~= lamp.at then -- it sways
				self:_hold(lamp)
			end
		end
	end
	if not night then
		return
	end
	local function light(slot: string, piece: any, spot: any, wide: number, colour: any, post: boolean)
		if self.lamps[slot] or count >= LAMPS or yard.open == slot then
			return
		end
		local scale = piece.grown.Goal
		local grow = math.clamp(piece.Size / 7, 0.4, 3)
		local one = bead(yard.folder, colour)
		one.CFrame = CFrame.new((piece.At * CFrame.new(spot * scale)).Position)
		local foot = CFrame.new((spot - V(grow, 2.6 * grow, 0)) * scale)
		self.lamps[slot] = {
			foot = foot,
			piece = piece,
			at = piece.At,
			scale = scale,
			wide = wide * scale,
			spot = spot,
			bead = one,
			thing = post and self.ctx.World.Kit:Put(
				"toon/home_lantern",
				piece.At * foot,
				{ parent = yard.folder, scale = scale * grow, shadow = false }
			),
		}
		count += 1
	end
	if self.pieces.gate then
		light("gate", self.pieces.gate, V(0, 9, 1), 1.2, HEART, false)
	end
	for slot, piece in yard.pieces do
		local spot, wide, colour, post = shine(piece, yard.want[slot].on ~= nil)
		if spot then
			light(slot, piece, spot, wide, colour, post)
		end
	end
	local eye = if workspace.CurrentCamera then workspace.CurrentCamera.CFrame.Position else at
	for _, lamp in self.lamps do
		local wide = math.max(lamp.wide, (lamp.bead.Position - eye).Magnitude * STAR)
		if math.abs(lamp.bead.Size.X - wide) > wide * 0.05 then
			lamp.bead.Size = Vector3.one * wide
		end
	end
end

-- Smoke from the chimneys, one house after the other.
function Place:_chimney()
	local list = {}
	for slot, piece in self.yard.pieces do
		if Kinds.of(piece.Id) == "house" and self.yard.want[slot].size >= 1 then
			table.insert(list, slot)
		end
	end
	if #list > 0 then
		table.sort(list)
		self.turn = (self.turn or 0) % #list + 1
		local piece = self.yard.pieces[list[self.turn]]
		piece:Burst(
			"smoke",
			V(piece.Size * 0.15, piece.State.high or piece.Size, 0),
			{ size = piece.Size * 0.14 }
		)
	end
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

-- The ranch is on its way (Yard:Place): edge, gate, eye, village and lamps go with it.
function Place:Moved()
	if self.pieces.rim and (self.pieces.eye == nil) ~= self.yard.walks then
		self:_clear()
		self:_build()
	end
	for name, piece in self.pieces do
		piece:Move(self.yard:Frame(self.spots[name]))
	end
	for _, lamp in self.lamps do
		if not lamp.piece.gone then
			self:_hold(lamp)
		end
	end
end

-- When she stands on the lawn and looks across it, the lens is right under the gate: it is gone from the picture so long.
function Place:_veil(dt: number, at: Vector3)
	local gate, camera = self.pieces.gate, workspace.CurrentCamera
	if not gate or not camera then
		return
	end
	local flat = V(1, 0, 1)
	local lens = ((gate.At.Position - camera.CFrame.Position) * flat).Magnitude
	local hers = ((gate.At.Position - at) * flat).Magnitude
	local want = if lens < gate.Size * 1.5 and hers > gate.Size then 1 else 0
	local now = self.veil or 0
	if now == want and self.veiled == gate then
		return
	end
	now = if self.veiled ~= gate then want else now + math.clamp(want - now, -dt * 6, dt * 6)
	self.veil, self.veiled = now, gate
	for _, part in gate.order do
		for _, one in part.list do
			one.part.LocalTransparencyModifier = now
		end
	end
	local lamp = self.lamps.gate
	if lamp then
		lamp.bead.LocalTransparencyModifier = now
	end
end

function Place:_walk(at: Vector3)
	for _, name in { "gate", "town", "eye" } do
		local piece = self.pieces[name]
		local near = piece ~= nil and ((piece.At.Position - at) * V(1, 0, 1)).Magnitude < piece.Size
		if near and not self.inside[name] then
			piece:Touch(self.yard.player, "touch")
		end
		self.inside[name] = near
	end
end

function Place:_blink(dt: number)
	local eye = self.pieces.eye
	local state = eye.State
	local want = if (state.open or -1) > eye.clock then 0 else 1
	if want == 0 and eye.clock % 4.3 < 0.16 then
		want = 1
	end
	if state.shut ~= want or state.drawn ~= want then
		state.shut += math.clamp(want - state.shut, -dt * (if want == 1 then 7 else 2.2), dt * 7)
		state.drawn = state.shut
		-- The lid slides up into the brow.
		eye:Shift("lid", CFrame.new(0, 3 * (1 - state.shut), -1.9 * (1 - state.shut)))
	end
end

function Place:Step(dt: number, beat: number, parts: any, places: any)
	self.clock += dt
	self.look -= dt
	local at = self.yard.at
	if at and self.look <= 0 then
		self.look = LOOK
		local far = ((self.yard.plot.Position - at) * V(1, 0, 1)).Magnitude
		if not self.pieces.rim and far < FULL then
			self.inside = {}
			self:_build()
			if self.yard.own then
				self:Peek(5) -- it saw who is coming
			end
		elseif self.pieces.rim and far > FULL * 1.15 then
			self:_clear()
		end
		if self.pieces.rim then
			if self.pieces.eye then
				self.pieces.eye.State.secret = self:_secret()
			end
			local step = self:_step()
			if step ~= self.step then
				self:_heave(step)
			end
			self:_walk(at)
		end
		self:_ask()
		self:_collar()
		self:_lamps(at)
		self:_tenants(if self.yard.quiet or self.yard.walks then nil else at) -- they hold on inside while he walks
	end
	self.smoke -= dt
	if self.smoke <= 0 then
		self.smoke = 1.7
		self:_chimney()
	end
	if at then
		self:_veil(dt, at)
	end
	if self.pieces.eye then
		self:_blink(dt)
	end
	for _, piece in self.pieces do
		piece:Step(dt, beat, parts, places)
	end
end

function Place:Destroy()
	self:_clear()
	if self.offer then
		self.offer()
		self.offer = nil
	end
	for slot in table.clone(self.lamps) do
		self:_dark(slot)
	end
end

return Place
