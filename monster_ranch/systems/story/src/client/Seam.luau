--[[
	Seam: the hole of the Plush Land as one meets it (server/Plush, lands/plush.md 6). The end of a red thread twitches in the grass, and a
	cat as large as a barn has the ball at its other end. Take it and gallop: she dives below the quilt and comes after you, a hill with
	ears that pushes the ball before her. Where the quilt is torn the paw shoots out and hangs over you; be a kitten, and it claps shut
	upon nothing. At the hole the tailor's needle glows; a star around six posts, three pulls, and the quilt is whole. From then on
	the cat chases a ball as small as a kitten through the whole land, for ever. Best day of her life. The needle stays stuck beside the
	star and holds a rope to swing on (Swing); a loop of the thread opens the patch, and one slides below the quilt; and whoever led
	her on that day sits on it as a small doll, sewn in.

		local seam = Seam.new(ctx, parent, Story, spark)
		seam:Thread({ what, n })             event Thread
		seam:Step(dt, feet)                  feet = where she stands
		seam:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Lands = require(ReplicatedStorage.Content.Lands)
local Lines = require(ReplicatedStorage.Content.Lines)
local Config = require(ReplicatedStorage.Systems.Story.Config)
local Rules = require(ReplicatedStorage.Systems.Story.Rules)
local Bits = require(script.Parent.Bits)
local Gust = require(script.Parent.Gust)
local Hands = require(script.Parent.Hands)
local Swing = require(script.Parent.Swing)

local C = Config.PLUSH
local V = Vector3.new
local LAND, SEEN = "plush", 1000
local RED, PALE = Color3.fromRGB(238, 69, 96), Color3.fromRGB(255, 214, 220)
local BALLS = { 12, 8, 5, 0.4 } -- how large the ball is after so many pulls
local HIGH = 17 -- of the thread between the posts
local DOLL = 260 -- studs: a doll nobody can see is not made
local BEHIND, AHEAD, FAST = 95, 62, 74 -- studs: the bump behind her, the ball before the bump; studs a second
local OPENS = { seconds = 1.7, wide = 0.42, hop = 62 } -- the patch, when she pulls the loop on it
local PLAYS = { fast = 46, ahead = 30 } -- the cat and her small ball, later

local Seam = {}
Seam.__index = Seam

local function smooth(k: number): number
	k = math.clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

function Seam.new(ctx: any, parent: Instance, Story: any, spark: any): any
	local Land = ctx:Get("Land")
	local function ground(at: any): Vector3
		return V(at.x, Land:Height(at.x, at.z), at.z)
	end
	return setmetatable({
		ctx = ctx,
		parent = parent,
		Story = Story,
		spark = spark,
		ground = ground,
		hands = Hands.new(ctx),
		things = Bits.things(ctx.World.Kit, parent),
		ropes = {},
		way = {}, -- where she has gone with the thread, a point every few studs
		time = 0,
		shut = nil :: number?, -- how far the hole is closed, 0..1
		swing = Swing.new(ctx, parent, { land = LAND, recipe = "plush/seam_loop", colour = RED }),
	}, Seam)
end

function Seam:_rope(name: string, from: Vector3?, to: Vector3?, how: any?)
	local rope = self.ropes[name]
	if not from or not to then
		if rope then
			rope:Destroy()
			self.ropes[name] = nil
		end
		return
	end
	if not rope then
		rope = Bits.rope(self.parent, RED, how.pieces or 8)
		self.ropes[name] = rope
	end
	rope:At(from, to, how)
end

function Seam:_sound(name: string, at: Vector3, pitch: number?)
	self.ctx.Stage.Sound:Play(name, { at = at, pitch = pitch })
end

-- ─── What the server says ────────────────────────────────────────────────────────────

function Seam:Thread(what: any)
	local Stage, n = self.ctx.Stage, what.n
	if what.what == "held" then
		self.held, self.caught = true, nil
		self.way = {}
		self.ctx.Stage.Sound:Play("flick", {})
		if self.at then
			self:_sound("surprised", self.at, 0.5)
			Stage.Fx:Burst("dust", self.at, { size = 8 })
		end
	elseif what.what == "spilt" then
		self.held, self.caught, self.paw, self.post = false, nil, nil, nil
	elseif what.what == "up" then
		self.paw = { n = n, t = 0 }
		self:_sound("rip", self.ground(C.TEARS[n]))
	elseif what.what == "miss" or what.what == "catch" then
		self.paw = { n = n, t = 0, falls = true, missed = what.what == "miss" }
		if what.what == "catch" then
			self.held, self.caught = false, n
		end
	elseif what.what == "slide" then
		-- She hops, the patch opens below her like a flower; the server puts her into the lining when she comes down.
		self.opens = 0
		local Mount, hole = self.ctx:Get("Mount"), self.ground(C.HOLE)
		local seen = Mount and Mount:Seen(self.ctx.Player.UserId)
		if seen then
			local to = hole - seen.at
			Mount:Fling(OPENS.hop, to.X * 1.1 - seen.velocity.X, to.Z * 1.1 - seen.velocity.Z)
		end
		self:_sound("rip", hole, 1.2)
		self:_sound("giggle", hole)
		for i = 1, 6 do
			local a = i / 6 * 2 * math.pi
			Stage.Fx:Burst("feathers", hole + V(math.cos(a) * 24, 3, math.sin(a) * 24), { size = 3 })
		end
	elseif what.what == "post" or what.what == "plip" then
		self.post = n
		local at = self.ground(C.POSTS[n]) + V(0, HIGH, 0)
		self:_sound(if what.what == "post" then "plink" else "pop", at, 0.8 + 0.08 * n)
		Stage.Fx:Burst(if what.what == "post" then "stars" else "poof", at, { size = 3, colour = RED })
	end
end

-- ─── The cat ─────────────────────────────────────────────────────────────────────────

-- The ball rolls: how far it came since the last look turns it.
function Seam:_ball(to: Vector3, scale: number, dt: number, still: boolean?)
	local radius = 2.9 * scale
	local at = self.ballAt or to
	at = if still then at:Lerp(to, math.min(1, dt * 5)) else to
	local moved = V(at.X - (self.ballAt or at).X, 0, at.Z - (self.ballAt or at).Z)
	self.roll = self.roll or CFrame.identity
	if moved.Magnitude > 0.01 then
		self.roll = CFrame.fromAxisAngle(V(moved.Z, 0, -moved.X).Unit, moved.Magnitude / radius) * self.roll
	end
	self.ballAt = at
	self.things:Put("ball", "plush/yarn"):At(CFrame.new(at + V(0, radius * 0.86, 0)) * self.roll, scale)
end

-- She looks out of her tear, the ball between her paws, and her eyes are on the end of the thread.
function Seam:_home(on: boolean, ball: boolean)
	if not on then
		self.things:Drop("cat")
		self.things:Drop("arm")
		return
	end
	local t = self.time
	local cat, paw = self.ground(C.CAT), self.ground(C.PAW)
	self.things:Put("cat", "plush/cat"):At(
		CFrame.new(cat + V(0, C.CAT.up, 0))
			* CFrame.Angles(0, math.rad(C.CAT.turn + 5 * math.sin(t * 0.7)), math.rad(2) * math.sin(t * 0.9)),
		1
	)
	self.things:Put("arm", "plush/paw"):At(
		CFrame.new(paw + V(0, C.PAW.up, 0))
			* CFrame.Angles(math.rad(3) * math.sin(t * 1.3), math.rad(C.PAW.turn), 0),
		1
	)
	if ball then
		local lies = self.ground(C.LIES)
		self.ballAt = lies
		self.things
			:Put("ball", "plush/yarn")
			:At(CFrame.new(lies) * CFrame.Angles(0, math.rad(30 + 4 * math.sin(t * 2.1)), 0), 12)
	end
end

-- Her back below the quilt: up while she runs, flat while the paw is out.
function Seam:_bump(at: Vector3?, toward: Vector3?, high: number)
	if not at or high <= 0.02 then
		self.things:Drop("bump")
		return
	end
	local way = if toward then V(toward.X - at.X, 0, toward.Z - at.Z) else V(0, 0, 1)
	if way.Magnitude < 0.1 then
		way = self.face or V(0, 0, 1)
	end
	self.face = way.Unit
	local hop = 0.06 * math.abs(math.sin(self.time * 9))
	self.things
		:Put("bump", "plush/seam_bump")
		:At(CFrame.lookAt(at, at - self.face), 1, V(1, math.max(0.03, high * (0.94 + hop)), 1 + hop))
end

-- The way she has come, so and so many studs behind her.
function Seam:_back(studs: number): Vector3?
	local last
	for i = #self.way, 1, -1 do
		local at = self.way[i]
		if last then
			local piece = (at - last).Magnitude
			if piece >= studs then
				return last:Lerp(at, studs / piece)
			end
			studs -= piece
		end
		last = at
	end
	return nil
end

function Seam:_chase(dt: number, feet: Vector3)
	local way = self.way
	if #way == 0 then
		-- She starts where the cat is; the way between them is the thread.
		way[1] = self.ballAt or self.ground(C.LIES)
	end
	if (way[#way] - feet).Magnitude > 5 then
		table.insert(way, feet)
		if #way > 60 then
			table.remove(way, 1)
		end
	end
	local busy = self.paw ~= nil
	local want = self:_back(BEHIND) or way[1]
	local cat = self.cat or way[1]
	local gap = want - cat
	if not busy and gap.Magnitude > 1 then
		cat += gap.Unit * math.min(gap.Magnitude, dt * FAST)
	end
	self.cat = V(cat.X, self.ground({ x = cat.X, z = cat.Z }).Y, cat.Z)
	self.high = (self.high or 0) + ((if busy then 0 else 1) - (self.high or 0)) * math.min(1, dt * 6)
	self:_bump(self.cat, feet, self.high)
	local toward = V(feet.X - self.cat.X, 0, feet.Z - self.cat.Z)
	local ahead = if toward.Magnitude > 1 then toward.Unit else V(0, 0, 1)
	local before = self.cat + ahead * math.min(AHEAD, math.max(0, toward.Magnitude - 34))
	if not busy then
		self:_ball(self.ground({ x = before.X, z = before.Z }), 12, dt, true)
	end
	self.dust = (self.dust or 0) - dt
	if self.dust <= 0 and not busy then
		self.dust = 0.3
		self.ctx.Stage.Fx:Burst("dust", self.cat, { size = 5 })
	end
	if self.ballAt then
		self:_rope(
			"thread",
			self.ballAt + V(0, 30, 0),
			feet + V(0, 3 + 2 * self.size, 0),
			{ wide = 0.8, sag = 4, pieces = 10 }
		)
	end
end

-- The paw: out of the tear, it hangs over her and trembles, and down it comes.
function Seam:_paws(dt: number)
	local paw = self.paw
	if not paw then
		self.things:Drop("paw")
		return
	end
	local was = paw.t
	paw.t += dt
	local at = self.ground(C.TEARS[paw.n])
	local eye = Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.Position or at + V(0, 0, 1)
	local side = V(eye.X - at.X, 0, eye.Z - at.Z)
	side = if side.Magnitude > 1 then side.Unit else V(0, 0, 1)
	local rise, lean = smooth(paw.t / 0.35), 0
	if paw.falls then
		rise = 1 - smooth((paw.t - 0.9) / 0.5)
		lean = 82 * smooth(paw.t / 0.16) * rise
		if was < 0.16 and paw.t >= 0.16 then
			local low = at + side * 60 + V(0, 2, 0)
			self:_sound("thud", low, 0.7)
			self.ctx.Stage.Fx:Burst("feathers", low, { size = 7 })
			self.ctx.Stage.Fx:Burst("dust", low, { size = 7 })
			self.ctx.Stage.Camera:Shake(0.3, low)
			if paw.missed then
				self.ctx.Stage.Sound:Play("giggle", {})
			end
		end
		if paw.t > 1.5 then
			self.paw = nil
			if not paw.missed then
				self:_sound("purr", at, 0.6)
			end
		end
	else
		lean = -14 * rise + 3 * math.sin(paw.t * 21)
	end
	-- It stands in the tear on the far side of her, so that she sees it come.
	local foot = at - side * 34
	local stands = CFrame.lookAt(foot, foot - side) * CFrame.Angles(0, math.pi, 0)
	self.things
		:Put("paw", "plush/paw")
		:At(stands * CFrame.Angles(math.rad(lean), 0, 0) * CFrame.new(0, -30 + 118 * rise, 0), 1)
end

-- She has it: on her back in the tear, the ball beside her, happy. The end hangs out.
function Seam:_lies(n: number, dt: number)
	local at = self.ground(C.TEARS[n])
	local t = self.time
	self.things:Put("cat", "plush/cat"):At(
		CFrame.new(at + V(26, 26, -26))
			* CFrame.Angles(0, 0.6, 0)
			* CFrame.Angles(math.rad(-24), 0, math.pi + math.rad(7) * math.sin(t * 2.2)),
		0.62
	)
	self:_ball(self.ground({ x = at.X - 48, z = at.Z - 12 }), 12, dt, true)
	self.cat = at
end

-- ─── The end of the thread ───────────────────────────────────────────────────────────

function Seam:_tear(done: any): number
	for n in C.TEARS do
		if not done["tear" .. n] then
			return n
		end
	end
	return #C.TEARS + 1
end

function Seam:_end(on: boolean, done: any)
	local lies = Rules.loose(self:_tear(done), self.caught)
	if self.loose ~= lies then
		self.loose = lies
		self.hands:Offer("thread", false, function() end)
	end
	if on then
		local at = self.ground(lies)
		-- It twitches: three times, then it waits, then again.
		local beat = self.time % 2.6
		local twitch = if beat < 0.9 then math.abs(math.sin(beat / 0.3 * math.pi)) else 0
		self.things
			:Put("end", "plush/seam_loop")
			:At(
				CFrame.new(at + V(0, twitch * 2.4, 0)) * CFrame.Angles(0, self.time * 0.6, twitch * 0.5),
				0.75
			)
	else
		self.things:Drop("end")
	end
	self.hands:Offer("thread", on, function()
		return {
			icon = "hand",
			x = lies.x,
			z = lies.z,
			up = 9,
			reach = lies.r - 4,
			order = 5,
			fn = function()
				self.hands:Do("thread")
			end,
		}
	end)
end

-- ─── The needle and the star ─────────────────────────────────────────────────────────

function Seam:_needle(dt: number, step: number, done: any, feet: Vector3?)
	local waits = step == 1 and not done.needle
	local Hud = self.ctx:Get("Hud")
	if waits and not self.mark and Hud then
		local at = self.ground(C.NEEDLE)
		self.mark = Hud:Mark("story.needle", { icon = "bolt", x = at.X, z = at.Z, y = at.Y + 10, order = 9 })
	elseif not waits and self.mark then
		self.mark()
		self.mark = nil
	end
	self.hands:Offer("needle", waits, function()
		return {
			icon = "hand",
			x = C.NEEDLE.x,
			z = C.NEEDLE.z,
			up = 6,
			reach = C.NEEDLE.r - 4,
			order = 5,
			fn = function()
				self.hands:Do("needle")
			end,
		}
	end)
	if waits then
		local at = self.ground(C.NEEDLE) + V(0, 9 + math.sin(self.time * 2), 0)
		self.things
			:Put("needle", "plush/big_needle")
			:At(CFrame.new(at) * CFrame.Angles(math.rad(-70), self.time, 0), 0.08)
		self.needle = at
	elseif step == 1 and feet then
		-- It flies beside her like a fish, its nose where she goes.
		local want = feet + V(0, 7 + 4 * self.size, 0)
		local was = self.needle or want
		local at = was:Lerp(want, math.min(1, dt * 7))
		if (at - was).Magnitude > 0.02 then
			self.nose = (at - was).Unit
		end
		self.needle = at
		self.things
			:Put("needle", "plush/big_needle")
			:At(CFrame.lookAt(at, at - (self.nose or V(0, 0, 1))), 0.07 + 0.05 * self.size)
	elseif step < 3 then -- later it is stuck in the quilt (_stays)
		self.things:Drop("needle")
	end
end

function Seam:_post(n: number): Vector3
	return self.ground(C.POSTS[n]) + V(0, HIGH, 0)
end

-- What is sewn hangs from post to post; where it can go on is a pale line; the posts that wait send out a ring.
function Seam:_star(dt: number, step: number, done: any)
	local sews = step == 1 and done.needle == true
	local tight = self.shut or 0
	local middle = self.ground(C.HOLE) + V(0, 3, 0)
	for n = 1, 6 do
		local to = (n + 1) % 6 + 1
		local has = step == 2 or step == 1 and done["seam" .. n] == true
		if has then
			-- With each pull it comes down and in.
			local k = smooth(tight)
			local a, b = self:_post(n):Lerp(middle, 0.75 * k), self:_post(to):Lerp(middle, 0.75 * k)
			self:_rope("seam" .. n, a, b, { wide = 1.1, sag = 2 * (1 - k), pieces = 4 })
		else
			self:_rope("seam" .. n)
		end
		local open = sews and not has and self.post ~= nil and (self.post == n or self.post == to)
		if open then
			local pale = 0.45 + 0.2 * math.sin(self.time * 4)
			self:_rope(
				"open" .. n,
				self:_post(n),
				self:_post(to),
				{ wide = 0.9, sag = 0, pieces = 2, veil = pale }
			)
			for _, bar in self.ropes["open" .. n].bars do
				bar.Color = PALE
			end
		else
			self:_rope("open" .. n)
		end
	end
	if sews and self.post and self.needle then
		self:_rope("thread", self:_post(self.post), self.needle, { wide = 0.8, sag = 3, pieces = 10 })
	end
	self.ring = (self.ring or 0) - dt
	if sews and self.ring <= 0 then
		self.ring = 1.3
		for n = 1, 6 do
			local seam = self.post and Rules.seam(self.post, n)
			if not self.post or seam and not done["seam" .. seam] then
				self.ctx.Stage.Fx:Wave(self.ground(C.POSTS[n]) + V(0, 0.6, 0), { size = 4 })
			end
		end
	end
end

-- ─── Three pulls ─────────────────────────────────────────────────────────────────────

function Seam:_hole(dt: number, step: number, done: any)
	local pulls = if step >= 3 then 3 elseif done.pull2 then 2 elseif done.pull1 then 1 else 0
	local floor = self.ground(C.HOLE)
	local want = pulls / 3
	local shut = self.shut or want
	if shut ~= want then
		shut += math.sign(want - shut) * math.min(math.abs(want - shut), dt * 0.7)
		self.things:Only("patch") -- they are laid anew below
	end
	if self.pulls and pulls > self.pulls then
		self:_sound("ratchet", floor, 0.6 + 0.1 * pulls)
		self.ctx.Stage.Fx:Burst("feathers", floor + V(0, 4, 0), { size = 6 + 4 * pulls })
		self.ctx.Stage.Camera:Shake(0.2 + 0.1 * pulls, floor)
	end
	self.pulls, self.shut = pulls, shut
	local folds = 0 -- 1 = the patch stands as wide open as it ever does again
	if self.opens then
		self.opens += dt
		local k = self.opens / OPENS.seconds
		folds = math.sin(math.min(1, k) * math.pi) ^ 0.6
		if k >= 1 then
			self.opens, folds = nil, 0
			self:_sound("pop", floor)
		end
	end
	if shut >= 1 and folds <= 0 then
		self.things:Drop("hole")
	else
		self.things:Put("hole", "plush/seam_hole"):At(CFrame.new(floor), 1)
	end
	for i = 1, 6 do
		if shut > 0 then
			-- From the rim inwards; what is still open is a star.
			local turn = CFrame.new(floor + V(0, 1.2, 0)) * CFrame.Angles(0, (i - 0.5) / 6 * 2 * math.pi, 0)
			self.things:Put("patch" .. i, "plush/seam_patch"):At(
				turn * CFrame.new(0, 0, 58) * CFrame.Angles(math.rad(34) * folds, 0, 0),
				1,
				V(1, 1, shut * (1 - OPENS.wide * folds))
			)
		else
			self.things:Drop("patch" .. i)
		end
	end
	if step >= 3 and shut >= 1 then
		local k = if self.sewn then math.min(1, (self.time - self.sewn) / 0.5) else 1
		self.things:Put("star", "plush/seam_star"):At(
			CFrame.new(floor + V(0, 1.4 + 9 * folds, 0)) * CFrame.Angles(0, folds * 0.6, 0),
			math.max(0.05, k * (1 + 0.4 * math.sin(k * math.pi))) * (1 - 0.6 * folds)
		)
		if not self.whole then
			self.whole = true
			if self.stepped == 2 or self.pulled then
				self.sewn = self.time
				self:_done(floor)
			end
		end
	end
	return pulls
end

function Seam:_done(floor: Vector3)
	local Stage = self.ctx.Stage
	Stage.Sound:Play("fanfare", {})
	Stage.Fx:Burst("evolve", floor + V(0, 10, 0), { size = 14 })
	Stage.Fx:Burst("confetti", floor + V(0, 30, 0), { size = 10 })
	self.gust = Gust.new(self.ctx, floor, LAND)
	self.spark:Glow()
end

function Seam:_pull(step: number, pulls: number, full: boolean)
	local on = step == 2
	local loop = self.ground(C.LOOP)
	if on then
		local wag = math.rad(10) * math.sin(self.time * 2.4)
		self.things
			:Put("loop", "plush/seam_loop")
			:At(CFrame.new(loop) * CFrame.Angles(0, 0, wag), 1.2 + 0.3 * pulls)
		for i, n in { 1, 2 } do -- the two posts next to it
			self:_rope("line" .. i, self:_post(n), loop + V(0, 3, 0), { wide = 0.9, sag = 1, pieces = 3 })
		end
	else
		self.things:Drop("loop")
		self:_rope("line1")
		self:_rope("line2")
	end
	if self.asked ~= pulls then -- another body is wanted now
		self.asked = pulls
		self.hands:Offer("pull", false, function() end)
	end
	self.hands:Offer("pull", on and (pulls < 2 or not full), function()
		return {
			icon = "hand",
			x = C.LOOP.x,
			z = C.LOOP.z,
			up = 14,
			reach = C.LOOP.r - 4,
			order = 5,
			fn = function()
				self.hands:Do("pull", pulls + 1, function(ok)
					self.pulled = ok
				end)
			end,
		}
	end)
	self.hands:Offer("ball", on and pulls == 2 and full, function()
		return {
			icon = "hand",
			x = C.BALL.x,
			z = C.BALL.z,
			up = 20,
			reach = C.BALL.r - 4,
			order = 5,
			fn = function()
				self.hands:Do("ball")
			end,
		}
	end)
end

-- ─── What stays ──────────────────────────────────────────────────────────────────────

-- The needle in the quilt, the loop on the patch, and who has been here.
function Seam:_stays(step: number, done: any, near: boolean)
	local on = step >= 3 and self.whole == true
	self.hands:Offer("slide", on and not self.opens and self.size <= 1, function()
		return {
			icon = "hand",
			x = C.SLIDE.x,
			z = C.SLIDE.z,
			up = 12,
			reach = C.SLIDE.r - 4,
			order = 5,
			fn = function()
				self.hands:Do("slide")
			end,
		}
	end)
	if not on then
		return
	end
	local hole = self.ground(C.HOLE)
	local lean = math.rad(C.STUCK.lean) + math.rad(0.7) * math.sin(self.time * 1.3)
	local along = V(-math.sin(lean), math.cos(lean), 0) -- from its point to its eye
	local foot = hole + V(C.STUCK.x, -5, C.STUCK.z)
	self.things:Put("needle", "plush/big_needle"):At(CFrame.lookAt(foot, foot - along, V(0, 0, 1)), 1)

	-- It waves at who comes near.
	local wag = math.sin(self.time * 2.2)
		* (if self.at and (self.at - hole).Magnitude < 90 then 0.22 else 0.06)
	local loop = self.ground(C.SLIDE) + V(0, 2 + (if self.opens then 7 else 0), 0)
	self.things
		:Put("slide", "plush/seam_loop")
		:At(CFrame.new(loop) * CFrame.Angles(0, 0.7, 0) * CFrame.Angles(0, 0, wag), 0.9)

	local line
	for name in done do
		line = line or string.match(name, "^keep_(.+)$")
	end
	if line and Lines.ById[line] then
		local spot = hole + V(C.KEEP.x, 2.6, C.KEEP.z)
		local sits = CFrame.lookAlong(spot, V(-0.75, 0, 1)) -- she looks to the path one comes on
		self.things:Put("keep", "plush/seam_keep"):At(sits * CFrame.Angles(0, math.pi, 0), 1)
		if not self.doll and near then
			-- Her own body, which is there already since she rides it: one of felt would be baked for this alone.
			self.doll = self.ctx.Critters.New({ line = line, form = 1, size = 9, still = true })
			self.doll:Place(sits * CFrame.new(0, 1.4, 0))
		end
	end
	if self.doll and not near then
		self.doll:Destroy()
		self.doll = nil
	end
end

-- For good: the ball runs along the thread's old way through the whole land, there and back, and she after it.
function Seam:_plays(dt: number)
	local way = C.WAY
	self.run = (self.run or 0) + dt * PLAYS.fast
	local function at(studs: number): Vector3
		local long = 0
		for i = 2, #way do
			long += math.sqrt((way[i].x - way[i - 1].x) ^ 2 + (way[i].z - way[i - 1].z) ^ 2)
		end
		studs = math.abs((studs % (2 * long)) - long) -- there and back
		for i = 2, #way do
			local a, b = way[i - 1], way[i]
			local piece = math.sqrt((b.x - a.x) ^ 2 + (b.z - a.z) ^ 2)
			if studs <= piece or i == #way then
				local k = math.min(1, studs / piece)
				return self.ground({ x = a.x + (b.x - a.x) * k, z = a.z + (b.z - a.z) * k })
			end
			studs -= piece
		end
		return self.ground(way[1])
	end
	local ball, cat = at(self.run + PLAYS.ahead + 8 * math.sin(self.time * 1.7)), at(self.run)
	self:_ball(ball + V(0, 3 * math.abs(math.sin(self.time * 5)), 0), BALLS[4] * 2, dt)
	self:_bump(cat - (ball - cat).Unit * 26, ball, 0.8)
end

-- ─── Every frame ─────────────────────────────────────────────────────────────────────

function Seam:Step(dt: number, feet: Vector3?)
	self.time += dt
	local land = Lands.ById[LAND]
	local eye = Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.Position or Vector3.zero
	local near = self.Story:Did("mama") and V(eye.X - land.x, 0, eye.Z - land.z).Magnitude < SEEN
	if not near then
		if self.near then
			self:_clear()
		end
		self.near = false
		return
	end
	self.near = true
	local row = self.Story:Land(LAND)
	local step, done = row.step, row.done or {}
	local Big, Mount = self.ctx:Get("Big"), self.ctx:Get("Mount")
	self.size = if Mount then Mount:Size() else 0
	self.at = feet
	local full = not Big or Big:Size("s_ball", 3) == 3
	local tear = self:_tear(done)
	local lies = if step == 0 and not self.held
		then self.caught or (if tear > 1 then tear - 1 else nil)
		else nil

	if step > 0 then
		self.held = false
	end
	if not (self.held or step == 1 and self.post and done.needle) then
		self:_rope("thread")
	end
	self:_paws(dt)
	self:_home(step == 0 and not self.held and not lies, true)
	if step == 0 and self.held and feet then
		self:_chase(dt, feet)
	elseif lies and not self.paw then
		self:_lies(lies, dt)
		self:_bump(nil, nil, 0)
	elseif step < 3 then
		self:_bump(nil, nil, 0)
	end
	self:_end(step == 0 and not self.held and not self.paw, done)
	self:_needle(dt, step, done, feet)
	local pulls = self:_hole(dt, step, done)
	self:_star(dt, step, done)
	self:_stays(step, done, (eye - self.ground(C.HOLE)).Magnitude < DOLL)
	self.swing:Step(dt, step >= 3 and self.whole == true)
	self:_pull(step, pulls, full)
	if step == 1 or step == 2 then
		local scale = BALLS[if full then pulls + 1 else 4]
		self.large = (self.large or scale) + (scale - (self.large or scale)) * math.min(1, dt * 6)
		self:_ball(self.ground(C.BALL), self.large, dt, true)
	elseif step >= 3 then
		self:_plays(dt)
	end
	if self.gust and feet and not self.gust:Step(dt, feet) then
		self.gust = nil
	end
	self.stepped = step
end

function Seam:_clear()
	self.things:Clear()
	for name in table.clone(self.ropes) do
		self:_rope(name)
	end
	self.hands:Clear()
	if self.mark then
		self.mark()
		self.mark = nil
	end
	self.swing:Step(0, false)
	if self.doll then
		self.doll:Destroy()
		self.doll = nil
	end
	self.opens = nil
	self.held, self.caught, self.paw, self.post, self.cat, self.ballAt = false, nil, nil, nil, nil, nil
	self.shut, self.pulls, self.whole, self.sewn, self.gust, self.stepped, self.large =
		nil, nil, nil, nil, nil, nil, nil
end

function Seam:Destroy()
	self:_clear()
	self.swing:Destroy()
end

return Seam
