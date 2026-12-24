--[[
	Neighbours: the ranches of the others, from `global.Ranch.plots`. Far away a plot is a lawn, a gate with a name, a hill and its
	giants; near by it is a real ranch with fence, pond, seesaw, their pile and their keepsakes. Up to MOST bodies in all: whoever
	looks biggest from where the player stands.

		local neighbours = Neighbours.new(ctx, slices, mine, toss)       mine = number of the own plot
		neighbours:Step(dt, at)      at = where the player stands in the world; nil while he flies: then nothing is rebuilt
		neighbours:Destroy()         neighbours.Homes[key] = { near, row, things, bodies = { [line] = guest } }

	When `global.Flight.flyers.u<id>` appears, their team leaps on their seesaw and it throws (who shoots up is drawn by flight).
	Nothing here can be spoiled for anybody: a tap on somebody else's pet strokes her, for this player only.
]]

local replicated = game:GetService("ReplicatedStorage")
local Laws = require(replicated.Content.Laws)
local Lines = require(replicated.Content.Lines)
local Ranch = require(replicated.Content.Ranch)
local Sky = require(replicated.Content.Sky)
local Spring = require(replicated.Packages.Spring)
local Worlds = require(replicated.Content.Worlds)

local Ground = require(script.Parent.Ground)
local Marks = require(script.Parent.Marks)

local Neighbours = {}
Neighbours.__index = Neighbours

local SIGN = Font.new("rbxasset://fonts/families/FredokaOne.json")
local MOST = { 6, 9, 12 } -- bodies, by Prefs.Quality
local IN, OUT = 122, 146 -- studs from the middle of a plot: a real ranch, and again a far one
local LOOK = 0.5 -- seconds between looks at who is there
local BOARDS = 5
local RED = Color3.fromRGB(255, 122, 118)

local NUMBER = {}
for index, line in Lines.List do
	NUMBER[line.id] = index
end

function Neighbours.new(ctx: any, slices: any, mine: number, toss: any)
	local folder = Instance.new("Folder")
	folder.Name = "Neighbours"
	folder.Parent = workspace
	return setmetatable({
		ctx = ctx,
		slices = slices,
		toss = toss,
		mine = "p" .. mine,
		folder = folder,
		Homes = {},
		look = 0,
		time = 0,
	}, Neighbours)
end

-- ─── A plot ──────────────────────────────────────────────────────────────────────────

function Neighbours:_put(home: any, name: string, cframe: CFrame, options: any?): any
	local o = options or {}
	local World = self.ctx.World
	local thing = World.Kit:Put(name, home.plot * cframe, {
		parent = self.folder,
		scale = o.scale,
		colour = o.colour,
		shadow = false,
	})
	table.insert(home.things, thing)
	if o.live then
		World.Life:Add(thing, o.live)
	end
	return thing
end

local function drop(self: any, things: { any })
	for _, thing in things do
		self.ctx.World.Kit:Drop(thing)
	end
end

function Neighbours:_seesaw(home: any)
	local half, middle = Ranch.plank(4)
	local s = half / 6
	home.half, home.middle = half, middle
	home.tilt = Spring.new(1, 1.5, 0.42)
	home.boards = {}
	self:_put(home, "toon/block", CFrame.new(Ranch.SEESAW), { scale = math.max(0.2, middle + 0.3 - 0.5 * s) })
	for index = 1, BOARDS do
		local ending = index == 1 or index == BOARDS
		home.boards[index] =
			self:_put(home, if ending then "toon/plank_end" else "toon/plank", CFrame.new(Ranch.SEESAW), {
				scale = 2 * half / BOARDS / (12 / 9),
				colour = if index % 2 == 1 and not ending then RED else nil,
			})
	end
	self:_plank(home)
end

function Neighbours:_plank(home: any)
	local tilt = math.clamp(home.tilt.Position, -1.1, 1.1)
	local arm = home.middle - 0.3
	for index, board in home.boards do
		local u = (index - (BOARDS + 1) / 2) * 2 / BOARDS
		board:PivotTo(
			home.plot
				* CFrame.new(Ranch.SEESAW + Vector3.new(u * home.half, home.middle + 0.3 - tilt * arm * u, 0))
				* CFrame.Angles(0, 0, -math.atan(tilt * arm / home.half))
		)
	end
end

function Neighbours:_pile(home: any)
	local size = if home.near then home.row.pile or 0 else 0
	if size ~= home.pileSize then
		home.pileSize = size
		if home.pileThing then
			table.remove(home.things, table.find(home.things, home.pileThing))
			self.ctx.World.Kit:Drop(home.pileThing)
			home.pileThing = nil
		end
		if size > 0 then
			home.pileThing =
				self:_put(home, "toon/pile_" .. math.min(9, size + 1), CFrame.new(Ranch.PILE), nil)
		end
	end
end

-- Builds a plot anew, near or far, and takes the old one away when the new one stands.
function Neighbours:_build(home: any, near: boolean)
	self.slices:Drop(home)
	local old = home.things
	home.things, home.near, home.boards, home.pileThing, home.pileSize = {}, near, nil, nil, nil
	local function put(name, cframe, options)
		self.slices:Add(home, function()
			self:_put(home, name, cframe, options)
		end)
	end
	if near then
		Ground.near(put)
		self.slices:Add(home, function()
			self:_seesaw(home)
		end)
		local Kit = self.ctx.World.Kit
		for _, place in home.row.pages or {} do
			local world = Worlds.List[place]
			local name = world and world.id .. "/keepsake"
			if name and Kit:Has(name) then
				put(name, Marks.At(place), nil)
			end
		end
	else
		Ground.far(put)
	end
	self.slices:Add(home, function()
		home.built = true
		drop(self, home.old)
		home.old = {}
		self:_pile(home)
	end)
	for _, thing in old do
		table.insert(home.old, thing)
	end
end

function Neighbours:_come(key: string, row: any)
	local slot = tonumber(string.sub(key, 2)) or 1
	local home = {
		key = key,
		row = row,
		user = row.user,
		plot = Sky.plot(slot),
		things = {},
		old = {},
		bodies = {},
	}
	self.Homes[key] = home
	home.sign = Ground.sign(self.folder, home.plot, tostring(row.name), SIGN)
	self:_build(home, false)
	return home
end

function Neighbours:_go(key: string)
	local home = self.Homes[key]
	self.Homes[key] = nil
	self.slices:Drop(home)
	for line in table.clone(home.bodies) do
		self:_leave(home, line)
	end
	drop(self, home.things)
	drop(self, home.old)
	home.sign:Destroy()
end

-- ─── Their pets ──────────────────────────────────────────────────────────────────────

-- Where she lives on the plot: always the same place for the same line, so nobody jumps about.
local function spot(line: string, pet: any, height: number): Vector3
	local number = NUMBER[line] or 1
	local a = number * 2.4
	if height >= Ranch.GIANT then
		return Ranch.BACK + Vector3.new(math.sin(a) * 38, 0, math.cos(a * 1.7) * 22)
	elseif pet.job >= 1 and pet.job <= 6 then
		return Ranch.RUNUP + Vector3.new(8 + pet.job * 5, 0, 3 * (pet.job % 2) - 5)
	end
	local far = 8 + (number * 7) % 17
	return Ranch.MEADOW + Vector3.new(math.cos(a) * far, 0, math.sin(a) * far)
end

function Neighbours:_arrive(home: any, line: string, pet: any)
	local ctx = self.ctx
	local height = Laws.bodyStuds(pet.kg)
	local at = spot(line, pet, height)
	local gift = pet.gift or 0
	local body = ctx.Critters.New({
		line = line,
		kg = pet.kg,
		coat = pet.coat or nil,
		rank = pet.rank,
		outfit = { scarf = gift >= 1 and Lines.ById[line].glow or nil },
		own = false,
		detail = "light",
		quiet = true,
	})
	local way = Vector3.new(0, 0, -30) - at
	body:Place(home.plot * CFrame.new(at) * CFrame.Angles(0, math.atan2(-way.X, -way.Z), 0))
	local guest: any = { body = body, line = line, home = at, next = 3 + (#line * 1.7) % 6, pet = pet }
	guest.stop = ctx.UI.Touch({
		Name = "Neighbour_" .. home.key .. "_" .. line,
		At = body.hit,
		Size = function()
			return body.height
		end,
		Far = 90,
		Near = 10,
		Icon = "heart",
		Do = function()
			body:Do("pet", { seconds = 1.6 })
			ctx.Stage.Sound:Voice(line, "purr", { at = body.place.Position, kg = guest.pet.kg })
			ctx.Stage.Fx:Burst("hearts", body:Anchor("head"), { size = math.max(0.6, body.height / 6) })
			ctx.Stage.Buzz("light")
		end,
	})
	home.bodies[line] = guest
	self:_hat(home, guest)
end

-- Every player's hats are in their row; Toys knows how one sits on a head (requests/ranch.md asks for a name of its own).
function Neighbours:_hat(home: any, guest: any)
	local id = (home.row.hats or {})[guest.line]
	local body = guest.body
	local fits = guest.hatOn and math.abs(body.height / guest.hatOn - 1) < 0.08 and guest.hatForm == body.form
	if guest.hat == id and (fits or not id) then
		return
	end
	if guest.off then
		guest.off()
		guest.off = nil
	end
	guest.hat, guest.hatOn, guest.hatForm = id, body.height, body.form
	local Toys = self.ctx:Get("Toys")
	local hats = id and Toys and Toys:_parts().hats
	if hats and self.ctx.World.Kit:Has(hats.recipe(id)) then
		guest.off = hats.put(self.ctx, body, id, self.folder)
	end
end

function Neighbours:_leave(home: any, line: string)
	local guest = home.bodies[line]
	home.bodies[line] = nil
	guest.stop()
	if guest.off then
		guest.off() -- before the body: a hat goes back to the kit, not down with her
	end
	if not guest.body.gone then
		guest.body:Destroy()
	end
end

-- The bodies go to whoever looks biggest from here; whoever has one keeps it unless somebody looks a good deal bigger.
function Neighbours:_cast(at: Vector3)
	local list = {}
	local riders = self.ctx.Store:Get("global.Rides.riders") or {}
	for _, home in self.Homes do
		-- Who is out for a walk with her player is not at home as well (system rides draws her).
		local out = riders["u" .. home.user]
		local walks = out and out.line
		local far = math.max(20, (home.plot.Position - at).Magnitude)
		for line, pet in home.row.pets or {} do
			local height = Laws.bodyStuds(pet.kg)
			if line ~= walks and Lines.ById[line] and (home.near or height >= Ranch.GIANT * 0.6) then
				local score = (height + 2) / far * (if home.bodies[line] then 1.35 else 1)
				table.insert(list, { home = home, line = line, pet = pet, score = score })
			end
		end
	end
	table.sort(list, function(a, b)
		if a.score ~= b.score then
			return a.score > b.score
		elseif a.home.key ~= b.home.key then
			return a.home.key < b.home.key
		end
		return a.line < b.line
	end)
	local most = MOST[self.ctx.Prefs.Quality()] or 12
	local wanted = {}
	for index = 1, math.min(most, #list) do
		wanted[list[index].home.key .. list[index].line] = list[index]
	end
	for key, home in self.Homes do
		for line, guest in table.clone(home.bodies) do
			local one = wanted[key .. line]
			if not one then
				self:_leave(home, line)
			elseif guest.pet ~= one.pet then
				-- She has grown, dressed or changed her job while somebody looked.
				local was = guest.pet
				guest.pet = one.pet
				if was.kg ~= one.pet.kg then
					guest.body:Grow(one.pet.kg, 2)
				end
				if was.coat ~= one.pet.coat then
					guest.body:Coat(one.pet.coat or nil)
				end
				if was.rank ~= one.pet.rank then
					guest.body:Rank(one.pet.rank)
				end
				guest.home = spot(line, one.pet, Laws.bodyStuds(one.pet.kg))
			end
			if one then
				self:_hat(home, guest)
			end
		end
	end
	for index = 1, math.min(most, #list) do
		local one = list[index]
		if not one.home.bodies[one.line] then
			self:_arrive(one.home, one.line, one.pet)
			return -- one in each look: a body costs more than a fence
		end
	end
end

-- Everybody has something to do, and none of it matters.
function Neighbours:_idle(home: any, guest: any)
	local body = guest.body
	local n = (guest.turn or #guest.line) + 1
	guest.turn = n
	guest.next = 5 + (n * 3.7) % 7
	if body:Doing() or not home.near then
		return
	end
	if body.height < Ranch.GIANT and n % 3 == 0 then
		local a = n * 2.1
		local to = guest.home + Vector3.new(math.cos(a), 0, math.sin(a)) * (3 + n % 4)
		body:WalkTo((home.plot * CFrame.new(to)).Position)
	else
		body:Do(({ "sit", "stretch", "curl", "roll", "shake", "yawn" })[n % 6 + 1], { seconds = 3 })
	end
end

-- ─── Their flights ───────────────────────────────────────────────────────────────────

function Neighbours:_launch(home: any)
	local ctx = self.ctx
	local Stage = ctx.Stage
	local _, high = Ranch.ends(4)
	local to = (home.plot * CFrame.new(high)).Position
	local thrown = false
	local function throw()
		if thrown then
			return
		end
		thrown = true
		-- The flyer himself belongs to flight; this is the streak he leaves at the start.
		Stage.Fx:Burst("rocket", to, { size = 2.4 })
		Stage.Sound:Play("whoosh", { at = to, volume = 0.5 })
		self.toss:Throw("toon/pile_1", CFrame.new(to), Vector3.new(0, 95, 0), {
			scale = 1.1,
			gravity = 12,
			spin = Vector3.new(0, 9, 4),
			seconds = 1.5,
			trail = "comet",
		})
	end
	local team = {}
	for _, guest in home.bodies do
		if guest.pet.job >= 1 and guest.pet.job <= 6 then
			table.insert(team, guest)
		end
	end
	table.sort(team, function(a, b)
		return a.pet.job < b.pet.job
	end)
	home.lands = #team
	for index, guest in team do
		local body = guest.body
		body:Stop()
		guest.next = 9
		body:Do("jump", {
			to = to + Vector3.new(0, 0, (index % 3 - 1) * 1.2),
			height = 6 + body.height * 0.8,
			seconds = 0.65 + 0.16 * index,
		}):Then(function(jump)
			if jump.Cut or body.gone or self.Homes[home.key] ~= home then
				return
			end
			if home.boards then
				home.tilt:Kick(-9)
				home.tilt.Goal = -1
				home.moving = true
			end
			if index == #team then
				throw()
			end
			body:WalkTo((home.plot * CFrame.new(guest.home)).Position, { speed = "run" }):Then(function(walk)
				if not walk.Cut and not body.gone then
					body:LookAt(nil)
					body:Do("cheer")
				end
			end)
		end)
	end
	if #team == 0 then
		throw()
	end
end

-- Home again: whoever is there is glad.
function Neighbours:_landed(home: any)
	if home.boards then
		home.tilt.Goal = 1
		home.moving = true
	end
	self.ctx.Stage.Fx:Burst("stars", (home.plot * CFrame.new(Ranch.PAD + Vector3.new(0, 3, 0))).Position, {
		size = 1.5,
	})
	for _, guest in home.bodies do
		if not guest.body:Doing() then
			guest.body:Do("cheer")
		end
	end
end

-- The player comes through their gate: the small ones look up and wave.
function Neighbours:_greet(home: any)
	local part = self.ctx.Player.Character and self.ctx.Player.Character.PrimaryPart
	local count = 0
	for line, guest in home.bodies do
		if count < 4 and guest.body.height < Ranch.GIANT then
			count += 1
			if count == 1 then
				self.ctx.Stage.Sound:Voice(
					line,
					"happy",
					{ at = guest.body.place.Position, kg = guest.pet.kg }
				)
			end
			guest.body:Face(part)
			guest.body:Do("wave")
			guest.body:LookAt(part)
			guest.shy = self.time + 6
		end
	end
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Neighbours:_look(at: Vector3)
	local plots = self.ctx.Store:Get("global.Ranch.plots") or {}
	local flyers = self.ctx.Store:Get("global.Flight.flyers") or {}
	for key, home in table.clone(self.Homes) do
		local row = plots[key]
		if type(row) ~= "table" or row.user ~= home.user then
			self:_go(key)
		end
	end
	for key, row in plots do
		if key ~= self.mine and type(row) == "table" and row.user then
			local home = self.Homes[key] or self:_come(key, row)
			home.row = row
			local far = ((home.plot.Position - at) * Vector3.new(1, 0, 1)).Magnitude
			if home.near and far > OUT then
				self:_build(home, false)
			elseif not home.near and far < IN then
				self:_build(home, true)
			elseif home.built then
				self:_pile(home)
			end
			local flies = flyers["u" .. home.user] ~= nil
			if flies ~= (home.flies or false) then
				home.flies = flies
				if flies then
					self:_launch(home)
				else
					self:_landed(home)
				end
			end
			local inside = far < 62
			if inside and not home.inside then
				self:_greet(home)
			end
			home.inside = inside
		end
	end
	self:_cast(at)
end

function Neighbours:Step(dt: number, at: Vector3?)
	self.time += dt
	if not at then
		return
	end
	self.look -= dt
	if self.look <= 0 then
		self.look = LOOK
		self:_look(at)
	end
	for _, home in self.Homes do
		if home.moving and home.boards then
			home.tilt:Step(dt)
			self:_plank(home)
			home.moving = not home.tilt:Asleep()
		end
		for _, guest in home.bodies do
			guest.next -= dt
			if guest.shy and self.time > guest.shy then
				guest.shy = nil
				guest.body:LookAt(nil)
			end
			if guest.next <= 0 then
				self:_idle(home, guest)
			end
		end
	end
end

function Neighbours:Destroy()
	for key in table.clone(self.Homes) do
		self:_go(key)
	end
	self.folder:Destroy()
end

return Neighbours
