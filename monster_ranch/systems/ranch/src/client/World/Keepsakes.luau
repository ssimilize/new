--[[
	Keepsakes: what stands around the pond for each finished page of the book. A touch and it does its thing for ten seconds, and
	the pets that are near join in. Only this player sees it; nothing is won, nothing is counted.

		local keepsakes = Keepsakes.new(ctx, plot, { put, drop, friends, toss })
		keepsakes:Pages(list)        these places are finished: their keepsakes stand there
		keepsakes:Touch(place)       starts its show; while it runs, one more poke of it
		keepsakes:End()              the show is over (also at once when the seesaw calls)
		keepsakes:Step(dt, me)
		keepsakes.Show               { place, t, guests, ... } or nil

	A keepsake is a row of SHOWS under the id of its world: { icon, parts?(self, stand), start(self, show), step?(self, show, t, dt),
	poke?(self, show), stop?(self, show) }. Its shape: Kit/keepsakes.luau.
]]

local replicated = game:GetService("ReplicatedStorage")
local Glow = require(replicated.Packages.Craft.Glow)
local Worlds = require(replicated.Content.Worlds)
local Laws = require(replicated.Content.Laws)

local Marks = require(script.Parent.Marks)

local Keepsakes = {}
Keepsakes.__index = Keepsakes

local SECONDS = 10
local REACH = 85 -- how far away pets hear of it
local GUESTS = { 3, 5, 7 } -- by Prefs.Quality
local GRAVITY = 196.2

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local SHOWS: { [string]: any } = {}

function Keepsakes.new(ctx: any, plot: CFrame, tools: any)
	return setmetatable({ ctx = ctx, plot = plot, tools = tools, stands = {}, time = 0 }, Keepsakes)
end

-- ─── What all of them use ────────────────────────────────────────────────────────────

function Keepsakes:_part(stand: any, name: string, offset: CFrame, options: any?): any
	local thing = self.tools.put(name, stand.at * offset, options)
	table.insert(stand.parts, thing)
	return thing
end

function Keepsakes:_root(): any
	local character = self.ctx.Player.Character
	return character and character.PrimaryPart
end

-- Is the player so near that it means him, too?
function Keepsakes:_with(show: any, studs: number): any
	local root = self:_root()
	local at = root and self.me and Vector3.new(self.me.X, 0, self.me.Z)
	return at and (at - show.stand.at.Position * Vector3.new(1, 0, 1)).Magnitude < studs and root or nil
end

-- A push for the player: up, and only when he is not already on his way.
local function lift(root: any, speed: number)
	local now = root.AssemblyLinearVelocity
	if now.Y < speed * 0.5 then
		root.AssemblyLinearVelocity = Vector3.new(now.X, speed, now.Z)
	end
end

function Keepsakes:_each(show: any, fn: (any, number) -> ())
	for index, guest in show.guests do
		if not guest.gone and not guest.body.gone then
			fn(guest.body, index)
		end
	end
end

-- Whoever is near comes running and stands around it, in front, faces towards it.
function Keepsakes:_gather(show: any, far: number, arrive: (any, number) -> ())
	local friends = self.tools.friends
	local quality = self.ctx.Prefs.Quality()
	local lines = friends:Near(show.middle, REACH, GUESTS[quality] or 5, 11)
	for index, line in lines do
		local guest = friends:Take(line, SECONDS + 1.5)
		if guest then
			table.insert(show.guests, guest)
			local body = guest.body
			local a = math.rad(-75 + 150 * (index - 0.5) / #lines)
			local spot = (self.plot * show.stand.at * CFrame.new(
				math.sin(a) * (far + body.height * 0.6),
				0,
				math.cos(a) * (far + body.height * 0.6)
			)).Position
			show.spots[body] = spot
			body:WalkTo(spot, { speed = "run", face = show.middle }):Then(function(walk)
				if not walk.Cut and not guest.gone and self.Show == show then
					arrive(body, index)
				end
			end)
		end
	end
end

-- ─── 1. Toon Meadows: the meow organ ─────────────────────────────────────────────────

local CATS = { 0xFFB45C, 0xFFFFFF, 0x9C8CFF, 0xFFD98A, 0x8A90B0 }
SHOWS.toon = {
	icon = "music",
	parts = function(self, stand)
		stand.cats = {}
		for index, tint in CATS do
			stand.cats[index] = {
				rest = CFrame.new(-4.8 + index * 1.6, 3.6 + 0.55 * index, -0.2),
				up = 0,
			}
			stand.cats[index].thing = self:_part(
				stand,
				"toon/keepsake_cat",
				stand.cats[index].rest,
				{ colour = rgb(tint), shadow = false }
			)
		end
	end,
	start = function(self, show)
		show.note = 0
		self:_gather(show, 7, function(body)
			body:Do("dance", { seconds = SECONDS })
		end)
	end,
	poke = function(_, show)
		show.all = true
	end,
	step = function(self, show, t, dt)
		local Stage = self.ctx.Stage
		-- An eighth note at a time: up the pipes, down the pipes, and now and then all at once.
		local note = math.floor(t * 4)
		if t < SECONDS and (note > show.note or show.all) then
			show.note = note
			local n = note % 16
			local cat = if n < 5 then n + 1 elseif n < 9 then 9 - n else (n * 3) % 5 + 1
			for index, one in show.stand.cats do
				if index == cat or show.all or n == 15 then
					one.up = 1
					-- The note is a bell: a voice does not interrupt itself, so meows alone would lose the tune.
					Stage.Sound:Play("good", {
						at = show.middle,
						pitch = 2 ^ (({ 0, 2, 4, 7, 9 })[index] / 12),
						volume = 0.7,
					})
					Stage.Sound:Voice(
						"staticat",
						"squeak",
						{ at = show.middle, kg = 40 * index, volume = 0.6 }
					)
					if index % 2 == 0 or show.all then
						Stage.Fx:Burst(
							"stars",
							(self.plot * show.stand.at * one.rest).Position + Vector3.yAxis,
							{ size = 0.5, count = 3 }
						)
					end
				end
			end
			show.all = false
		end
		for _, one in show.stand.cats do
			one.up = math.max(0, one.up - dt * 3.4)
			local up = one.up * (2 - one.up)
			one.thing:PivotTo(
				self.plot
					* show.stand.at
					* one.rest
					* CFrame.new(0, 0.85 * up, 0)
					* CFrame.Angles(-0.3 * up, 0, 0.12 * math.sin(t * 6))
			)
		end
	end,
}

-- ─── 2. Jelly Lagoon: the pudding throws everybody ───────────────────────────────────

SHOWS.jelly = {
	icon = "arrowUp",
	start = function(self, show)
		show.hop = 0
		self:_gather(show, 3, function() end)
	end,
	poke = function(_, show)
		show.hop = 0
	end,
	step = function(self, show, t, dt)
		local Stage = self.ctx.Stage
		show.hop -= dt
		if show.hop <= 0 and t < SECONDS - 0.8 then
			show.hop = 1.25
			show.wobble = 1
			Stage.Sound:Play("bounce", { at = show.middle, pitch = 0.8 })
			Stage.Sound:Play("pop", { at = show.middle, pitch = 0.7 })
			Stage.Fx:Burst("bubbles", show.middle, { size = 1.6 })
			local top = (self.plot * show.stand.at * CFrame.new(0, 2.7, 0)).Position
			self:_each(show, function(body, index)
				local high = 9 + (index * 5) % 8
				-- In turns onto the pudding and back down beside it.
				show.on = show.on or {}
				local goes = not show.on[body]
				show.on[body] = goes
				local a = index * 1.9
				body:Do("jump", {
					to = if goes
						then top + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.4
						else show.spots[body],
					height = high,
					seconds = 1.15,
				})
			end)
			local root = self:_with(show, 9)
			if root then
				lift(root, 82)
				Stage.Buzz("light")
			end
		end
		show.wobble = math.max(0, (show.wobble or 0) - dt * 0.9)
		local w = show.wobble * math.sin(t * 22) * 0.11
		show.stand.thing:PivotTo(self.plot * show.stand.at * CFrame.Angles(w, 0, w * 0.7))
	end,
	stop = function(self, show)
		self:_each(show, function(body)
			if show.on and show.on[body] then
				body:Do("jump", { to = show.spots[body], height = 5, seconds = 0.8 })
			end
		end)
	end,
}

-- ─── 3. Clay Canyon: everybody becomes a pot ─────────────────────────────────────────

local GLAZES = { 0xF2A65A, 0x7FC9BC, 0xE8895A, 0xF2C46B, 0xC48BD9, 0x8FB8F0, 0xF58FA8 }
SHOWS.clay = {
	icon = "gift",
	start = function(self, show)
		show.pots = {}
		local function pot(body: any, size: number)
			local index = #show.pots + 1
			table.insert(show.pots, {
				body = body,
				size = size,
				spin = 1,
				thing = self.tools.put("clay/keepsake_pot", CFrame.new(0, -30, 0), {
					scale = size,
					colour = rgb(GLAZES[index % #GLAZES + 1]),
				}),
			})
			local at = if body then body.place.Position else self:_root().Position
			self.ctx.Stage.Fx:Burst("dust", at, { size = 1.2 })
			self.ctx.Stage.Sound:Play("poof", { at = at })
		end
		if self:_with(show, 26) then
			pot(nil, 1.12)
		end
		self:_gather(show, 7, function(body, index)
			-- A pot is looked at, so it looks at us.
			body:Face(body.place.Position * 2 - show.middle)
			if body.height < 6 and #show.pots < 6 then
				pot(body, math.max(0.3, body.height * 0.27))
				task.delay(0.6 + 0.2 * index, function()
					if self.Show == show and not body.gone then
						body:Do(if index % 2 == 0 then "dance" else "hop")
					end
				end)
			else
				body:Do("cheer")
			end
		end)
	end,
	poke = function(_, show)
		for _, one in show.pots do
			one.spin = 1
		end
	end,
	step = function(self, show, t, dt)
		show.stand.thing:PivotTo(
			self.plot * show.stand.at * CFrame.Angles(0, t * 7 * math.min(1, SECONDS - t + 0.2), 0)
		)
		for _, one in show.pots do
			one.spin = math.max(0, one.spin - dt * 0.8)
			local at
			if one.body then
				at = if one.body.gone then nil else one.body.place
			else
				local root = self:_root()
				at = root and self.me and root.CFrame * CFrame.new(0, -3, 0) -- its face behind: the player sees his own back
			end
			if at then
				local turn = one.spin * one.spin * 14
				-- It rocks from foot to foot, as pots do.
				one.thing:PivotTo(at * CFrame.Angles(0, turn, 0.09 * math.sin(t * 8 + one.size * 5)))
			end
		end
	end,
	stop = function(self, show)
		for _, one in show.pots do
			local at = one.thing:GetPivot().Position + Vector3.new(0, 2 * one.size, 0)
			self.ctx.Stage.Fx:Burst("shatter", at, { size = one.size * 1.4, colour = rgb(0xF2A65A) })
			self.ctx.Stage.Sound:Play("shatter", { at = at, volume = 0.6 })
			self.tools.drop(one.thing)
		end
		show.pots = {}
		self:_each(show, function(body)
			body:Do("shake")
		end)
	end,
}

-- ─── 4. Plush Hills: the elephant sneezes pillows ────────────────────────────────────

local CLOTHS = { 0xFF9DBB, 0x9FD8FF, 0xFFE08A, 0xB9F0A0, 0xD6BCFF }
SHOWS.plush = {
	icon = "bag",
	start = function(self, show)
		show.next, show.count = 0.7, 0
		self:_gather(show, 11, function(body)
			body:Do("cheer")
		end)
	end,
	poke = function(_, show)
		show.next = 0
	end,
	step = function(self, show, t, dt)
		local Stage = self.ctx.Stage
		show.next -= dt
		-- He breathes in, leans back, and forward it goes.
		local lean = math.clamp(0.75 - show.next, 0, 0.75) / 0.75
		show.kick = math.max(0, (show.kick or 0) - dt * 4)
		show.stand.thing:PivotTo(
			self.plot
				* show.stand.at
				* CFrame.new(0, 0, -0.5 * show.kick)
				* CFrame.Angles(-0.16 * lean + 0.3 * show.kick, 0, 0)
		)
		if show.next > 0 or t > SECONDS - 1 then
			return
		end
		show.next = 0.95
		show.kick = 1
		show.count += 1
		local mouth = self.plot * show.stand.at * CFrame.new(0, 5.2, 5.6)
		Stage.Sound:Play("sneeze", { at = mouth.Position, pitch = 0.7 })
		Stage.Fx:Burst("feathers", mouth.Position, { size = 1.2 })
		for index = 1, 2 do
			local target: any = show.guests[(show.count * 2 + index) % math.max(1, #show.guests) + 1]
			local body = target and not target.gone and target.body
			local aim = if body
				then body.place.Position + Vector3.new(0, body.height * 0.5, 0)
				else (self.plot * show.stand.at * CFrame.new(-8 + show.count * 5 % 17, 0, 13)).Position
			local seconds = 0.9
			local way = (aim - mouth.Position) / seconds
			self.tools.toss:Throw("plush/keepsake_pillow", mouth, way + Vector3.new(0, 45 * seconds / 2, 0), {
				colour = rgb(CLOTHS[(show.count + index * 2) % #CLOTHS + 1]),
				gravity = 45,
				spin = Vector3.new(7, 2, 3 * index),
				seconds = 2.6,
				ground = self.plot.Y + 0.6,
				bounce = 0.4,
			})
			if body then
				task.delay(seconds, function()
					if self.Show == show and not body.gone then
						Stage.Fx:Burst("feathers", aim, { size = 0.9 })
						Stage.Sound:Play("giggle", { at = aim, volume = 0.6 })
						body:Do(if show.count % 2 == 0 then "tumble" else "bump")
					end
				end)
			end
		end
	end,
}

-- ─── 5. Foil Fair: the ball of mirrors ───────────────────────────────────────────────

SHOWS.foil = {
	icon = "star",
	parts = function(self, stand)
		stand.hang = CFrame.new(0, 9.2, 1.6)
		stand.ball = self:_part(stand, "foil/keepsake_ball", stand.hang, { shadow = false })
	end,
	start = function(self, show)
		show.light = self.ctx.Stage.Light:Push("Ranch.disco", {
			exposure = -0.85,
			bright = 0.9,
			tint = rgb(0xDCC8FF),
			colour = 0.3,
			bloom = 0.7,
			vignette = 0.5,
			top = rgb(0x1A0B3C),
			high = rgb(0x3B1C74),
			low = rgb(0xB04FC4),
			ground = rgb(0x3B1C74),
			air = rgb(0x6A3FA0),
			wash = 0.85,
			sunGlow = 0,
			sunSize = 0,
		}, 0.7)
		-- Spots of light that wander over the grass.
		show.spotsOf = {}
		for index = 1, if self.ctx.Prefs.Quality() == 1 then 6 else 12 do
			local spot = Instance.new("Part")
			spot.Name = "DiscoSpot"
			spot.Shape = Enum.PartType.Cylinder
			spot.Anchored = true
			spot.CanCollide, spot.CanQuery, spot.CanTouch, spot.CastShadow = false, false, false, false
			spot.Material = Enum.Material.Neon
			spot.Color = Glow.colour(Color3.fromHSV(index / 12, 0.75, 0.95), true)
			spot.Transparency = 0.25
			spot.Size = Vector3.new(0.06, 2.2 + index % 3, 2.2 + index % 3)
			spot.Parent = self.tools.folder
			show.spotsOf[index] = spot
		end
		self:_gather(show, 9, function(body, index)
			body:Do(if index % 3 == 0 then "trick" else "dance", { seconds = SECONDS })
		end)
	end,
	poke = function(self, show)
		self.ctx.Stage.Fx:Burst("confetti", show.middle, { size = 1.5 })
	end,
	step = function(self, show, t)
		local beat = self.ctx.Stage.Beat()
		show.stand.ball:PivotTo(self.plot * show.stand.at * show.stand.hang * CFrame.Angles(0, t * 1.6, 0))
		for index, spot in show.spotsOf do
			local a = index * 2.4 + t * (0.5 + 0.12 * (index % 4))
			local far = 6 + (index * 5) % 13 + 2 * math.sin(t + index)
			spot.CFrame = self.plot
				* show.stand.at
				* CFrame.new(math.sin(a) * far, 0.36, 3 + math.cos(a) * far)
				* CFrame.Angles(0, 0, math.pi / 2)
			spot.Transparency = if (math.floor(beat) + index) % 2 == 0 then 0.15 else 0.55
		end
	end,
	stop = function(_, show)
		show.light:Release(0.8)
		for _, spot in show.spotsOf do
			spot:Destroy()
		end
	end,
}

-- ─── 6. Painted Forest: the easel paints whom it sees ────────────────────────────────

local TILES = Vector2.new(6, 5)
SHOWS.painted = {
	icon = "copy",
	parts = function(self, stand)
		-- The canvas: a picture that stays until the next one is painted.
		local board = Instance.new("Part")
		board.Name = "Canvas"
		board.Anchored = true
		board.CanCollide, board.CanQuery, board.CanTouch, board.CastShadow = false, false, false, false
		board.Transparency = 1
		board.Size = Vector3.new(5.2, 4.2, 0.1)
		board.CFrame = self.plot * stand.at * CFrame.new(0, 4.6, 0.36) * CFrame.Angles(math.rad(-8), 0, 0)
		local gui = Instance.new("SurfaceGui")
		gui.Name = "Picture"
		gui.Face = Enum.NormalId.Back
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 50
		gui.LightInfluence = 0.4
		gui.MaxDistance = 90
		gui.Parent = board
		board.Parent = self.tools.folder
		stand.canvas, stand.board = gui, board
	end,
	start = function(self, show)
		local ctx = self.ctx
		local stand = show.stand
		stand.canvas:ClearAllChildren()
		local best, near
		for line in ctx.Store:Get("profile.Pets.pets") or {} do
			local body = ctx:Get("Pets") and ctx:Get("Pets"):Body(line)
			local far = body and body.place and (body.place.Position - show.middle).Magnitude
			if far and line ~= stand.painted and (not near or far < near) then
				best, near = body, far
			end
		end
		stand.painted = best and best.line
		local back = Instance.new("Frame")
		back.Name = "Back"
		back.Size = UDim2.fromScale(1, 1)
		back.BorderSizePixel = 0
		back.BackgroundColor3 = Color3.fromHSV((show.stand.count * 0.27) % 1, 0.32, 1)
		back.Parent = stand.canvas
		if best then
			local picture =
				ctx.Critters.Portrait(best.line, Laws.form(best.kg or Laws.NEWBORN_KG), { act = "proud" })
			picture.ZIndex = 2
			picture.Parent = stand.canvas
			-- She knows she is being painted.
			local guest = self.tools.friends:Take(best.line, SECONDS)
			if guest then
				table.insert(show.guests, guest)
				guest.body:Do("proud", { seconds = SECONDS })
				guest.body:LookAt(show.middle)
			end
		end
		show.tiles = {}
		for x = 0, TILES.X - 1 do
			for y = 0, TILES.Y - 1 do
				local tile = Instance.new("Frame")
				tile.Name = "Tile"
				tile.ZIndex = 3
				tile.BorderSizePixel = 0
				tile.BackgroundColor3 = rgb(0xFFF6E3)
				tile.Size = UDim2.fromScale(1 / TILES.X + 0.004, 1 / TILES.Y + 0.004)
				tile.Position = UDim2.fromScale(x / TILES.X, y / TILES.Y)
				tile.Parent = stand.canvas
				table.insert(show.tiles, tile)
			end
		end
		show.stroke = 0
		self:_gather(show, 8, function(body)
			body:LookAt(show.middle)
		end)
	end,
	poke = function(_, show)
		show.stroke = -1
	end,
	step = function(self, show, t)
		local Stage = self.ctx.Stage
		-- Stroke by stroke, in no order anybody understands.
		local due = math.floor(t / (SECONDS - 2.5) * TILES.X * TILES.Y)
		if #show.tiles > 0 and (TILES.X * TILES.Y - #show.tiles < due or show.stroke < 0) then
			show.stroke = show.stroke + 1
			local tile = table.remove(show.tiles, (show.stroke * 7) % #show.tiles + 1)
			tile:Destroy()
			if #show.tiles % 3 == 0 then
				Stage.Fx:Burst("paint", show.stand.board.Position, {
					size = 0.7,
					colour = Color3.fromHSV((t * 0.37) % 1, 0.7, 1),
				})
				Stage.Sound:Play(
					"bubble",
					{ at = show.middle, pitch = 1.1 + (#show.tiles % 5) * 0.08, volume = 0.5 }
				)
			end
			if #show.tiles == 0 then
				Stage.Sound:Play("great", { at = show.middle })
				Stage.Fx:Burst("stars", show.stand.board.Position, { size = 1.5 })
				self:_each(show, function(body)
					body:Do("cheer")
				end)
			end
		end
	end,
	stop = function(_, show)
		for _, tile in show.tiles do
			tile:Destroy()
		end
	end,
}

-- ─── 7. Film City: ten seconds of 1930 ───────────────────────────────────────────────

SHOWS.film = {
	icon = "camera",
	parts = function(self, stand)
		stand.reels = {}
		for index, side in { -1, 1 } do
			local at = CFrame.new(0, 7.7 + 0.5 * index, side * 1.45) * CFrame.Angles(0, math.pi / 2, 0)
			stand.reels[index] =
				{ at = at, thing = self:_part(stand, "film/keepsake_reel", at, { shadow = false }) }
		end
	end,
	start = function(self, show)
		show.light = self.ctx.Stage.Light:Push("Ranch.film", {
			colour = -1,
			contrast = 0.24,
			grain = 1,
			vignette = 0.6,
			tint = rgb(0xFFF3DC),
		}, 0.25)
		self.ctx.Stage.Sound:Play("ratchet", { at = show.middle })
		show.gag = 1.6
		show.number = 0
		self:_gather(show, 9, function(body)
			body:Do("wave")
		end)
	end,
	poke = function(_, show)
		show.gag = 0
	end,
	step = function(self, show, t, dt)
		for index, reel in show.stand.reels do
			reel.thing:PivotTo(self.plot * show.stand.at * reel.at * CFrame.Angles(0, 0, t * (6 + index)))
		end
		show.gag -= dt
		if show.gag <= 0 and t < SECONDS - 1 then
			-- One after the other falls over the one before: it was funny in 1930 and it still is.
			show.gag = 1.1
			show.number += 1
			self:_each(show, function(body, index)
				if (index + show.number) % 2 == 0 then
					body:Do(({ "tumble", "bump", "trick", "sneeze" })[(show.number + index) % 4 + 1])
				else
					body:Do("hop")
				end
			end)
			self.ctx.Stage.Sound:Play(if show.number % 2 == 0 then "honk" else "bounce", {
				at = show.middle,
				pitch = 0.9 + 0.1 * (show.number % 4),
			})
		end
	end,
	stop = function(_, show)
		show.light:Release(0.5)
	end,
}

-- ─── 8. Fluff Peaks: the bed ─────────────────────────────────────────────────────────

SHOWS.fluff = {
	icon = "cloud",
	start = function(self, show)
		show.light = self.ctx.Stage.Light:Push("Ranch.nap", {
			exposure = -0.45,
			tint = rgb(0xCFD6FF),
			bloom = 0.8,
		}, 2)
		self.ctx.Stage.Sound:Play("yawn", { at = show.middle, pitch = 0.8 })
		show.snore = 2.2
		self:_gather(show, 5, function(body, index)
			body:Do("yawn", { seconds = 1.2 }):Then(function(yawn)
				if not yawn.Cut and self.Show == show and not body.gone then
					body:Do(if index % 2 == 0 then "sleep" else "curl")
				end
			end)
		end)
	end,
	poke = function(self, show)
		self.ctx.Stage.Fx:Burst("feathers", show.middle, { size = 1.5 })
	end,
	step = function(self, show, t, dt)
		local Stage = self.ctx.Stage
		show.stand.thing:PivotTo(self.plot * show.stand.at * CFrame.new(0, 0.3 + 0.3 * math.sin(t * 1.6), 0))
		show.snore -= dt
		if show.snore <= 0 and t < SECONDS - 1.4 then
			show.snore = 1.9
			Stage.Sound:Play("snore", { at = show.middle, volume = 0.7 })
			Stage.Fx:Burst("zzz", show.middle + Vector3.new(0, 3, 0), { size = 1.4 })
			self:_each(show, function(body, index)
				if index % 2 == math.floor(t) % 2 then
					Stage.Fx:Burst("zzz", body:Anchor("head"), { size = math.max(0.6, body.height / 5) })
				end
			end)
		end
	end,
	stop = function(self, show)
		-- The bed sneezes, and everybody is wide awake.
		show.light:Release(0.8)
		show.stand.thing:PivotTo(self.plot * show.stand.at)
		self.ctx.Stage.Sound:Play("sneeze", { at = show.middle, pitch = 0.9 })
		self.ctx.Stage.Fx:Burst("feathers", show.middle + Vector3.new(0, 2, 0), { size = 3 })
		self:_each(show, function(body)
			body:Do("jump", { to = body.place.Position, height = 4, seconds = 0.6 })
		end)
	end,
}

-- ─── 9. The Moon: nobody weighs anything ─────────────────────────────────────────────

SHOWS.moon = {
	icon = "moon",
	start = function(self, show)
		show.light = self.ctx.Stage.Light:Push("Ranch.moon", {
			exposure = -0.5,
			tint = rgb(0xD4DDFF),
			stars = 1,
			top = rgb(0x0B1030),
			high = rgb(0x1D2659),
			low = rgb(0x4A5BA8),
			ground = rgb(0x26306B),
			air = rgb(0x4A5BA8),
			wash = 0.9,
			sunGlow = 0,
			sunSize = 0,
		}, 0.8)
		workspace.Gravity = GRAVITY * 0.14
		show.hop = 0.3
		self.ctx.Stage.Sound:Play("whoosh", { at = show.middle, pitch = 0.5 })
		self:_gather(show, 7, function() end)
	end,
	poke = function(_, show)
		show.hop = 0
	end,
	step = function(self, show, t, dt)
		show.hop -= dt
		if show.hop <= 0 and t < SECONDS - 3 then
			show.hop = 3.1
			self:_each(show, function(body, index)
				body:Do("jump", { to = show.spots[body], height = 7 + (index * 4) % 9, seconds = 2.7 })
			end)
			local root = self:_with(show, 30)
			if root then
				lift(root, 27)
			end
			self.ctx.Stage.Fx:Burst("stars", show.middle, { size = 2 })
			self.ctx.Stage.Sound:Play("bubble", { at = show.middle, pitch = 0.5 })
		end
	end,
	stop = function(_, show)
		workspace.Gravity = GRAVITY
		show.light:Release(1)
	end,
}

-- ─── Standing there ──────────────────────────────────────────────────────────────────

function Keepsakes:_stand(place: number)
	local world = Worlds.List[place]
	local show = world and SHOWS[world.id]
	if not show then
		return
	end
	local at = Marks.At(place)
	local stand: any = { place = place, at = at, id = world.id, parts = {}, count = 0 }
	stand.thing = self:_part(stand, world.id .. "/keepsake", CFrame.identity, nil)
	if show.parts then
		show.parts(self, stand)
	end
	stand.stop = self.ctx.UI.Touch({
		Name = "Keepsake_" .. world.id,
		At = (self.plot * at * CFrame.new(0, 2.6, 0)).Position,
		Size = 6.5,
		Far = 90,
		Near = 12,
		Icon = show.icon,
		Do = function()
			self:Touch(place)
		end,
	})
	self.stands[place] = stand
	return stand
end

function Keepsakes:Pages(list: { number })
	local new = self.known ~= nil
	for _, place in list do
		if place <= #Worlds.List and not self.stands[place] then
			local stand = self:_stand(place)
			if stand and new then
				-- The page was finished just now: it drops from the sky.
				local at = (self.plot * stand.at).Position
				self.ctx.Stage.Fx:Burst("birth", at + Vector3.new(0, 3, 0), { size = 2 })
				self.ctx.Stage.Fx:Wave(at, { size = 2 })
				self.ctx.Stage.Sound:Play("great", { at = at })
			end
		end
	end
	self.known = true
end

function Keepsakes:Touch(place: number)
	local stand = self.stands[place]
	local Flight = self.ctx:Get("Flight")
	if not stand or Flight and Flight:Busy() then
		return
	end
	local Stage = self.ctx.Stage
	local kind = SHOWS[stand.id]
	local middle = (self.plot * stand.at * CFrame.new(0, 3, 0)).Position
	Stage.Buzz("light")
	Stage.Sound:Play("pop", { at = middle })
	local show = self.Show
	if show and show.stand == stand then
		if kind.poke then
			kind.poke(self, show)
		end
		return
	end
	self:End()
	for _, guest in self.late or {} do
		guest.Give() -- they come along to the next one
	end
	stand.count += 1
	show = { place = place, stand = stand, t = 0, middle = middle, guests = {}, spots = {}, kind = kind }
	self.Show = show
	Stage.Fx:Burst("stars", middle, { size = 1.4 })
	kind.start(self, show)
end

function Keepsakes:End()
	local show = self.Show
	if not show then
		return
	end
	self.Show = nil
	if show.kind.stop then
		show.kind.stop(self, show)
	end
	self.late = show.guests
	for _, guest in show.guests do
		-- A last hop is allowed; then she goes home.
		guest.till = math.min(guest.till, self.tools.friends.time + 1.2)
	end
end

function Keepsakes:Step(dt: number, me: Vector3?)
	self.me = me
	local show = self.Show
	if not show then
		return
	end
	show.t += dt
	if show.kind.step then
		show.kind.step(self, show, show.t, dt)
	end
	if show.t >= SECONDS or not me and show.t > 0.5 then
		self:End()
	end
end

function Keepsakes:Destroy()
	self:End()
	for _, stand in self.stands do
		stand.stop()
		if stand.board then
			stand.board:Destroy()
		end
	end
	self.stands = {}
end

return Keepsakes
