--[[
	Dye, client: what one does and sees with what the dye tub makes (server/Dye.luau, shared/Dye.luau).

	  dye         at the washing line, riding: a drop over her, tapped the monster wears the colour. Everybody sees it wherever it
	              runs or works
	  paint       near a wild one, riding: tapped, her monster wears stripes and struts, the wild one starts
	  fountain    who runs into a great one is splashed: colours, and a trail of paint behind her
	  hillcolour  at the great one in her yard: tapped, meadows and trees of the new colour grow along the fence and petals fall

		local dye = Dye.new(ctx, ranches = fn() -> { { user, yard, crew } }, line = fn() -> my Line | nil)
		dye:Look(at)      four times a second      dye:Step(dt)      every frame      dye:Destroy()
]]
local replicated = game:GetService("ReplicatedStorage")
local HomeConfig = require(replicated.Systems.Home.Config)
local Things = require(replicated.Systems.Home.Things)
local Config = require(replicated.Systems.Work.Config)
local Rules = require(replicated.Systems.Work.Dye)
local Press = require(script.Parent.Press)

local Dye = {}
Dye.__index = Dye

local FACE, FOUNTAIN, HILL = "toon/dyed_face", "made_fountain", "made_hillcolour"
local SEEN = 400 -- studs: so far one sees what grows on a ranch
local TRAIL, PAINTS = 0.3, { 0xFF4F6D, 0xFFD23F, 0x37B4FF, 0x63D94A } -- seconds between two prints; the fountain's four colours
local PETALS = { pink = 0xFF7EC2, lilac = 0xB58CFF, orange = 0xFF8A3D }
local ICON = { dye = "drop", paint = "flame", hillcolour = "rainbow" }

function Dye.new(ctx: any, ranches: () -> { any }, line: () -> any): any
	return setmetatable({
		ctx = ctx,
		ranches = ranches,
		line = line,
		worn = {}, -- [critter] = the coat it wore before, or false
		stripes = {}, -- [critter] = { off, high }
		faces = {}, -- [u<id>] = till of the face that has been shown off
		splashed = {}, -- [u<id>] = till of the fountain's colours that have been seen
		gardens = {}, -- [u<id>] = { look, plot, things = { { spot, thing } } }
		fountains = {},
		clock = 0,
		wet = 0,
		print = 0,
		painted = 0,
		petals = 0,
	}, Dye)
end

function Dye:_me(): CFrame?
	local Mount = self.ctx:Get("Mount")
	return Mount and Mount:Place()
end

local function user(name: string): number?
	return tonumber(string.sub(name, 2))
end

-- ─── Colours ─────────────────────────────────────────────────────────────────────────

function Dye:_colours()
	local ctx = self.ctx
	local all = ctx.Store:Get("global.Work.dyes") or {}
	local keys, wanted = {}, {}
	for name, row in all do
		if row and row.key then
			keys[row.key] = row.coat
		end
		-- somebody has run through the fountain just now
		if row and row.trail and self.splashed[name] ~= row.till then
			self.splashed[name] = row.till
			local Mount = ctx:Get("Mount")
			local body = Mount and Mount:Body(user(name))
			if body and not body.gone then
				ctx.Stage.Fx:Burst("splash", body.place.Position + Vector3.new(0, 3, 0), { size = 2 })
			end
		end
	end
	if next(keys) ~= nil then
		Press.bodies(ctx, self.ranches, keys, function(critter, key)
			wanted[critter] = keys[key]
		end)
	end
	for critter, was in table.clone(self.worn) do
		if critter.gone then
			self.worn[critter] = nil
		elseif not wanted[critter] then
			critter:Coat(was or nil)
			self.worn[critter] = nil
		end
	end
	for critter, coat in wanted do
		if self.worn[critter] == nil then
			self.worn[critter] = critter.coat and critter.coat.id or false
			critter:Coat(coat, true)
		elseif not critter.coat or critter.coat.id ~= coat then
			critter:Coat(coat)
		end
	end
end

-- ─── War paint ───────────────────────────────────────────────────────────────────────

function Dye:_startle(name: string, row: any)
	local ctx = self.ctx
	local Mount, Wild = ctx:Get("Mount"), ctx:Get("Wild")
	local mine = Mount and Mount:Body(user(name))
	if mine and not mine.gone then
		mine:Do("proud")
		ctx.Stage.Sound:Play("charge", { at = mine.place.Position, pitch = 0.8 })
	end
	local other = Wild and Wild:Body(row.wild)
	if other and not other.gone then
		other:Do("shake")
		other:Squash(-0.3)
		ctx.Stage.Fx:Burst("dust", other.place.Position, { size = 1.5 })
	end
end

function Dye:_stripes()
	local ctx = self.ctx
	local Mount = ctx:Get("Mount")
	local wanted = {}
	for name, row in ctx.Store:Get("global.Work.faces") or {} do
		local body = row and Mount and Mount:Body(user(name))
		if body and not body.gone then
			wanted[body] = true
			if self.faces[name] ~= row.till then
				self.faces[name] = row.till
				self:_startle(name, row)
			end
		end
	end
	for critter, one in table.clone(self.stripes) do
		if not wanted[critter] or critter.gone or math.abs(critter.height - one.high) > 0.3 then
			one.off()
			self.stripes[critter] = nil
		end
	end
	if not ctx.World.Kit:Has(FACE) then
		return
	end
	for critter in wanted do
		if not self.stripes[critter] then
			local high = critter.height
			local at = CFrame.new(0, 0.06 * high, -0.04 * high) * CFrame.Angles(0, math.pi, 0)
			local off = Press.hang(ctx, critter, FACE, "mouth", math.max(0.15, high * 0.13), at)
			self.stripes[critter] = { off = off, high = high }
		end
	end
end

-- ─── The hill's colour ───────────────────────────────────────────────────────────────

function Dye:_clear(name: string)
	for _, one in self.gardens[name].things do
		self.ctx.World.Kit:Drop(one.thing)
	end
	self.gardens[name] = nil
end

-- Where on the ground a spot of the garden lies.
function Dye:_on(plot: CFrame, spot: any): CFrame
	local Land = self.ctx:Get("Land")
	local flat = plot * CFrame.new(spot.x, 0, spot.z) * CFrame.Angles(0, spot.turn, 0)
	local at = flat.Position
	return flat.Rotation + Vector3.new(at.X, if Land then Land:Height(at.X, at.Z) else at.Y, at.Z)
end

function Dye:_grow(yard: any, look: string): { any }
	local Kit = self.ctx.World.Kit
	local things = {}
	for _, spot in Rules.garden() do
		local recipe = "toon/dyed_" .. look .. (if spot.tree then "_tree" else "")
		if Kit:Has(recipe) then
			local scale = if spot.tree then 1.6 else 1.3
			local options = { parent = yard.folder, shadow = false, scale = scale }
			table.insert(things, { spot = spot, thing = Kit:Put(recipe, self:_on(yard.plot, spot), options) })
		end
	end
	return things
end

function Dye:_gardens(me: CFrame?, dt: number)
	local all = self.ctx.Store:Get("global.Work.hills") or {}
	local at = me and me.Position
	local seen, over = {}, nil
	for _, one in self.ranches() do
		local name, yard = "u" .. one.user, one.yard
		local n = all[name]
		local look = n and Config.DYE.hill.looks[n]
		if look and yard.plot then
			local far = if at then ((yard.plot.Position - at) * Vector3.new(1, 0, 1)).Magnitude else 0
			if far < SEEN then
				seen[name] = true
				local garden = self.gardens[name]
				if garden and garden.look ~= look then
					self:_clear(name)
					garden = nil
				end
				if not garden then
					self.gardens[name] = { look = look, plot = yard.plot, things = self:_grow(yard, look) }
				elseif garden.plot ~= yard.plot then -- a ranch may walk, or lie down somewhere else
					garden.plot = yard.plot
					for _, grown in garden.things do
						grown.thing:PivotTo(self:_on(yard.plot, grown.spot))
					end
				end
				if at and far < HomeConfig.FENCE then
					over = look
				end
			end
		end
	end
	for name in table.clone(self.gardens) do
		if not seen[name] then
			self:_clear(name)
		end
	end
	-- the sky over her home: petals of the colour, while somebody stands under them
	self.petals -= dt
	if over and at and self.petals <= 0 then
		self.petals = 2
		self.ctx.Stage.Fx:Burst("petals", at + Vector3.new(0, 14, 0), {
			size = 2.5,
			colour = Color3.new(
				PETALS[over] // 65536 / 255,
				PETALS[over] // 256 % 256 / 255,
				PETALS[over] % 256 / 255
			),
		})
	end
end

-- ─── What could be done here ─────────────────────────────────────────────────────────

local function flat(a: Vector3, b: Vector3): number
	return ((a - b) * Vector3.new(1, 0, 1)).Magnitude
end

-- The great one with the new colour in my yard, if she is beside it: where it stands.
function Dye:_hill(at: Vector3): Vector3?
	if self.ctx.Store:Get("profile.Work.hill") ~= "fresh" then
		return nil
	end
	for _, one in self.ranches() do
		if one.user == self.ctx.Player.UserId then
			local yard = one.yard
			for slot, spot in yard.want or {} do
				local drawn = spot.recipe == HILL and yard:Drawn(slot) or 0
				if drawn >= 2 then
					local there = yard:Frame(spot).Position
					if flat(there, at) < HomeConfig.ROUND[drawn + 1] + Config.DYE.hill.beyond then
						return there
					end
				end
			end
		end
	end
	return nil
end

-- what, where the picture floats, which wild one
function Dye:_find(me: CFrame): (string?, (() -> Vector3)?, string?)
	local ctx, at = self.ctx, me.Position
	local there = self:_hill(at)
	if there then
		return "hillcolour", function()
			return there + Vector3.new(0, 12, 0)
		end
	end
	local Mount = ctx:Get("Mount")
	local key = Mount:Lead()
	if not key or (Mount.Afoot and Mount:Afoot()) then
		return nil, nil
	end
	local have = ctx.Store:Get("profile.Work.line") or {}
	local me_ = "u" .. ctx.Player.UserId
	local line = self.line()
	if (have.dye or 0) > 0 and line and flat(line:Middle(), at) < Config.LINE.near then
		local dyed = ctx.Store:Get("global.Work.dyes." .. me_)
		if not (dyed and dyed.key == key and not dyed.trail) then
			return "dye",
				function()
					local now = self:_me() or me
					return now.Position + Vector3.new(0, 11, 0)
				end
		end
	end
	local Wild = ctx:Get("Wild")
	if (have.paint or 0) > 0 and Wild and not ctx.Store:Get("global.Work.faces." .. me_) then
		local wild = Wild:Near(at, Config.DYE.face.near)[1]
		if wild then
			local function above(): Vector3
				local critter = Wild:Body(wild.key)
				if critter and not critter.gone then
					return critter.place.Position + Vector3.new(0, critter.height + 2, 0)
				end
				return Vector3.new(wild.x, at.Y + 8, wild.z)
			end
			return "paint", above, wild.key
		end
	end
	return nil, nil
end

function Dye:_quiet()
	if self.offer then
		self.offer.stop()
		self.offer = nil
	end
end

-- quiet = nothing was tapped: a refusal is not worth a word
function Dye:_use(what: string, quiet: boolean?)
	if self.busy then
		return
	end
	self.busy = true
	task.spawn(function()
		local ok, news = self.ctx.Net:Request("Use", { what = what })
		self.busy = false
		if not ok then
			if not quiet then
				self.ctx.UI.Toast({ Text = tostring(news), Icon = ICON[what], Kind = "bad" })
			end
			return
		end
		self.ctx.Stage.Buzz("medium")
		local me = self:_me()
		if me then
			self.ctx.Stage.Sound:Play(
				if what == "hillcolour" then "proud" else "splash",
				{ at = me.Position }
			)
			self.ctx.Stage.Fx:Burst("confetti", me.Position + Vector3.new(0, 5, 0), { size = 1.2 })
		end
	end)
end

function Dye:_offers(me: CFrame?)
	local Hud, Mount = self.ctx:Get("Hud"), self.ctx:Get("Mount")
	local what, over, which = nil, nil, nil
	if me and Hud and Mount and not self.busy and not Mount:Busy() then
		what, over, which = self:_find(me)
	end
	local key = what and what .. (which or "")
	if (self.offer and self.offer.key) == key then
		return
	end
	self:_quiet()
	if what and over then
		self.offer = {
			key = key,
			stop = self.prompts:Offer(Hud, "work.dye", {
				icon = ICON[what],
				at = over,
				reach = HomeConfig.ROUND[4] + Config.DYE.hill.beyond,
				order = if what == "hillcolour" then 2 else 1,
				fn = function()
					self:_use(what)
				end,
			}),
		}
	end
end

-- ─── Fountains ───────────────────────────────────────────────────────────────────────

function Dye:_findFountains()
	local list, Land = {}, self.ctx:Get("Land")
	for _, one in self.ranches() do
		local yard = one.yard
		for slot, spot in yard.want or {} do
			if spot.recipe == FOUNTAIN and yard:Drawn(slot) >= 2 then
				local at = yard:Frame(spot).Position
				table.insert(list, {
					x = at.X,
					y = if Land then Land:Height(at.X, at.Z) else at.Y,
					z = at.Z,
					scale = Things.scale(Things.get(FOUNTAIN) :: any, yard:Drawn(slot)),
				})
			end
		end
	end
	self.fountains = list
end

function Dye:_soak()
	local me = self:_me()
	if not me or self.busy or self.clock < self.wet then
		return
	end
	local at = me.Position
	for _, one in self.fountains do
		if
			Rules.fountain(at.X - one.x, at.Z - one.z, at.Y - one.y, one.scale)
			and not self.ctx:Get("Mount"):Busy()
		then
			self.wet = self.clock + Config.DYE.fountain.again
			self:_use("fountain", true)
			return
		end
	end
end

-- Prints behind everybody who has been through one, while they move.
function Dye:_trail()
	local ctx = self.ctx
	local Mount = ctx:Get("Mount")
	if not Mount or not Mount.Seen then
		return
	end
	for name, row in ctx.Store:Get("global.Work.dyes") or {} do
		local seen = row and row.trail and Mount:Seen(user(name))
		if seen and seen.speed > 6 then
			self.painted += 1
			local tone = PAINTS[self.painted % #PAINTS + 1]
			ctx.Stage.Fx:Burst("paint", seen.at + Vector3.new(0, 0.2, 0), {
				size = math.clamp(seen.tall / 10, 0.35, 2),
				colour = Color3.fromRGB(tone // 65536, tone // 256 % 256, tone % 256),
			})
		end
	end
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

function Dye:Look(at: Vector3?)
	local me = at and self:_me()
	self:_colours()
	self:_stripes()
	self:_findFountains()
	self:_gardens(self:_me(), 0.25)
	self:_offers(me)
end

function Dye:Step(dt: number)
	self.clock += dt
	if #self.fountains > 0 then
		self:_soak()
	end
	self.print -= dt
	if self.print <= 0 then
		self.print = TRAIL
		self:_trail()
	end
end

function Dye:Destroy()
	self:_quiet()
	for critter, was in table.clone(self.worn) do
		if not critter.gone then
			critter:Coat(was or nil)
		end
		self.worn[critter] = nil
	end
	for critter, one in table.clone(self.stripes) do
		one.off()
		self.stripes[critter] = nil
	end
	for name in table.clone(self.gardens) do
		self:_clear(name)
	end
end

return Dye
