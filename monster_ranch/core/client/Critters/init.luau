--[[
	Critters: every pet body in the game, alive at every size. How to use it: README.md in this folder.

	Critters.New{ line, form?, kg?, coat?, stuff?, rank?, outfit?, detail?, own?, role?, size?, mood?, still?, quiet?, parent? } -> critter
		form 1 baby, 2 teen, 3 adult, 4 mega (from kg if left out); coat an id of content/Coats; rank 0 to 9;
		outfit { scarf = true | Color3, hat, back }; detail "full" or "light" keeps it so; own = false for others' pets;
		role what she is to the player when it is crowded on a weak phone: "close" (fought, held, looked at), "ridden" (by somebody
		else), "tail" (runs behind somebody else), "hill" (woken); nil = one of the many;
		size a fixed height in studs; still = true no ideas of her own; quiet = true no sound, dust or shaking
	Critters.Portrait(line, form, { turn?, act?, coat?, stuff?, rank?, outfit?, zoom? }) -> ViewportFrame, critter
	Critters.Treat(position, seconds?)       something to eat lies here: pets near it look
	Critters.Watch(key, where?)              somebody flies: every pet near looks up at `where` (a place, a part, or a
	                                         function that says it) until it is nil again
	Critters.FromPart(part) -> critter?      whose body a ray hit (the part called Hit)
	Critters.Near(position, radius) -> { critter }
	Critters.Thump(position, power)          the ground shakes here: small pets hop (0 to 1)
	Critters.List() -> { critter }           Critters.Stats() -> { all, full, light, bones, writes, sizes,
	                                         mb, bodies = memory of the workshop bodies here (computed), how many,
	                                         coats, painted = the same for the pictures of coats }
	Critters.Scene() -> { height, bodies }     for the guard of the camera
	Critters.Through(bodies, glass, own?)          for one frame: of these the eye knows who is before or around it (Inside:Told)
	Critters.Floor(fn?)                      fn(x, z) -> studs or nil: the ground of the world, everybody who walks stays on it
	Critters.Preload(line, form, stuff?)     fetches a body before it is needed
	Critters.Mine(line?, stuff?, form? = 1) -> are they here     the monster she rides: its four bodies come before all others, this form
	                                         first, and stay until the next Mine; ask again whenever you like. While it says false keep
	                                         the one she has, so nobody sees a ball instead of a monster
	Critters.Foe(line?, stuff?, form? = 1) -> are they here      the same for the one she may fight next (the nearest wild one within
	                                         120 studs), right after her own; nil when it is gone
	Critters.Ahead(coat, seconds? = 20)      a weather comes: the pictures of this coat are painted for every body in sight and for
	                                         those that come into sight meanwhile, so that `Coat` changes them in the same frame
	Critters.Height(kg) -> studs

	critter:Pop(form) -> boolean             another form in one frame; she keeps the old body until the new one is made. true: changed
	critter:Place(cframe)                    where her feet stand, at once (also every frame, to carry her)
	critter:WalkTo(position, { speed? = studs a second or "run", face? }) -> handle
	critter:Drive(speed?, turn?)             somebody carries her with Place and says how fast she goes (studs, radians a second):
	                                         her legs run to it, every frame or when it changes; nil = she stands for herself
	critter:Speeds() -> walk, run            studs a second for the height she has now
	critter:Follow(target, distance?)        keeps near a part, critter, position or function
	critter:Stop()                           stands still and ends sitting, sleeping, dancing
	critter:Face(target)                     turns on the spot
	critter:Do(name, options) -> handle      jump fall land fly eat sleep doze lie sit yawn stretch cheer wave pet shy proud shake
	                                         sneeze tumble bump shove peek shiver curl hop trick roll dance; { seconds?, side? }
	  Do("jump", { seconds, from?, to, height, crouch?, face?, land?, force?, show? })   seconds from now until she touches
	      `to`; show = true lands with Stage.Moment("land.light" | "land.heavy" | "land.giant"): lens, held picture, buzz
	critter:Own(name?, { seconds? }) -> handle      a move only her line has; critter:Tricks() -> { name }; no name: the next one
	critter:Doing() -> name?
	critter:Gulp(size?)                      a mouthful travels from mouth to belly
	critter:Grow(kg, seconds?)               swells to her new weight; may be called again and again while she eats
	critter:Resize(studs?, seconds?)         any height from 2 to 150 whatever her weight or form, with the same mesh; nil = the real one
	critter:Evolve(form, { seconds? = 6, kg?, onBurst?, show? }) -> handle      show: with Stage.Moment("evolve")
	critter:LookAt(target?)                  nil = looks around by herself
	critter:Mood(name)                       calm happy excited hungry sleepy sad scared proud
	critter:Squash(amount)                   1 = flat; negative = tall; springs back
	critter.press = 0.1 .. 2.4 | nil         stays so: a pancake, 1 = as she is, pulled long and thin (feet on the ground)
	critter:Trail(0 .. 1 | nil)              a long tail lies out behind her instead of up: somebody sits on her
	critter:Ridden(mark | nil)              somebody sits on this mark: she runs evenly under him
	critter:Role(role?)                      as in New, when it changes
	critter:Quiet(on)                        no sound, dust or shaking from her for a while
	critter:Dress(outfit)  critter:Rank(number)
	critter:Coat(id?, show?)                 the look of a weather, at once if it was painted ahead; show = with a shake and glitter.
	                                         Lamp, sparks and companion only on the nearest ones (GLOW)
	critter:Stuff(id?)                       what she is made of, an id of content/Stuffs; nil = as she was built. The body she
	                                         has stays until the new one is made
	critter:Poke(from?, power? = 1)          a finger from there: she gives way as her stuff does, with its sound
	critter:Bathe(id, seconds? = 1) -> handle      the same with a bath: from the feet up, in front of everybody
	critter:Anchor("head"|"back"|"mouth"|"neck"|"feet"|"eyes") -> Attachment that moves with her
	critter:Attach(instance, anchor, offset?) -> function that lets go
	critter:Bounds() -> CFrame, size         critter:Destroy()
	Fields to read: line, form, kg, height, place, rig.kind

	A handle: Done, Cut, Then(fn), Wait(), Stop().

	All pets run in the one step `Critters.Pose`. The largest on the screen have full bodies, the next light ones, own pets
	first (Limits.luau says how many and how much memory); how often a body is posed goes by its size on the screen.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Laws = require(ReplicatedStorage.Content.Laws)
local Release = require(ReplicatedStorage.Content.Release)
local Bin = require(ReplicatedStorage.Packages.Bin)
local Pool = require(ReplicatedStorage.Packages.Pool)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Shelf = require(ReplicatedStorage.Packages.Shelf)

local Coats = require(ReplicatedStorage.Content.Coats)
local Critter = require(script.Critter)
local Here = require(script.Here)
local Pose = require(script.Pose)
local Inside = require(script.Inside)
local Picture = require(script.Picture)
local Rig = require(script.Rig)
local Limits = require(script.Limits)
local Looks = require(script.Looks)
local Skins = require(script.Skins)
local Shapes = require(script.Shapes)
local Sparks = require(script.Sparks)
local Meshes = require(script.Meshes)
local Stuffs = require(script.Stuffs)
local Wear = require(script.Wear)

local Critters = {}

local THIN = { 0.35, 0.7, 1 }
local FAR = 420 -- studs, for a pet of 3 studs; bigger ones are seen from further away
local SEEN = 45 -- pixels high: from there on a blob is no monster (Here.want)
local RANK_EVERY = 0.25
local TIDY = 10 -- seconds between two looks at what nobody wears
-- A body from the workshop costs about eight times what an old one does (its solver), so small ones move at a lower rate
-- and use their far copy, and only so many are moved in one frame; whoever is large on the screen is always among them.
local PUPPETS = { 4, 8, 14 }
local LARGE = 260 -- pixels
local POSING = { 0.001, 0.002, 0.002 } -- seconds a frame for puppets, by quality; the two largest always
local UNSEEN = 6 -- on the lowest quality whoever nobody sees goes on every so many frames

local clamp, max, min, sqrt = math.clamp, math.max, math.min, math.sqrt

-- ─── The world of all pets on this client ────────────────────────────────────────────

local World = {}
World.__index = World

-- A preference right now; the kernel keeps them as Live values, a test may put in plain ones.
function World:Pref(name: string, default)
	local value = self.kernel.Prefs[name]
	if type(value) == "table" or type(value) == "function" then
		value = value()
	end
	return if value == nil then default else value
end

function World:Forget(critter)
	local list = self.list
	local i = table.find(list, critter)
	if i then
		list[i] = list[#list]
		list[#list] = nil
	end
	self.byPart[critter.hit] = nil
end

function World:Stage()
	return self.kernel.Core and self.kernel.Core.Stage
end

function World:Beat(): number
	local stage = self:Stage()
	return if stage and stage.Beat then stage.Beat() else self.now * 2
end

function World:Thin(): number
	return THIN[self.quality]
end

-- Where something is: Vector3, CFrame, critter, instance or a function that says it.
function World:Where(target): Vector3?
	local kind = typeof(target)
	if kind == "Vector3" then
		return target
	elseif kind == "CFrame" then
		return target.Position
	elseif kind == "function" then
		return self:Where(target())
	elseif kind == "Instance" then
		if target:IsA("Attachment") then
			return target.WorldPosition
		elseif target:IsA("PVInstance") then
			return target:GetPivot().Position
		end
	elseif kind == "table" and target.place then
		if target.gone then
			return nil
		end
		return target.place.Position + Vector3.new(0, target.height * 0.7, 0)
	end
	return nil
end

function World:Player(): Vector3?
	local player = self.kernel.Player
	local body = player and player.Character
	if body then
		local at = body:GetPivot().Position
		return at + Vector3.new(0, 1.5, 0)
	end
	return nil
end

local SKY = 900 -- studs: as far as a flyer can be made out

-- What a pet would look at now: food first, then who flies, the player, another pet, or just the air.
function World:Interest(critter)
	local at, h = critter.place.Position, critter.height
	for treat, till in self.treats do
		if self.now > till then
			self.treats[treat] = nil
		elseif (treat - at).Magnitude < 14 + 5 * h then
			return treat
		end
	end
	-- Somebody in the sky: hardly anybody can look away.
	if next(self.flyers) and self.rng:Next() < 0.8 then
		local best, near = nil, SKY
		for _, where in self.flyers do
			local flyer = self:Where(where)
			local away = flyer and (flyer - at).Magnitude
			if away and away < near then
				best, near = where, away
			end
		end
		if best then
			return best
		end
	end
	local roll = self.rng:Next()
	if roll < 0.42 then
		local player = self:Player()
		if player and (player - at).Magnitude < 40 + 8 * h then
			return self.player
		end
		return self.eyeOf
	elseif roll < 0.68 and #self.list > 1 then
		local other = self.list[self.rng:Int(1, #self.list)]
		if other ~= critter and (other.place.Position - at).Magnitude < 12 + 5 * max(h, other.height) then
			return other
		end
	elseif roll < 0.8 then
		return nil
	end
	local a = (self.rng:Next() - 0.5) * 2.2
	return (
		critter.place
		* CFrame.Angles(0, a, 0)
		* CFrame.new(0, h * (0.35 + self.rng:Next() * 0.8), -4 * h)
	).Position
end

-- Small things she does because she feels like it.
local IDEAS = {
	calm = { "shake", "stretch", "yawn", "sneeze", "sit" },
	happy = { "hop", "shake", "stretch", "roll", "cheer" },
	excited = { "hop", "cheer", "hop", "roll" },
	hungry = { "hop", "shake", "stretch" },
	sleepy = { "yawn", "yawn", "sit" },
	sad = { "sit", "yawn" },
	scared = { "shiver", "shake" },
	proud = { "proud", "stretch", "shake" },
}
local SOON = 1.6 -- from this share of the next form's weight on it is fetched ahead
local OWN = { calm = true, happy = true, excited = true, proud = true }

-- Her own moves need air around her: not in a pile, not beside somebody's face.
function World:_room(critter): boolean
	local at = critter.place.Position
	for _, other in self.list do
		if
			other ~= critter
			and (other.place.Position - at).Magnitude < 0.8 * (critter.height + other.height)
		then
			return false
		end
	end
	return true
end

function World:Idea(critter): string?
	if self:Pref("Motion") == false then
		return nil
	end
	if critter.puppet and OWN[critter.moodName] and critter.pixels > 60 and self.rng:Next() < 0.4 then
		self.ownFrom = self.ownFrom or 0
		if self.now >= self.ownFrom and self:_room(critter) then
			self.ownFrom = self.now + 9 -- one show at a time, or nobody knows where to look
			critter:Own()
			return nil
		end
	end
	local list = IDEAS[critter.moodName]
	local idea = list[self.rng:Int(1, #list)]
	if critter.height > 9 and (idea == "roll" or idea == "hop" or idea == "cheer") then
		idea = "stretch" -- the big ones know that the ground would answer
	end
	if idea == "sit" then
		task.delay(4 + self.rng:Next() * 6, function()
			if not critter.gone and critter:Doing() == "sit" then
				critter:Stop()
			end
		end)
	end
	return idea
end

function World:Thump(position: Vector3, power: number, by)
	local reach = 14 + 60 * power
	for _, critter in self.list do
		if critter ~= by and critter.level ~= "off" then
			local away = (critter.place.Position - position).Magnitude
			if away < reach then
				local near = power * (1 - away / reach) * clamp(6 / critter.height, 0, 1)
				if near > 0.03 then
					critter:Squash(-0.35 * near)
				end
			end
		end
	end
end

-- What is heard and seen: { sound, effect, size of the effect, anchor it comes from }. "step" and "land" are below.
local CUES: { [string]: { any } } = {
	jump = { "jump" },
	gulp = { "gulp" },
	eat = { "eat", "crumbs", 0.6, "mouth" },
	grow = { "grow" },
	sneeze = { "sneeze", "dust", 0.6, "mouth" },
	yawn = { "yawn" },
	snore = { "snore", "zzz", 0.6, "head" },
	cheer = { "cheer" },
	pet = { "purr", "hearts", 0.6, "head" },
	bump = { "bump", "stars", 0.5, "mouth" },
	trick = { "whoosh" },
	bathe = { "splash", "splash", 1, "feet" },
	coat = { nil, "sparkle", 0.8, "back" }, -- thirty at once: whoever brings the weather is heard, not they
}
-- Which landing and step she makes: "light", "heavy" or "giant".
local function weight(height: number): string
	return if height > 14 then "giant" elseif height > 5 then "heavy" else "light"
end

-- 0 kitten, 1 horse, 2 house, 3 hill (content/Big): which of the four she sounds like.
local function bodyOf(height: number): number
	return if height > 50 then 3 elseif height > 15 then 2 elseif height > 4.5 then 1 else 0
end

function World:_cue(stage, name: string, critter, power: number, show: boolean?)
	local h = critter.height
	local at = critter.place.Position
	-- Effects are made for something as big as the player; big bodies speak low and slowly.
	local size = h / 5
	local sound: any = { at = at, pitch = clamp(1.5 / sqrt(sqrt(h)), 0.45, 1.6), volume = 0.35 + 0.5 * power }
	sound.line, sound.kg = critter.line, critter.kg -- what she says herself has her own voice (Stage/Voices.luau)
	if name == "step" then
		sound.pitch = 1
		if critter.manner then -- a stuff has steps of its own (Stage/Sizes)
			sound.body, sound.stuff = bodyOf(h), critter.manner.stuff
			stage.Sound:Play("step", sound)
		else
			stage.Sound:Play("step." .. weight(h), sound)
		end
		if h > 5 then
			stage.Fx:Burst("step", at, { size = size * 0.7 })
			stage.Camera:Shake(0.3 * clamp(h / 34, 0, 1) * power, at)
		end
	elseif name == "poke" then
		sound.pitch = 1
		sound.body, sound.stuff = bodyOf(h), critter.manner and critter.manner.stuff
		stage.Sound:Play("poke", sound)
	elseif name == "land" then
		if show then
			stage.Moment("land." .. weight(h), at, { size = clamp(h / 12, 0.6, 3) })
			return
		end
		if critter.manner then
			sound.pitch = 1
			sound.body, sound.stuff, sound.force = bodyOf(h), critter.manner.stuff, power
			stage.Sound:Play("drop", sound)
		else
			stage.Sound:Play(if h > 5 then "thud" else "land", sound)
		end
		stage.Fx:Burst("land", at, { size = size * (0.45 + 0.35 * power) })
		if h > 5 then
			stage.Camera:Shake((0.15 + 0.5 * clamp(h / 34, 0, 1)) * power, at)
		end
	elseif name == "evolve" or name == "burst" then
		local middle = at + Vector3.new(0, h * 0.5, 0)
		local options = { size = size, colour = critter.row.glow, craft = critter.row.world }
		if show and name == "evolve" then
			critter.moment = stage.Moment("evolve", middle, options)
		elseif not show and name == "burst" then
			stage.Sound:Play("evolve", sound)
			stage.Fx:Burst("rare", middle, options)
			stage.Fx:Wave(at, options)
			stage.Camera:Shake(0.3, at)
		end
	else
		local cue = CUES[name]
		if cue[1] then
			stage.Sound:Play(cue[1], sound)
		end
		if cue[2] and not (name == "coat" and critter.glow == 0) then
			local how = { size = size * cue[3], colour = critter.coat and critter.coat.glow }
			stage.Fx:Burst(
				cue[2],
				critter.place * critter:Local(cue[4]),
				if name == "coat" then how else { size = how.size }
			)
		end
	end
end

-- Something happened that is heard, seen or felt. The one place where critters talk to the stage.
-- show: this is the player's own big moment, with the lens, the held picture and the buzz.
function World:Cue(name: string, critter, power: number, show: boolean?)
	local h = critter.height
	if critter.quiet or critter.level == "off" or name == "step" and h < 2.5 then
		return
	end
	local at = critter.place.Position
	if h > 9 and (name == "step" or name == "land") then
		self:Thump(at, clamp(h / 40, 0, 1) * power, critter)
	elseif name == "burst" then
		self:Thump(at, 0.3 + 0.5 * clamp(h / 34, 0, 1), critter)
	end
	local stage = self:Stage()
	if not stage or not show and h / max(1, (at - self.eye).Magnitude) < 0.01 then
		return
	end
	local ok, problem = pcall(self._cue, self, stage, name, critter, power, show)
	if not ok and not self.told then
		self.told = true
		warn("[Critters] the stage did not like a cue: " .. tostring(problem))
	end
end

-- The rule of the crowd (design/wild/NUMBERS.md 14.11), where Limits has `crowd` and more bodies than that are in sight: full
-- bodies only for the own three, for whoever is fought, held or woken near, and for those the three nearest players ride. Who
-- runs behind somebody else is not drawn. All others wear the light body and move a little more simply.
local CROWD = 24
local RIDERS = 3
local HILL = 200 -- studs; further away a woken hill is one of the many, too

function World:_crowded(list: { any }, limits: any): boolean
	local seen, ridden = 0, {}
	for _, critter in list do
		critter.simple, critter.named = false, false
		if critter.score > 0 then
			seen += 1
			if critter.role == "ridden" and not critter.own then
				table.insert(ridden, critter)
			end
		end
	end
	-- A few fewer than at the start before it ends, so nobody flickers at the edge.
	if not limits.crowd or seen <= (if self.crowd then CROWD - 6 else CROWD) then
		return false
	end
	table.sort(ridden, function(a, b)
		return a.range < b.range
	end)
	for i = #ridden, RIDERS + 1, -1 do
		ridden[i] = nil
	end
	for _, critter in list do
		local role = critter.role
		if critter.own or critter.portrait or critter.score < 0 then
			continue
		elseif role == "tail" then
			critter.score = -1
		elseif role == "close" or role == "hill" and critter.range < HILL or table.find(ridden, critter) then
			critter.score *= 4
			critter.named = true
		else
			critter.simple = true
		end
	end
	return true
end

-- How many, the nearest first, have all of what a coat brings (2), and up to which one there is a thin glitter (1).
local GLOW = { { 3, 8 }, { 8, 20 }, { 14, 40 } }

-- list: the nearest first, with their levels.
function World:_shine(list: { any })
	local most, thin = GLOW[self.quality][1], GLOW[self.quality][2]
	local n = 0
	for _, critter in list do
		if critter.coat and critter.level ~= "off" then
			n += 1
			local held = if critter.glow == 2 then 2 else 0 -- a little late, or it flickers at the edge
			local glow = if critter.portrait or n <= most + held then 2 elseif n <= thin then 1 else 0
			if glow ~= critter.glow then
				critter.glow = glow
				critter.looks:Level(critter.level)
				critter.wear:Level(critter.level)
			end
		end
	end
end

-- Paints a coat for all who are in sight, before they need it.
function World:Ahead(id: string, seconds: number?)
	local coat = Coats.ById[id]
	assert(coat, "Critters: there is no coat called " .. tostring(id))
	local ahead = self.ahead
	if not ahead or ahead.coat ~= coat then
		self:_behind()
		self.ahead = { coat = coat, till = 0, backs = {} }
	end
	self.ahead.till = math.max(self.ahead.till, self.now + (seconds or 20))
	self.rankIn = 0
end

function World:_behind()
	for _, back in self.ahead and self.ahead.backs or {} do
		back()
	end
	self.ahead = nil
end

function World:_paintAhead(list: { any })
	local ahead = self.ahead
	if not ahead then
		return
	elseif self.now > ahead.till then
		self:_behind()
		return
	end
	local look = Looks.skin(ahead.coat)
	for _, critter in list do
		local puppet = critter.puppet
		local from = puppet and puppet.parts[1] and puppet.parts[1].from
		if from and critter.level ~= "off" and not critter.portrait and not ahead.backs[from.key] then
			local kept = self.meshes:Kept(from)
			if kept then
				ahead.backs[from.key] = self.skins:Over(
					from.key,
					kept,
					ahead.coat.id,
					look,
					function() end,
					true
				)
			end
		end
	end
end

-- Who may have a full body, who a light one, and how often each is posed.
function World:_rank()
	Shelf.settle() -- the monsters of other lands and much else come while she looks round
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local cf = camera.CFrame
	self.eye = cf.Position
	local look = cf.LookVector
	local focal = camera.ViewportSize.Y / 2 / math.tan(math.rad(camera.FieldOfView) / 2)
	local list = table.clone(self.list)
	for _, critter in list do
		if critter.waiting then
			critter:_arrive()
		end
		local to = critter.place.Position + Vector3.new(0, critter.height / 2, 0) - self.eye
		local away = to.Magnitude
		local size = critter.height
		local behind = away > size * 2 and to:Dot(look) < -size
		local pixels = size * focal / max(1, away - size * 0.5)
		critter.pixels = if behind then pixels * 0.05 else pixels
		if critter.waiting and critter.pixels > SEEN then
			Here.want(critter.line) -- she is sent for with the next look
		end
		critter.range = away
		critter.score = if critter.portrait
			then 1e9
			elseif away > FAR * max(1, size / 3) then -1
			else critter.pixels * (if critter.own then 4 else 1) + (if critter.show
					or #critter.acts > 0
				then 30
				else 0)
	end
	local limits = self.limits[self.quality]
	self.crowd = self:_crowded(list, limits)
	table.sort(list, function(a, b)
		if a.score == b.score then
			return a.id < b.id
		end
		return a.score > b.score
	end)
	local fulls = if self.crowd then limits.named else limits.full
	local lights = if self.crowd then limits.crowd else limits.light
	for index, critter in list do
		-- the one I ride as well: it runs under my eyes, a picture left out is a jolt
		critter.first = (index <= 2 or critter.own and critter.ridden ~= nil) and not critter.portrait
	end
	-- No room for one more full body: whoever wears a light one keeps it until somebody has gone.
	local packed = self.meshes:Weight() + self.skins:Weight() > limits.mb
	for _, critter in list do
		local level = critter.detail
		if critter.portrait then
			level = "full"
		elseif critter.score < 0 then
			level = "off"
		elseif
			level == "light"
			or critter.simple and level ~= "full"
			or level ~= "full"
				and (fulls <= 0 or packed and critter.puppet and not self.meshes:Has(
					critter.name,
					false,
					critter.dress
				))
		then
			level = if lights > 0 then "light" else "off"
			lights -= 1
		elseif critter.level == "light" and critter.pixels < 45 and level ~= "full" then
			level = "light" -- too small to be worth the change
			lights -= 1
		elseif
			critter.puppet
			and level ~= "full"
			and critter.pixels
				< (if critter.level == "light" and critter.ranked and not critter.named then 72 else 50)
		then
			level = "light" -- in the place of a full one when all light ones are given away
			if lights > 0 then
				lights -= 1
			elseif fulls > 0 then
				fulls -= 1
			else
				level = "off"
			end
		else
			level = "full"
			fulls -= 1
		end
		critter.ranked = true
		if critter.level ~= level then
			critter:_level(level)
		end
		local pixels = critter.pixels
		critter.every = if pixels >= 120
			then 0
			elseif pixels >= 60 then 1 / 30
			elseif pixels >= 25 then 1 / 15
			else 1 / 8
		if
			critter.puppet
			and not critter.waiting
			and critter.own
			and critter.form < 4
			and level == "full"
			and not critter.portrait
			and not packed
		then
			-- She will need her next body soon: it is fetched while she still eats.
			if Laws.form(critter.kg * SOON) > critter.form then
				local form = critter.form + 1
				self.meshes:Get(Rig.formOf(critter.line, form), false, nil, critter:Clothe(form))
			end
		end
		if critter.puppet then
			local drawn = critter.manner and critter.manner.every or 0 -- pictures made by hand
			critter.every = if pixels >= 200 or critter.ridden and (critter.own or pixels >= 90)
				then 0
				elseif pixels >= 110 then 1 / 30
				elseif pixels >= 50 then 1 / 20
				else 1 / 10
			if critter.every < 1 / 20 and critter:Doing() == "sleep" then
				critter.every = 1 / 20 -- breathing is slow
			end
			critter.every = max(critter.every, drawn, if critter.simple then 1 / 15 else 0)
		end
		if critter.portrait then
			critter.every = 1 / 30
		end
	end
	self:_shine(list)
	self:_paintAhead(list)
end

function World:_step(dt: number)
	local stage = self:Stage()
	if stage and stage.Time then
		dt *= stage.Time()
	end
	dt = min(dt, 0.25)
	self.now += dt
	local quality = clamp(self:Pref("Quality", 3), 1, 3)
	if quality ~= self.quality then
		self.quality = quality
		self.rankIn = 0
		for _, critter in self.list do
			critter.looks:Level(critter.level)
			critter.wear:Level(critter.level)
		end
		self.sparks:Quality(quality)
	end
	self.tidyIn = (self.tidyIn or TIDY) - dt
	if self.tidyIn <= 0 then
		self.tidyIn = TIDY
		self.meshes:Tidy(self.list, self.limits[quality])
		self.skins:Tidy(TIDY)
	end
	self.rankIn -= dt
	if self.rankIn <= 0 then
		self.rankIn = RANK_EVERY
		self:_rank()
	elseif Workspace.CurrentCamera then
		self.eye = Workspace.CurrentCamera.CFrame.Position
	end

	local parts, frames = self.parts, self.frames
	table.clear(parts)
	table.clear(frames)
	local count = 0
	local list = self.list
	local left = PUPPETS[self.quality]
	local all = #list
	local till = os.clock() + POSING[self.quality]
	self.turn = if all > 0 then (self.turn or 0) % all + 1 else 0
	for n = all, 1, -1 do
		-- Another one begins every frame, so that nobody always comes too late. (Whoever goes in the middle of this moves
		-- the last one to its place: that one waits a frame.)
		local critter = list[(n + self.turn) % all + 1]
		if critter then
			local step = dt + (critter.owed or 0)
			if
				quality == 1
				and critter.level == "off"
				and not critter.show
				and (critter.waits or 0) < UNSEEN - 1
				and step < 0.2
			then
				critter.owed, critter.waits = step, (critter.waits or 0) + 1
				continue
			end
			critter.owed, critter.waits = nil, nil
			critter:_move(step)
			if critter.level == "off" or critter.gone then -- gone: whoever waited for her took her away as she arrived
				continue
			end
			critter.since += dt
			-- Large in the picture, the nearest frame: every second one is every second one.
			local early = if critter.portrait or critter.every > 1 / 30 then 0 else dt * 0.5
			local due = critter.now or critter.since >= critter.every - early
			if due and critter.puppet and not critter.portrait and not critter.show then
				if critter.first then -- one of the two largest: always
					left += 1
				elseif os.clock() > till or left <= 0 and critter.pixels < LARGE and not critter.fresh then
					due = false
				end
				left -= if due then 1 else 0
			end
			if due then
				local since = if critter.since > 0.3 then dt else critter.since
				critter.since = 0
				critter.now = false
				critter:_pose(since)
			end
			if critter.moved then
				critter.moved = false
				local place = critter.place
				if critter.stood and critter.manner and critter.manner.every and not critter.driven then
					place = critter.stood -- a figure moved by hand goes from picture to picture with all of her
				end
				local own, locals = critter.parts, critter.locals
				if critter.portrait then
					for n = 1, critter.count do
						own[n].CFrame = place * locals[n]
					end
					if critter.refit then
						critter.refit = false
						critter.portrait:Measure()
					end
				else
					for n = 1, critter.count do
						count += 1
						parts[count], frames[count] = own[n], place * locals[n]
					end
				end
			end
		end
	end
	if count > 0 then
		Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
	if Workspace.CurrentCamera then
		self.inside:Step(list, Workspace.CurrentCamera.CFrame.Position, dt)
	end
	self.sparks:Step(dt)
end

-- ─── The layer ───────────────────────────────────────────────────────────────────────

local world

local function lidSet()
	local set = {}
	for i = 1, 2 do
		set[i] = {
			lid = Wear.piece("ball", Vector3.one * 0.1, Color3.new(1, 1, 1)),
			a = Wear.piece("ball", Vector3.one * 0.1, Color3.fromRGB(38, 28, 48)),
			b = Wear.piece("ball", Vector3.one * 0.1, Color3.fromRGB(38, 28, 48)),
			closed = -1,
		}
	end
	return set
end

function Critters.Attach(kernel)
	if world then
		Critters.Detach()
	end
	local bin = Bin.new()
	-- Shapes the server keeps (system bodies) are asked for when they are needed.
	Shapes.Ask = kernel.Net
		and function(line: string, copy: string, from: number)
			local ok, answer = kernel.Net:Request("Bodies.Get", { line = line, copy = copy, from = from })
			return if ok then answer else nil
		end
	local folder = Instance.new("Folder")
	folder.Name = "Critters"
	folder.Parent = Workspace
	bin:Add(folder)
	Here.begin()
	world = setmetatable({
		kernel = kernel,
		bin = bin,
		folder = folder,
		meshes = Meshes.new(),
		limits = Limits[Release.Set] or Limits.wild,
		skins = Skins.new(),
		sparks = Sparks.new(folder),
		inside = Inside.new(), -- whoever has the camera in her body
		rng = Rng.new(Rng.seed("critters")),
		list = {},
		byPart = setmetatable({}, { __mode = "k" }),
		treats = {},
		flyers = {},
		measured = {}, -- how much room a form takes in a picture (Picture)
		parts = {},
		frames = {},
		made = 0,
		now = 0,
		rankIn = 0,
		quality = 3,
		eye = Vector3.zero,
	}, World)
	local mine = world
	mine.player = function()
		return mine:Player()
	end
	mine.eyeOf = function()
		return mine.eye
	end
	-- Lids at rest lie in a folder nobody sees. Those that went down with a pet's model (a screen that closed destroys
	-- the picture before the pet in it hears of it) cannot go there any more and are dropped.
	local drawer = bin:Add(Instance.new("Folder"))
	mine.lids = Pool.new({
		max = 32,
		create = lidSet,
		reset = function(set)
			return (
				pcall(function()
					for _, eye in set do
						eye.lid.Parent, eye.a.Parent, eye.b.Parent = drawer, drawer, drawer
					end
				end)
			)
		end,
		free = function(set)
			for _, eye in set do
				eye.lid:Destroy()
				eye.a:Destroy()
				eye.b:Destroy()
			end
		end,
	})
	bin:Add(function()
		mine.inside:Clear()
		for _, critter in table.clone(mine.list) do
			critter:Destroy()
		end
		mine.sparks:Destroy()
		mine.lids:Destroy()
		mine.meshes:Destroy()
		mine.skins:Destroy()
	end)
	bin:Add(kernel.Steps:Add(function(dt)
		mine:_step(dt)
	end, { name = "Critters.Pose" }))
	Critters.World = mine
end

-- Ends everything (tests, and a second Attach).
function Critters.Detach()
	if world then
		local old = world
		world = nil
		Critters.World = nil
		old.bin:Destroy()
	end
end

function Critters.New(options)
	assert(world, "Critters.Attach(kernel) has not run")
	local critter = Critter.new(world, options)
	table.insert(world.list, critter)
	world.byPart[critter.hit] = critter
	world.rankIn = 0
	return critter
end

function Critters.Portrait(line: string, form: number, options)
	options = options or {}
	local frame = Instance.new("ViewportFrame")
	frame.Name = "Portrait"
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 1)
	frame.Ambient = Color3.fromRGB(196, 190, 214)
	frame.LightColor = Color3.fromRGB(255, 250, 238)
	frame.LightDirection = Vector3.new(-0.5, -1, 0.7)
	local room = Instance.new("WorldModel")
	room.Parent = frame
	local critter = Critters.New({
		line = line,
		form = form,
		coat = options.coat,
		stuff = options.stuff,
		rank = options.rank,
		outfit = options.outfit,
		size = 4,
		quiet = true,
		still = true,
		portrait = true,
		parent = room,
	})
	critter.home = room
	critter.spin = if options.turn == true then 0.5 else options.turn or nil
	local picture = Picture.new(critter, frame, options.zoom and Picture.SHARE * options.zoom)
	critter.portrait = picture
	if not critter.spin then -- at whoever looks at the picture
		critter:LookAt(function()
			return picture.camera.CFrame.Position
		end)
	end
	critter:Place(CFrame.identity)
	picture.camera.CFrame = CFrame.new(Picture.SIDE * 20) -- her eyes know where to look before she is measured
	picture:Measure()
	if options.act then
		critter:Do(options.act, options)
	end
	frame.Destroying:Connect(function()
		critter:Destroy()
	end)
	return frame, critter
end

function Critters.Treat(position: Vector3, seconds: number?)
	if world then
		world.treats[position] = world.now + (seconds or 4)
	end
end

function Critters.Watch(key: any, where: any?)
	if not world then
		return
	end
	if where ~= nil and world.flyers[key] == nil then
		-- One after the other they notice.
		for _, critter in world.list do
			critter.nextLook = math.min(critter.nextLook, 0.1 + world.rng:Next() * 0.7)
		end
	end
	world.flyers[key] = where
end

function Critters.Floor(fn: ((number, number) -> number?)?)
	if world then
		world.floor = fn
	end
end

function Critters.FromPart(part: Instance?)
	return world and part and world.byPart[part]
end

function Critters.Near(position: Vector3, radius: number)
	local out = {}
	for _, critter in if world then world.list else {} do
		if (critter.place.Position - position).Magnitude <= radius then
			table.insert(out, critter)
		end
	end
	return out
end

function Critters.Thump(position: Vector3, power: number)
	if world then
		world:Thump(position, power)
	end
end

-- What the guard of the camera asks (Stage/Guard): the ground, and every body that is not the player's own as a ball.
local scene: any = { bodies = nil, height = nil }
local balls: { any } = {}
scene.bodies = function()
	return balls
end
function Critters.Scene(): any
	if not world or not world.floor then
		return nil
	end
	scene.height = world.floor
	local count = 0
	for _, critter in world.list do
		if not critter.own and critter.level ~= "off" and critter.height > 1.5 then
			count += 1
			local ball = balls[count]
			if not ball then
				ball = {}
				balls[count] = ball
			end
			ball.at = critter.place.Position + Vector3.new(0, critter.height * 0.45, 0)
			ball.r, ball.who = critter.height * 0.36, critter
		end
	end
	for i = #balls, count + 1, -1 do
		balls[i] = nil
	end
	return scene
end

function Critters.Through(bodies: { any }, glass: { [any]: any }, own: any?)
	if world then
		world.inside:Told(bodies, glass, own)
	end
end

function Critters.List()
	return if world then table.clone(world.list) else {}
end

function Critters.Preload(line: string, form: number, stuff: string?)
	Here.want(line)
	if world and Here.of(line) then
		local name = Rig.formOf(line, form)
		world.meshes:Get(name, false, nil, if Rig.get(name).kit then Stuffs.dress(line, stuff) else nil)
	end
end

local function four(whose: string, line: string?, stuff: string?, form: number?): boolean
	if not world then
		return false
	end
	local list = {}
	if line then
		Here.want(line)
	end
	if line and not Here.of(line) then
		return false
	elseif line then
		local first = form or 1
		for i = 0, 3 do
			local name = Rig.formOf(line, (first - 1 + i) % 4 + 1)
			table.insert(list, { name, if Rig.get(name).kit then Stuffs.dress(line, stuff) else nil })
		end
	end
	world.meshes:Mine(list, whose)
	for _, one in list do
		if not world.meshes:Has(one[1], false, one[2]) then
			return false
		end
	end
	return true
end

function Critters.Mine(line: string?, stuff: string?, form: number?): boolean
	return four("mine", line, stuff, form)
end

function Critters.Foe(line: string?, stuff: string?, form: number?): boolean
	return four("foe", line, stuff, form)
end

function Critters.Ahead(coat: string, seconds: number?)
	if world then
		world:Ahead(coat, seconds)
	end
end

function Critters.Height(kg: number): number
	return Laws.bodyStuds(kg)
end

function Critters.Stats()
	local stats = { all = 0, full = 0, light = 0, off = 0 } :: any
	for _, critter in if world then world.list else {} do
		stats.all += 1
		stats[critter.level] += 1
	end
	stats.writes, stats.sizes, stats.bones = Pose.count()
	stats.mb, stats.bodies = 0, 0
	if world then
		stats.mb, stats.bodies = world.meshes:Weight()
		stats.coats, stats.painted = world.skins:Weight()
		stats.made = world.meshes:Made()
	end
	return stats
end

return Critters
