--[[
	Note, client: the stage, who sings on it, the cushion that hums, and the voice from the land. Everybody sings in turn, then all at once;
	how near the chord is to the one she lacks can be heard and is seen in how high the notes fly.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Rules = require(ReplicatedStorage.Systems.Chords.Note)

local Note = {}
Note.__index = Note

local SEES, MINE = 800, 400 -- studs
local COLOURS = { Color3.fromRGB(111, 211, 242), Color3.fromRGB(255, 210, 74), Color3.fromRGB(155, 224, 112) }
local STAGE = 1.22 -- times its 44 studs
local TOP = 1.2 * STAGE
local VOICE = 13 -- studs round whoever answers
local BAR = 3.2 -- seconds: one, two, three, together
local V3 = Vector3.new

function Note.new(ctx: any): any
	return setmetatable({ ctx = ctx, seen = {}, time = 0 }, Note)
end

local function gone(self: any, id: string)
	local view = self.seen[id]
	self.seen[id] = nil
	for _, thing in view.things do
		thing:Destroy()
	end
	if view.pin then
		view.pin()
	end
	self.ctx:Get("Land"):Roof("chords_note" .. id, nil)
	self:_bare(id, view, nil)
end

-- Whoever answers is a small one: no tall grass round it while it waits.
function Note:_bare(id: string, view: any, row: any)
	local bare = row ~= nil and row.phase == "answers"
	if bare == (view.bare == true) then
		return
	end
	view.bare = bare
	local Land = self.ctx:Get("Land")
	local y = if bare then Land:Height(row.tx, row.tz) else 0
	Land:Roof(
		"chords_voice" .. id,
		if bare then { x = row.tx, z = row.tz, r = VOICE, low = y, high = y - 2 } else nil
	)
end

function Note:Clear()
	for id in table.clone(self.seen) do
		gone(self, id)
	end
end

function Note:_new(id: string, row: any): any
	local ctx = self.ctx
	local Folk = ctx:Get("Folk")
	local view = { things = {}, beat = 0, signs = {}, jump = { 0, 0, 0 }, phase = row.phase, since = row.at }
	local Land = ctx:Get("Land")
	view.y = Land:Height(row.x, row.z)
	-- no grass through the planks; a ceiling under the floor: whoever stands on it is not indoors
	Land:Roof("chords_note" .. id, { x = row.x, z = row.z, r = 22 * STAGE, low = view.y, high = view.y - 2 })
	function view.put(name: string, options: any?): any
		local thing = Folk:Thing(name, Workspace, options or { shadow = true })
		table.insert(view.things, thing)
		return thing
	end
	-- things look to +z, the stage looks where row.r does (-z turned by r)
	view.turn = CFrame.Angles(0, row.r + math.pi, 0)
	view.put("chords/stage"):At(CFrame.new(row.x, view.y, row.z) * view.turn, STAGE)
	view.cushions = {}
	for n = 1, 3 do
		view.cushions[n] = view.put("chords/cushion", { shadow = false, colour = COLOURS[n] })
	end
	view.cushions[4] = view.put("chords/cushion4", { shadow = false })
	return view
end

function Note:_body(hand: any): any
	if hand.user then
		return self.ctx:Get("Mount"):Body(hand.user)
	end
	return hand.key and self.ctx:Get("Friends"):Body(hand.key)
end

function Note:_sing(view: any, row: any, n: number, loud: number)
	local hand = row.on[n]
	if not hand then
		return
	end
	local x, z = Rules.cushion(row, n)
	local at = V3(x, view.y + 4, z)
	local critter = self:_body(hand)
	if critter and critter.place then
		at = critter.place * critter:Local("mouth").Position
		critter:Squash(0.12)
	end
	view.jump[n] = 1
	self.ctx.Stage.Sound:Play("bell", { at = at, pitch = Rules.pitch(hand.size), volume = loud })
	self.ctx.Stage.Fx:Burst("sparkle", at, { size = 0.8 + hand.size, colour = COLOURS[n] })
end

function Note:_song(view: any, row: any)
	local ctx = self.ctx
	local Sound, Fx = ctx.Stage.Sound, ctx.Stage.Fx
	local beat = math.floor((ctx:Now() % BAR) / BAR * 4) + 1
	if beat == view.beat then
		return
	end
	view.beat = beat
	local x, z = Rules.cushion(row, 4)
	local four = V3(x, view.y + 4, z)
	if beat <= 3 then
		self:_sing(view, row, beat, 0.6)
	elseif row.on[1] and row.on[2] and row.on[3] then
		for n = 1, 3 do
			self:_sing(view, row, n, 0.5)
		end
	else
		Sound:Play("purr", { at = four, pitch = 1.3, volume = 0.7 }) -- hm, hm
		view.hum = 1
	end
	if row.phase == "answers" and (beat == 2 or beat == 4) then
		local at = V3(row.tx, ctx:Get("Land"):Height(row.tx, row.tz) + 2, row.tz)
		Sound:Play("bell", { at = at, pitch = if beat == 2 then 2.25 else 3, volume = 1 })
		Fx:Burst("stars", at, { size = 2.5 })
	end
end

function Note:_phase(view: any, row: any)
	local ctx = self.ctx
	local x, z = Rules.cushion(row, 4)
	local four = V3(x, view.y + 5, z)
	if row.phase == "sings" then
		-- A chord that is nobody's name: a silly answer. The nearer it was, the higher it asks.
		local sizes = {}
		for n, hand in row.on do
			sizes[n] = hand and hand.size
		end
		local near = Rules.near(sizes, row.line)
		ctx.Stage.Sound:Play("nope", { at = four, pitch = 0.8 + 0.2 * near })
		ctx.Stage.Fx:Burst("dizzy", four, { size = 1 + near })
		view.hum = 1
	elseif row.phase == "answers" then
		ctx.Stage.Sound:Play("ready", { at = four })
		ctx.Stage.Fx:Burst("stars", four, { size = 4 })
		ctx.Stage.Buzz("medium")
	elseif row.phase == "sits" then
		ctx.Stage.Sound:Play("duet", { at = four })
		ctx.Stage.Fx:Burst("hearts", four, { size = 3 })
	end
end

function Note:_hud(view: any, row: any, near: number)
	local Hud = self.ctx:Get("Hud")
	local open = Hud and near < MINE and self.ctx.Store:Get("session.Chords.open.missingNote") == true
	local want = if not open or row.phase == "sits"
		then nil
		elseif row.phase == "answers" then "voice"
		else "stage"
	if want == view.pinned then
		return
	end
	if view.pin then
		view.pin()
		view.pin = nil
	end
	view.pinned = want
	if want then
		view.pin = Hud:Mark("chords_note", {
			icon = "note",
			x = if want == "voice" then row.tx else row.x,
			z = if want == "voice" then row.tz else row.z,
			up = if want == "voice" then 8 else 24,
			order = 5,
		})
	end
end

function Note:_draw(view: any, row: any, dt: number)
	view.hum = math.max(0, (view.hum or 0) - dt * 1.4)
	for n = 1, 4 do
		local x, z = Rules.cushion(row, n)
		local sat = n < 4 and row.on[n]
		local jump = 0
		if n < 4 then
			view.jump[n] = math.max(0, view.jump[n] - dt * 3)
			jump = view.jump[n]
		else
			jump = view.hum * (0.6 + 0.4 * math.sin(self.time * 26))
		end
		-- under somebody it is flat
		local flat = (if sat then 0.55 else 1) + 0.16 * jump
		local wide = 1 + (if sat then 0.12 else 0) - 0.05 * jump
		local out = math.atan2(x - row.x, z - row.z)
		view.cushions[n]:At(
			CFrame.new(x, view.y + TOP + 0.15, z) * CFrame.Angles(0, out, 0),
			1,
			V3(wide, flat, wide)
		)
	end
	-- After six tries each cushion shows how large.
	if row.tries >= Rules.SHOWS and row.phase ~= "sits" and not view.signs[1] then
		for n, size in Rules.CHORDS[row.line] do
			local x, z = Rules.cushion(row, n)
			local out = V3(x - row.x, 0, z - row.z).Unit
			local thing = view.put("chords/note" .. size)
			view.signs[n] = thing
			thing:At(
				CFrame.new(V3(x, view.y, z) + out * 7) * CFrame.Angles(0, math.atan2(out.X, out.Z), 0),
				0.9
			)
		end
		self.ctx.Stage.Sound:Play("pop", { at = V3(row.x, view.y + 4, row.z) })
	end
end

function Note:Step(dt: number)
	local ctx = self.ctx
	local rows = ctx.Store:Get("global.Chords.notes") or {}
	self.time += dt
	for id in table.clone(self.seen) do
		if not rows[id] then
			gone(self, id)
		end
	end
	if next(rows) == nil then
		return
	end
	local me = ctx:Get("Mount"):Place().Position
	for id, row in rows do
		local near = math.sqrt((me.X - row.x) ^ 2 + (me.Z - row.z) ^ 2)
		if near > SEES then
			if self.seen[id] then
				gone(self, id)
			end
			continue
		end
		local view = self.seen[id]
		if not view then
			view = self:_new(id, row)
			self.seen[id] = view
		end
		if view.phase ~= row.phase or view.since ~= row.at then
			view.phase, view.since = row.phase, row.at
			self:_phase(view, row)
		end
		self:_bare(id, view, row)
		self:_draw(view, row, dt)
		self:_hud(view, row, near)
		if near < 260 then
			self:_song(view, row)
		end
	end
end

return Note
