--[[
	Twin, client: the egg between its two, the gates and the nest, and the child of the village on its horse, when nobody else is there.
	The server says how far the egg is; here it glides, sways and beats.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Big = require(ReplicatedStorage.Content.Big)
local Rules = require(ReplicatedStorage.Systems.Chords.Twin)

local Twin = {}
Twin.__index = Twin

local SEES, MINE = 800, 400 -- studs
local HORSE = { line = "staticat", stuff = "ink" } -- whom the child rides
local CHILD = "nib"
local V3, exp = Vector3.new, math.exp

function Twin.new(ctx: any): any
	return setmetatable({ ctx = ctx, seen = {}, time = 0 }, Twin)
end

local function childGone(view: any)
	if view.pet then
		view.pet:Destroy()
		view.rider:Destroy()
		view.pet, view.rider = nil, nil
	end
end

local function gone(self: any, id: string)
	local view = self.seen[id]
	self.seen[id] = nil
	childGone(view)
	for _, thing in view.things do
		thing:Destroy()
	end
	for _, name in { "pin", "finger" } do
		if view[name] then
			view[name]()
		end
	end
end

function Twin:Clear()
	for id in table.clone(self.seen) do
		gone(self, id)
	end
end

function Twin:_new(row: any): any
	local ctx = self.ctx
	local Folk, Land = ctx:Get("Folk"), ctx:Get("Land")
	local view = {
		things = {},
		s = row.s,
		lift = 0,
		tilt = 0,
		roll = 0,
		turn = nil,
		phase = row.phase,
		since = row.at,
	}
	local function put(name: string, shadow: boolean): any
		local thing = Folk:Thing(name, Workspace, { shadow = shadow })
		table.insert(view.things, thing)
		return thing
	end
	view.egg = put("chords/twinegg", true)
	view.hearts = { put("chords/twinheart", false), put("chords/twinheart", false) }
	view.gates = {}
	for n, gate in row.gates do
		local x, z, dx, dz = Rules.at(row.path, gate.s)
		local thing = put("chords/twingate" .. gate.size, true)
		view.gates[n] = { size = gate.size, open = gate.open, thing = thing }
		-- its sign looks to where they come from
		thing:At(CFrame.new(x, Land:Height(x, z), z) * CFrame.Angles(0, math.atan2(-dx, -dz), 0), 1)
	end
	local last = row.path[#row.path]
	put("chords/twinnest", true):At(CFrame.new(last.x, Land:Height(last.x, last.z), last.z), 1)
	return view
end

function Twin:_phase(view: any, row: any)
	local Sound, Fx = self.ctx.Stage.Sound, self.ctx.Stage.Fx
	local at = view.at or V3(row.path[1].x, 0, row.path[1].z)
	if row.phase == "carried" then
		Sound:Play("effort", { at = at, pitch = 0.6 })
	elseif row.phase == "tilts" then
		Sound:Play("bubble", { at = at, pitch = 0.6 })
		Fx:Burst("dust", at, { size = 4, ground = true })
		self.ctx.Stage.Buzz("light")
	elseif row.phase == "nest" then
		Sound:Play("fanfare", { at = at })
	end
end

function Twin:_hud(view: any, row: any, near: number, dt: number)
	local ctx = self.ctx
	local Hud = ctx:Get("Hud")
	if not Hud then
		return
	end
	local mine = ctx.Store:Get("session.Chords.open.twinEgg") == true and near < MINE
	local pin = mine and row.phase == "waits"
	if pin and not view.pin then
		view.pin = Hud:Mark("chords_twin", {
			icon = "twin",
			x = 0,
			z = 0,
			at = function()
				return view.at
			end,
			up = 24,
			order = 5,
		})
	elseif not pin and view.pin then
		view.pin()
		view.pin = nil
	end
	-- She waits at a gate and has not read its sign: after a while a finger shows the size. The same when the two are of different sizes.
	local me, want = ctx.Player.UserId, nil
	local hand = row.a and row.a.user == me and row.a or row.b and row.b.user == me and row.b
	if hand and row.a and row.b and row.phase ~= "nest" then
		for _, gate in row.gates do
			if not gate.open then
				if row.s >= gate.s - Rules.STOP - 1 and hand.size ~= gate.size then
					want = gate.size
				end
				break
			end
		end
		local other = if hand == row.a then row.b else row.a
		if want == nil and not other.child and other.size ~= hand.size then
			want = other.size
		end
	end
	view.idle = if want ~= nil then (view.idle or 0) + dt else 0
	local shows = if view.idle > Rules.TOLD then want else nil
	if shows ~= view.shows then
		view.shows = shows
		if view.finger then
			view.finger()
			view.finger = nil
		end
		if shows then
			view.finger = Hud:Finger("tap", shows, 0)
		end
	end
end

-- The child does what she does, on the other side of the egg.
function Twin:_child(view: any, row: any, egg: any, dt: number)
	local ctx = self.ctx
	local hand = row.a and row.a.child and row.a or row.b and row.b.child and row.b
	local with = hand and (if hand == row.a then row.b else row.a)
	if not hand or not with or not with.user or row.phase == "nest" and not view.pet then
		childGone(view)
		return
	end
	local tall = Big.SIZES[hand.size + 1].studs
	local Mount, Land = ctx:Get("Mount"), ctx:Get("Land")
	local body = Mount:Body(with.user)
	local there = body and body.place and body.place.Position or egg.pos
	local ahead, side = Rules.along(there.X, there.Z, egg.pos.X, egg.pos.Z, egg.dx, egg.dz)
	local x = egg.pos.X + egg.dx * ahead + egg.dz * side
	local z = egg.pos.Z + egg.dz * ahead - egg.dx * side
	if not view.pet then
		view.pet = ctx.Critters.New({
			line = HORSE.line,
			stuff = HORSE.stuff,
			form = 3,
			size = tall,
			own = false,
			role = "close",
			still = true,
			quiet = true,
			parent = Workspace,
		})
		view.rider = ctx:Get("Folk"):Body(Workspace, CHILD)
		view.rider:Mood("wave")
		view.waves = 2.5
		view.tall = tall
		view.px, view.pz = x + egg.dz * 20 * -hand.side, z - egg.dx * 20 * -hand.side
		ctx.Stage.Sound:Play("giggle", { at = V3(x, there.Y, z) })
	end
	if view.tall ~= tall then
		view.tall = tall
		view.pet:Resize(tall, 0.35)
		ctx.Stage.Fx:Burst(
			"poof",
			V3(view.px, there.Y + tall * 0.5, view.pz),
			{ size = math.max(1, tall / 6) }
		)
		ctx.Stage.Sound:Play("pop", { at = V3(view.px, there.Y, view.pz) })
	end
	local k = 1 - exp(-6 * dt)
	local ox, oz = view.px, view.pz
	view.px += (x - view.px) * k
	view.pz += (z - view.pz) * k
	local speed = math.sqrt((view.px - ox) ^ 2 + (view.pz - oz) ^ 2) / math.max(dt, 1e-3)
	local look = if speed > 2 then V3(view.px - ox, 0, view.pz - oz).Unit else V3(egg.dx, 0, egg.dz)
	view.look = if view.look then view.look:Lerp(look, 1 - exp(-5 * dt)) else look
	local feet = V3(view.px, math.max(0, Land:Height(view.px, view.pz)), view.pz)
	view.pet:Drive(if speed > 0.6 then speed else 0)
	view.pet:Place(CFrame.lookAt(feet, feet + view.look + V3(0, 1e-4, 0)))
	view.waves = math.max(0, view.waves - dt)
	view.rider:Mood(if row.phase == "nest" then "cheer" elseif view.waves > 0 then "wave" else "sit")
	view.rider:Place(view.pet.place * CFrame.new(view.pet:Local("back").Position))
	view.rider:Step(dt)
end

function Twin:_draw(view: any, row: any, now: number, dt: number)
	local ctx = self.ctx
	local Land = ctx:Get("Land")
	view.s += (row.s - view.s) * (1 - exp(-7 * dt))
	local x, z, dx, dz = Rules.at(row.path, view.s)
	view.dx = (view.dx or dx) + (dx - (view.dx or dx)) * math.min(1, dt * 3)
	view.dz = (view.dz or dz) + (dz - (view.dz or dz)) * math.min(1, dt * 3)
	local carried = row.phase == "carried"
	local size = row.a and row.a.size or 0
	-- Carried it hangs between the two, as high as they are, but never over their heads.
	local up = if carried then 0.6 + math.min(9, 0.3 * Big.SIZES[size + 1].studs) else 0
	view.lift += (up - view.lift) * (1 - exp(-5 * dt))
	local odd = row.a and row.b and row.a.size ~= row.b.size
	local lean = if odd then (if row.a.size > row.b.size then row.a.side else row.b.side) * 0.3 else 0
	if row.phase == "tilts" then
		lean += 0.25 * math.sin((now - row.at) * 11) * math.max(0, 1 - (now - row.at) / Rules.TILTS)
	end
	view.tilt += (lean - view.tilt) * (1 - exp(-6 * dt))
	local sway = if carried then 0.045 * math.sin(self.time * 5) else 0.02 * math.sin(self.time * 2.2)
	local ground = Land:Height(x, z)
	local hop = 0
	if row.phase == "nest" then
		ground += 0.6
		local t = now - row.at
		sway = 0.12 * math.sin(t * (9 + 5 * t)) * math.min(1, t)
		hop = 0.5 * math.abs(math.sin(t * 6))
	end
	local beat = self.time % 1
	local thump = if beat < 0.14 then beat / 0.14 elseif beat < 0.4 then (0.4 - beat) / 0.26 else 0
	local frame = CFrame.new(x, ground + view.lift + hop, z)
		* CFrame.Angles(0, math.atan2(-view.dx, -view.dz), 0)
		* CFrame.Angles(0, 0, view.tilt + sway)
	view.at = frame.Position
	local H = Rules.HALF
	view.egg:At(frame, H, V3(1 + 0.012 * thump, 1 - 0.01 * thump, 1 + 0.012 * thump))
	for n, one in view.hearts do
		local side = if n == 1 then -1 else 1
		-- one after the other, like two who listen to each other
		local own = (self.time + (if n == 1 then 0 else 0.22)) % 1
		local k = if own < 0.12 then own / 0.12 elseif own < 0.4 then (0.4 - own) / 0.28 else 0
		one:At(
			frame * CFrame.new(side * 0.42 * H, 1.32 * H, 0.86 * H) * CFrame.Angles(-0.1, side * 0.44, 0),
			H * 0.4 * (1 + 0.28 * k)
		)
	end
	for n, gate in row.gates do
		local mine = view.gates[n]
		if mine.open ~= gate.open then
			mine.open = gate.open
			if gate.open then
				local gx, gz = Rules.at(row.path, gate.s)
				local at = V3(gx, Land:Height(gx, gz) + 20, gz)
				ctx.Stage.Fx:Burst("confetti", at, { size = 5 })
				ctx.Stage.Sound:Play("bell", { at = at, pitch = 1 + n * 0.12 })
			end
		end
		if mine.size ~= gate.size then -- somebody smaller has come to help: the signs have changed
			mine.size = gate.size
			local gx, gz, ax, az = Rules.at(row.path, gate.s)
			mine.thing:Destroy()
			table.remove(view.things, table.find(view.things, mine.thing))
			mine.thing = ctx:Get("Folk"):Thing("chords/twingate" .. gate.size, Workspace, { shadow = true })
			table.insert(view.things, mine.thing)
			mine.thing:At(
				CFrame.new(gx, Land:Height(gx, gz), gz) * CFrame.Angles(0, math.atan2(-ax, -az), 0),
				1
			)
		end
	end
	self:_child(view, row, { pos = V3(x, ground, z), dx = dx, dz = dz }, dt)
end

function Twin:Step(dt: number)
	local ctx = self.ctx
	local rows = ctx.Store:Get("global.Chords.twins") or {}
	self.time += dt
	for id in table.clone(self.seen) do
		if not rows[id] then
			local at = self.seen[id].at
			if at and self.seen[id].phase == "nest" then
				ctx.Stage.Fx:Burst("confetti", at + V3(0, 10, 0), { size = 8 })
				ctx.Stage.Fx:Burst("hearts", at + V3(0, 8, 0), { size = 4 })
			end
			gone(self, id)
		end
	end
	if next(rows) == nil then
		return
	end
	local now, me = ctx:Now(), ctx:Get("Mount"):Place().Position
	for id, row in rows do
		local x, z = Rules.at(row.path, row.s)
		local near = math.sqrt((me.X - x) ^ 2 + (me.Z - z) ^ 2)
		if near > SEES then
			if self.seen[id] then
				gone(self, id)
			end
			continue
		end
		local view = self.seen[id]
		if not view then
			view = self:_new(row)
			self.seen[id] = view
		end
		if view.phase ~= row.phase or view.since ~= row.at then
			view.phase, view.since = row.phase, row.at
			self:_phase(view, row)
		end
		self:_draw(view, row, now, dt)
		self:_hud(view, row, near, dt)
	end
end

return Twin
