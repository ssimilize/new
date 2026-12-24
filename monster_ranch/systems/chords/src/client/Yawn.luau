--[[
	Yawn, client: the bubble from mouth to mouth, the ring that shows how far a yawn reaches, and a pin over the one that never sleeps.
	Everything follows from the row in global.Chords.yawns and the clock (shared/Yawn).

		local yawns = Yawn.new(ctx)        yawns:Step(dt)       yawns:Clear()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Rules = require(ReplicatedStorage.Systems.Chords.Yawn)

local Yawn = {}
Yawn.__index = Yawn

local SEES = 700 -- studs: farther away nothing is drawn
local MINE = 330 -- so near to it her pin shows
local HINT = 1.2 -- seconds in a gap in the wrong size, once it has faded: then a finger shows the right one
local LILAC, GOLD = Color3.fromRGB(196, 172, 255), Color3.fromRGB(255, 214, 90)
local V3 = Vector3.new

function Yawn.new(ctx: any): any
	return setmetatable({ ctx = ctx, seen = {}, time = 0 }, Yawn)
end

-- Its mouth, and how tall it is.
function Yawn:_mouth(who: any): (Vector3, number, any)
	local ctx = self.ctx
	local critter = nil
	if who.user then
		critter = ctx:Get("Mount"):Body(who.user)
	elseif string.sub(who.key, 1, 2) == "w_" then
		local Wild = ctx:Get("Wild")
		local row = Wild:Row(who.key)
		critter = Wild:Body(who.key)
		if row and not critter then
			return V3(row.x, row.y + 0.8 * row.studs, row.z), row.studs, nil
		end
	else
		critter = ctx:Get("Friends"):Body(who.key)
	end
	if critter and critter.place then
		local head = critter.place * critter:Local("head").Position
		return head + critter.place.LookVector * 0.35 * critter.height, critter.height, critter
	end
	local Land = ctx:Get("Land")
	return V3(who.x, Land:Height(who.x, who.z) + 5, who.z), 8, nil
end

local function gone(self: any, id: string)
	local view = self.seen[id]
	self.seen[id] = nil
	if view.thing then
		view.thing:Destroy()
	end
	if view.pin then
		view.pin()
	end
	if view.finger then
		view.finger()
	end
end

function Yawn:Clear()
	for id in table.clone(self.seen) do
		gone(self, id)
	end
end

-- The ground around a yawner lights up as far as its yawn reaches.
local function ring(self: any, at: Vector3, size: number, good: boolean)
	self.ctx.Stage.Fx:Burst("ring", at, {
		size = Rules.reach(size) / 5,
		colour = if good then GOLD else LILAC,
		normal = V3(0, 1, 0),
	})
end

local function began(self: any, view: any, row: any)
	local Sound, Fx = self.ctx.Stage.Sound, self.ctx.Stage.Fx
	local from, tall, critter = self:_mouth(row.from)
	local feet = V3(from.X, self.ctx:Get("Land"):Height(from.X, from.Z) + 0.4, from.Z)
	view.scale = 0
	if row.phase == "yawn" then
		Sound:Play("yawn", { at = from, pitch = math.clamp(1.5 - 0.17 * math.log(tall), 0.6, 1.5) })
		if critter and not (row.from.key and string.sub(row.from.key, 1, 2) == "w_") then
			critter:Do("yawn", { seconds = Rules.OPENS + 0.6 })
		end
		ring(self, feet, row.from.size, row.from.user ~= nil)
	elseif row.phase == "drift" then
		Sound:Play("breath", { at = from, volume = 0.7 })
		view.scale = 1
	elseif row.phase == "done" then
		local at = self:_mouth(row.goal)
		Sound:Play("yawn", { at = at, pitch = 0.9 })
		Fx:Burst("zzz", at + V3(0, 3, 0), { size = 3 })
		Fx:Burst("hearts", at, { size = 2 })
	elseif row.phase == "rest" and view.phase == "yawn" then
		-- nobody was there: it goes plop
		Sound:Play("bubble", { at = view.at or from, pitch = 0.8 })
		Fx:Burst("bubbles", view.at or from, { size = 2, colour = LILAC })
	end
end

function Yawn:_pin(view: any, row: any, near: number)
	local Hud = self.ctx:Get("Hud")
	local on = near < MINE and row.phase ~= "done" and self.ctx.Store:Get("session.Chords.open.yawn") == true
	if on and not view.pin and Hud then
		view.pin =
			Hud:Mark("chords_yawn", { icon = "moon", x = row.goal.x, z = row.goal.z, up = 13, order = 5 })
	elseif not on and view.pin then
		view.pin()
		view.pin = nil
	end
end

-- She stands in the gap and is too small for it, or could be smaller: after the first yawn that faded a finger points at the ladder.
function Yawn:_hint(view: any, row: any, dt: number)
	local ctx = self.ctx
	local Hud, Mount = ctx:Get("Hud"), ctx:Get("Mount")
	local at, want = Mount:Place().Position, nil
	local from = row.from
	local reach = Rules.reach(from.size)
	if
		row.fails > 0
		and (row.phase == "rest" or row.phase == "yawn")
		and not from.user
		and (at.X - from.x) ^ 2 + (at.Z - from.z) ^ 2 < reach * reach
	then
		local links = { { x = row.goal.x, z = row.goal.z } }
		for _, link in row.links do
			table.insert(links, link)
		end
		want = Rules.needs(at.X, at.Z, links, row.goal)
		if want and want <= Mount:Size() then
			want = nil
		end
	end
	view.idle = if want then (view.idle or 0) + dt else 0
	local show = if view.idle > HINT then want else nil
	if show ~= view.shows then
		view.shows = show
		if view.finger then
			view.finger()
			view.finger = nil
		end
		if show and Hud then
			view.finger = Hud:Finger("tap", show, 0)
		end
	end
end

function Yawn:_draw(view: any, row: any, now: number, dt: number)
	local shows = row.phase == "drift" or row.phase == "yawn" and now > row.at + 0.7
	if not shows then
		if view.thing then
			view.thing:Destroy()
			view.thing = nil
		end
		return
	end
	if not view.thing then
		view.thing = self.ctx:Get("Folk"):Thing("chords/yawn", Workspace, { shadow = false })
	end
	local from, tall = self:_mouth(row.from)
	local size = 1.1 + 0.055 * tall
	local at = from + V3(0, 0.12 * tall + size * 0.6, 0)
	view.scale += (1 - view.scale) * math.min(1, dt * 3)
	if row.phase == "drift" then
		local to, high = self:_mouth(row.to)
		local k = math.clamp((now - row.at) / math.max(0.1, row.till - row.at), 0, 1)
		local smooth = k * k * (3 - 2 * k)
		local far = (to - at).Magnitude
		size += (1.1 + 0.055 * high - size) * smooth
		at = at:Lerp(to, smooth) + V3(0, math.sin(k * math.pi) * math.min(18, 0.14 * far), 0)
		size *= if k > 0.9 then math.max(0.15, (1 - k) * 10) else 1
	end
	at += V3(0.5 * math.sin(self.time * 1.7), 0.5 * math.sin(self.time * 2.3), 0)
	view.at = at
	local camera = Workspace.CurrentCamera
	local eye = if camera then camera.CFrame.Position else at + V3(0, 0, 10)
	-- never a dot: from far away it is drawn larger
	size *= math.max(1, (eye - at).Magnitude / 130)
	local breath = 0.06 * math.sin(self.time * 4)
	-- its face looks along +z, a camera along -Z
	view.thing:At(
		CFrame.lookAt(at, eye)
			* CFrame.Angles(0, math.pi, 0)
			* CFrame.Angles(0, 0, 0.12 * math.sin(self.time * 1.3)),
		size * math.max(0.05, view.scale),
		V3(1 + breath, 1 - breath, 1 + breath)
	)
end

function Yawn:Step(dt: number)
	local ctx = self.ctx
	local rows = ctx.Store:Get("global.Chords.yawns") or {}
	self.time += dt
	for id in self.seen do
		if not rows[id] then
			gone(self, id)
		end
	end
	if next(rows) == nil then
		return
	end
	local now, me = ctx:Now(), ctx:Get("Mount"):Place().Position
	for id, row in rows do
		local near = math.sqrt((me.X - row.goal.x) ^ 2 + (me.Z - row.goal.z) ^ 2)
		if near > SEES then
			if self.seen[id] then
				gone(self, id)
			end
			continue
		end
		local view = self.seen[id]
		if not view then
			view = { scale = 0 }
			self.seen[id] = view
		end
		if view.phase ~= row.phase or view.since ~= row.at then
			began(self, view, row)
			view.phase, view.since = row.phase, row.at
		end
		self:_pin(view, row, near)
		self:_hint(view, row, dt)
		self:_draw(view, row, now, dt)
	end
end

return Yawn
