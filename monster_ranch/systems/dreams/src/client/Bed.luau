--[[
	Bed: the way in. Stand still among your friends and they get sleepy: after a while the moon hangs over your head, a tap, and they fall
	asleep in a heap. The bubble of their dream stands there as long as they sleep; whoever else comes by can jump in.
	On my own ranch it is the dream of the week, a star instead of the moon, and around the heap stand the lamps of my friends (World/Lamps).

	  Bed.new(ctx, { fall = fn(ids, week), enter = fn(id) }) -> bed
	  bed:Step(dt, dreaming)      dreaming = am I in a dream?
	  bed:Sync(open)              global.Dreams.open: a bubble for every dream near (row.bed = { x, y, z })
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Opening = require(ReplicatedStorage.Content.Opening)
local Config = require(ReplicatedStorage.Systems.Dreams.Config)
local Lamps = require(script.Parent.World.Lamps)

local Bed = {}
Bed.__index = Bed

local V3 = Vector3.new
local SLEEPY = 4 -- seconds of standing still
local MOVED = 1.5 -- studs that count as moving
local SEEN = 400 -- studs from me: farther bubbles are not drawn
local WIDE = 13 -- studs, the bubble
local ROOM = 4 -- dreamers in one dream

function Bed.new(ctx: any, doors: any): any
	local self = setmetatable({
		_ctx = ctx,
		_doors = doors,
		_still = 0,
		_last = V3(0, 0, 0),
		_offer = nil,
		_bubbles = {}, -- [dream id] = { part, at, stop }
		_t = 0,
		_lamps = Lamps.new(ctx),
	}, Bed)
	ctx.Bin:Add(function()
		self:_awake()
		for id in table.clone(self._bubbles) do
			self:_burst(id)
		end
	end)
	return self
end

function Bed:_awake()
	if self._offer then
		self._offer()
		self._offer = nil
		self._lamps:Clear()
	end
end

-- Am I at home, with three who could ride it?
function Bed:_week(here: Vector3, team: { string }): boolean
	local Home = self._ctx:Get("Home")
	local site = Home and Home:Mine()
	return site ~= nil
		and site ~= false
		and #team >= #Config.WEEK.holds
		and (site.x - here.X) ^ 2 + (site.z - here.Z) ^ 2 <= Config.WEEK.near ^ 2
end

function Bed:_ask(here: Vector3)
	local ctx = self._ctx
	task.spawn(function()
		local ok, got = ctx.Net:Request("Lamps")
		if not ok or not self._offer then
			return
		end
		local rows = got.lamps
		local mine = ctx.Store:Get("profile.Dreams.week")
		if mine and mine.id == Calendar.week(ctx:Now()) then
			table.insert(rows, #rows // 2 + 1, { user = ctx.Player.UserId, depth = mine.depth })
		end
		self._lamps:Show(rows, here)
	end)
end

function Bed:_burst(id: string)
	local one = self._bubbles[id]
	if one then
		self._bubbles[id] = nil
		if one.stop then
			one.stop()
		end
		one.part:Destroy()
	end
end

function Bed:Sync(open: any)
	for id in table.clone(self._bubbles) do
		if not (open and open[id]) then
			local at = self._bubbles[id].part.Position
			self:_burst(id)
			self._ctx.Stage.Fx:Burst("bubbles", at, { size = 5 })
		end
	end
	for id, row in open or {} do
		if row.bed and not self._bubbles[id] then
			local at = V3(row.bed.x, row.bed.y, row.bed.z)
			local part: any = Instance.new("Part")
			part.Name = "DreamBubble"
			part.Shape = Enum.PartType.Ball
			part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow =
				true, false, false, false, false
			part.Material = Enum.Material.Glass
			part.Color = Color3.fromRGB(214, 190, 255)
			part.Transparency, part.Reflectance = 0.45, 0.15
			part.Size = V3(WIDE, WIDE, WIDE)
			part.Position = at + V3(0, WIDE, 0)
			part.Parent = workspace
			self._bubbles[id] = { part = part, at = at }
		end
	end
	self._open = open
end

-- Friends, and whoever is invited at the dreamer's home: the server says the same.
function Bed:_welcome(row: any): boolean
	local store = self._ctx.Store
	local friends = store:Get("session.Home.friends") or {}
	if (row.asked or {})["u" .. self._ctx.Player.UserId] then
		return true
	end
	for _, user in row.users do
		if friends["u" .. user] then
			return true
		end
	end
	return false
end

function Bed:Step(dt: number, dreaming: boolean)
	local ctx = self._ctx
	self._t += dt
	self._lamps:Step(dt)
	local Mount, Hud = ctx:Get("Mount"), ctx:Get("Hud")
	if not Mount then
		return
	end
	local here = Mount:Place().Position
	for id, one in self._bubbles do
		local row = self._open and self._open[id]
		local near = (one.at - here).Magnitude < SEEN and not dreaming
		one.part.Transparency = if near then 0.45 else 1
		if near then
			local breath = math.sin(self._t * 1.3)
			local wide = WIDE * (1 + breath * 0.05)
			one.part.Size = V3(wide, WIDE * (1 - breath * 0.04), wide)
			one.part.Position = one.at + V3(0, WIDE + breath * 0.6, 0)
		end
		local room = near and row and #row.users < ROOM and self:_welcome(row)
		if room and not one.stop and Hud then
			one.stop = Hud:Offer("dream_" .. id, {
				icon = "bubble",
				x = one.at.X,
				y = one.at.Y,
				z = one.at.Z,
				up = 8,
				reach = 30,
				order = 6,
				fn = function()
					self._doors.enter(id)
				end,
			})
		elseif one.stop and not room then
			one.stop()
			one.stop = nil
		end
	end
	-- Am I standing still, with friends around me?
	if dreaming or Mount:Busy() or (here - self._last).Magnitude > MOVED then
		self._still, self._last = 0, here
		self:_awake()
		return
	end
	self._still += dt
	if self._still < SLEEPY or self._offer or not Hud then
		return
	end
	local now, came = ctx:Now(), ctx.Store:Get("session.Dreams.came")
	if not came or not Opening.open("dreams", now, { day = Calendar.day(now) - came }) then
		return -- hers do not dream yet; into a bubble she may jump all the same
	end
	local Friends = ctx:Get("Friends")
	local team = if Friends then Friends:Team() else {}
	if #team < 2 then
		return -- one alone does not fall asleep in a heap
	end
	for _, id in team do
		local pal = Friends:Body(Friends:Key(id))
		if pal and pal.Do then
			pal:Do("yawn")
		end
	end
	local week = self:_week(here, team)
	self._offer = Hud:Offer("dream", {
		icon = if week then "star" else "moon",
		x = here.X,
		y = here.Y,
		z = here.Z,
		up = 6,
		reach = 12,
		order = -5, -- whatever else is here comes first
		fn = function()
			self._doors.fall(Friends:Team(), week)
		end,
	})
	if week then
		self:_ask(here)
	end
end

return Bed
