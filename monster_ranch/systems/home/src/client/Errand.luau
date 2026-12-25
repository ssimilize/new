--# selene: allow(mixed_table)
--[[
	Errand: what is still missing for something she would like to build, and where one finds it. It is never told in words: the thing itself is on the
	card (Bar) and at the board (World/Sign), and a touch sends her off: a pin stands at the nearest one until there is enough of it, then at home.

		local errand = Errand.new(ctx, home = fn() -> Vector3?)
		errand:Lacks(stars, stuff, n) -> { kind = "stuff" | "star", id, have, need } | nil      reads Live; what is missing first
		errand:For(id, stars, stuff, n)       off she goes. The same once more: never mind
		errand:Step(dt, at)                   four times a second is enough
		errand:Done(id?)                      she has it, or has the hammer out
		errand.Now                            Live: false | { id, lack }        errand.Place -> { x, z } | nil, for the light on her shoulder
		errand.Wish                           Live: false | id: what it was all for, until it is made
		Errand.icon(lack) -> name in UI.Icons      Errand.crumb(stuff) -> recipe
]]

local replicated = game:GetService("ReplicatedStorage")
local Lands = require(replicated.Content.Lands)
local Live = require(replicated.Packages.Live)

local Errand = {}
Errand.__index = Errand

local LOOK = 0.5
local LASTS = 600 -- seconds: then she has other things in mind
local RINGS = 14 -- squares of crumbs around her
local SEEN = 58 -- studs: from there on she would see one that lies there (crumbs, Config.SEE)
local HOME = 45 -- studs from the middle of her ranch: she is there with all of it
local CLOSE = 6 -- so near to a task she has found it

local HAS = { toon = true, plush = true, jelly = true } -- lands whose crumb has a shape of its own (crumbs/shared/Kit)
local LAND: { [string]: string } = {}
for _, land in Lands.List do
	LAND[land.stuff] = land.id
end

function Errand.crumb(stuff: string): string
	local land = LAND[stuff]
	return (if HAS[land] then land else "toon") .. "/stuff_bit"
end

function Errand.icon(lack: any): string
	return if lack.kind == "star"
		then "star"
		elseif lack.id == "plush" then "home_wool"
		elseif lack.id == "jelly" then "home_cube"
		else "home_drop"
end

local function pictures(UI: any)
	local gloss = { "cap", -12, 2, -8, -10, 4, c = 2, line = false, flat = true }
	UI.Icons.home_drop = UI.Icons.home_drop
		or {
			"steel",
			{
				{ "blob", { 0, -44, 15, -16, 29, 8, 27, 28, 12, 42, -12, 42, -27, 28, -29, 8, -15, -16 } },
				gloss,
			},
		}
	UI.Icons.home_wool = UI.Icons.home_wool
		or {
			"coral",
			{
				{ "disc", 0, 0, 38 },
				{ "arc", -14, -18, 34, 20, 100, 5, c = 3, line = false },
				{ "arc", -20, -26, 52, 25, 85, 5, c = 3, line = false },
				{ "cap", 26, 30, 44, 38, 5 },
			},
		}
	UI.Icons.home_cube = UI.Icons.home_cube or { "leaf", { { "box", 0, 2, 70, 66, 18 }, gloss } }
end

function Errand.new(ctx: any, home: () -> Vector3?): any
	pictures(ctx.UI)
	return setmetatable({
		ctx = ctx,
		home = home,
		Now = Live.Value(false),
		Wish = Live.Value(false),
		Place = nil,
		look = 0,
		skip = {},
	}, Errand)
end

function Errand:Lacks(stars: number, stuff: string?, n: number?): any
	local ctx = self.ctx
	local bag = ctx:Use("profile.Bag.stuff")() or {}
	local have = stuff and bag[stuff] or 0
	if stuff and have < (n or 0) then
		return { kind = "stuff", id = stuff, have = have, need = n }
	end
	local mine = (ctx:Use("profile.Bag.star")() or {}).all or 0
	return if mine < stars then { kind = "star", id = "all", have = mine, need = stars } else nil
end

function Errand:For(id: string, stars: number, stuff: string?, n: number?)
	local now = self.want
	self:Done()
	if now and now.id == id then
		return
	end
	self.want = { id = id, stars = stars, stuff = stuff, n = n, till = os.clock() + LASTS }
	self.skip, self.look, self.leads = {}, 0, true
	self.Wish(id)
	self.ctx.Stage.Sound:Play("ready", {})
end

function Errand:Done(id: string?)
	if not self.want or id and self.want.id ~= id then
		return
	end
	self:_end()
	self.Wish(false)
end

function Errand:_end()
	self.want, self.Place = nil, nil
	self:_mark(nil)
	self.Now(false)
end

-- The nearest crumb of this stuff: of those that lie before her eyes, else where the next ones must be.
function Errand:_crumb(at: Vector3, stuff: string): any
	local ctx = self.ctx
	local Crumbs, module = ctx:Get("Crumbs"), replicated.Systems:FindFirstChild("Crumbs")
	if not Crumbs or not module then
		return nil
	end
	local Where = require(module.Rules) :: any
	local best, near = nil, math.huge
	local lies = {}
	local function far(crumb: any): number
		return math.sqrt((crumb.x - at.X) ^ 2 + (crumb.z - at.Z) ^ 2)
	end
	for _, crumb in Crumbs:Lying() do
		lies[string.format("%d_%d", crumb.x, crumb.z)] = true
		if crumb.stuff == stuff and far(crumb) < near then
			best, near = crumb, far(crumb)
		end
	end
	if best then
		return best
	end
	local day = Where.day(ctx:Now())
	local cx, cz = Where.cell(at.X, at.Z)
	for ring = 0, RINGS do
		for x = -ring, ring do
			for z = -ring, ring do
				if math.max(math.abs(x), math.abs(z)) == ring then
					local crumb = Where.at(cx + x, cz + z, day)
					if crumb and crumb.stuff == stuff and (not Lands.open or Lands.open(crumb.land)) then
						local key, off = string.format("%d_%d", crumb.x, crumb.z), far(crumb)
						if off < SEEN and not lies[key] then
							self.skip[key] = true -- somebody has been quicker, or she has had it
						end
						if not self.skip[key] and off < near then
							best, near = crumb, off
						end
					end
				end
			end
		end
		if best then
			return best
		end
	end
	self.skip = {}
	return nil
end

-- Stars are paid for whatever one plays: the nearest that is awake and has not paid her today.
function Errand:_task(at: Vector3): any
	local Store = self.ctx.Store
	local done, day = Store:Get("profile.Tasks.done") or {}, Lands.DAY and self.ctx:Now() // 86400
	local best, near = nil, math.huge
	for id, row in Store:Get("global.Tasks.open") or {} do
		if row.x and row.z and not row.till and done[id] ~= day and not self.skip[id] then
			local far = math.sqrt((row.x - at.X) ^ 2 + (row.z - at.Z) ^ 2)
			if far < CLOSE then
				self.skip[id] = true
			elseif far < near then
				best, near = row, far
			end
		end
	end
	return best
end

function Errand:_mark(spot: any, icon: string?)
	local old = self.mark
	if old and spot and old.x == spot.x and old.z == spot.z and old.icon == icon then
		return
	end
	if old then
		self.mark = nil
		old.gone()
	end
	local Hud = self.ctx:Get("Hud")
	if spot and Hud then
		self.mark = {
			x = spot.x,
			z = spot.z,
			icon = icon,
			gone = Hud:Mark("home.errand", { icon = icon, x = spot.x, z = spot.z, up = 6, order = 6 }),
		}
	end
end

function Errand:Step(dt: number, at: Vector3?)
	local want = self.want
	self.look -= dt
	if not want or not at or self.look > 0 then
		return
	end
	self.look = LOOK
	if os.clock() > want.till then
		self:Done()
		return
	end
	local lack = Live.Untrack(function()
		return self:Lacks(want.stars, want.stuff, want.n)
	end)
	local spot, icon
	if not lack then -- there is enough: home
		local home = self.home()
		spot, icon = home and { x = home.X, z = home.Z }, "home"
		if home and ((home - at) * Vector3.new(1, 0, 1)).Magnitude < HOME then
			self.ctx.Stage.Sound:Play("unlock", {})
			self:_end()
			return
		end
	else
		spot = if lack.kind == "stuff" then self:_crumb(at, lack.id) else self:_task(at)
		icon = Errand.icon(lack)
	end
	if want.got and (not lack or lack.kind ~= want.got.kind or lack.have > want.got.have) then
		self.ctx.Stage.Sound:Play(if lack then "tick" else "unlock", {})
	end
	want.got = lack
	self.Place = spot
	self:_mark(spot, icon)
	self.Now({ id = want.id, lack = lack or false })
	local Story = self.ctx:Get("Story")
	if spot and self.leads and Story and Story.Lead then -- the yellow light on her shoulder flies ahead, once
		self.leads = not Story:Lead(spot.x, spot.z)
	end
end

return Errand
