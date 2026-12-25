--[[
	Dusk, client: the giant who comes over the horizon at every third sunset. Everything follows from global.Dusk.now and the time.

	API
	  Dusk:Now() -> see | nil           Dusk:_step(dt)     scenes
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Dusk.Config)
local Visit = require(ReplicatedStorage.Systems.Dusk.Visit)
local Wishes = require(ReplicatedStorage.Systems.Dusk.Wishes)
local King = require(script.Figures.King)
local Kitten = require(script.Figures.Kitten)
local Table = require(script.Table)

local Dusk = { Name = "Dusk", Dependencies = { "Land", "Mount" }, OptionalDependencies = { "Hud" } }

local FIGURES: { [string]: any } = { king = King, kitten = Kitten }
local WAVE = 90 -- studs a second: how fast his jump runs through the ground

local ctx: any
local figure: any = nil
local made: any = nil
local board: any = nil
local mark: any = nil
local was = 0
local squash, speed = 1, 0 -- a spring: he is a pudding
local flown = -1 -- the last of his jumps that has thrown me
local high = 0

function Dusk:Now(): any
	return ctx.Store:Get("global.Dusk.now") or nil
end

local function ground(x: number, z: number): number
	return math.max(ctx:Get("Land"):Height(x, z), 0)
end

-- What stands round him stands on the ground, also when it is something to stand on itself.
local function floor(x: number, z: number): number
	return math.max(ctx:Get("Land"):Floor(x, z), 0)
end

local function clear()
	if figure then
		figure:Destroy()
		board:Destroy()
		figure, board, made = nil, nil, nil
	end
	if mark then
		mark()
		mark = nil
	end
	squash, speed, flown = 1, 0, -1
end

local function bang(at: Vector3, power: number)
	local Stage = ctx.Stage
	Stage.Sound:Play("giant.step", { at = at })
	Stage.Fx:Burst("dust", at, { size = 9 * power, ground = at.Y })
	Stage.Fx:Wave(at + Vector3.new(0, 1.5, 0), { size = 12 * power, colour = Color3.fromRGB(255, 214, 150) })
	Stage.Ground:Jolt(at, power)
	Stage.Camera:Shake(0.45 * power, at)
	speed -= 5 * power
end

-- Each of his jumps throws whoever stands near; the farther away, the later and the lower.
local function throws(see: any, now: number)
	local n, share = Visit.jumps(see, now)
	local Mount = ctx:Get("Mount")
	local at = Mount:Place()
	if not at or Mount:Busy() then
		return
	end
	local far = math.sqrt((at.X - see.x) ^ 2 + (at.Z - see.z) ^ 2)
	local since = share * Config.BEAT - far / WAVE
	if flown ~= n and n > 0 and far < Config.THROW and since >= 0 and since < 0.4 then
		flown = n
		if at.Y - ground(at.X, at.Z) < 6 then
			Mount:Fling(74 - 30 * far / Config.THROW)
			ctx.Stage.Sound:Play("boing", { at = at.Position, pitch = 1.1 - 0.1 * Mount:Size() })
		end
	end
end

local function says(see: any, what: string, at: Vector3)
	local voice = Config.ById[see.giant].voice
	if voice then
		ctx.Stage.Sound:Voice(voice, what, { body = 3, at = at })
	end
end

local function step(dt: number)
	local see, now = Dusk:Now(), ctx:Now()
	if not see or made and made ~= see.giant .. see.at then
		clear()
		if not see then
			return
		end
	end
	if now < see.at - 20 then
		return
	end
	local row = Config.ById[see.giant]
	local Figure = FIGURES[row.figure]
	if not figure then
		local eyes = workspace.CurrentCamera.CFrame.Position
		if (eyes - Vector3.new(see.x, 0, see.z)).Magnitude > 3200 then
			return
		end
		local names = Figure.Names()
		for _, name in Table.Names(row) do
			table.insert(names, name)
		end
		if not ctx.World.Kit:Expect(names) then
			return
		end
		figure, board, made = Figure.new(ctx, row.scale), Table.new(ctx, floor, row), see.giant .. see.at
		was = now
		local Hud = ctx:Get("Hud")
		mark = Hud
			and Hud:Mark(
				"dusk",
				{ icon = "crown", x = see.x, z = see.z, up = 90, till = see.at + Config.LONG, order = 4 }
			)
	end
	if now < see.at then
		return
	end
	local x, z, hop, way = Visit.at(see, now)
	local at = Vector3.new(x, ground(x, z), z)
	if Visit.landed(see, was, now) then
		bang(at, 1)
	end
	local lift = 0
	if see.mood == "joy" then
		local n, share = Visit.jumps(see, now)
		local before = Visit.jumps(see, was)
		if n > before then
			bang(at, 0.9)
			ctx.Stage.Fx:Burst("confetti", at + Vector3.new(0, row.high, 0), { size = 9 })
		end
		local fly = math.clamp((share - 0.45) / 0.55, 0, 1)
		hop = 34 * 4 * fly * (1 - fly)
		lift = 0.12 * math.sin(math.clamp(share / 0.45, 0, 1) * math.pi)
		throws(see, now)
	end
	was = now
	-- A spring around how he was made; in the air he is long, before he jumps he crouches.
	local rising = hop - high
	high = hop
	local want = 1 - lift + math.clamp(rising * 0.05, -0.12, 0.16)
	for _ = 1, 2 do
		speed += ((want - squash) * 190 - speed * 7) * math.min(dt, 1 / 20) / 2
		squash = math.clamp(squash + speed * math.min(dt, 1 / 20) / 2, 0.66, 1.3)
	end
	local face = Vector3.new(-see.fx, 0, -see.fz) * (if way == -1 then -1 else 1)
	local base = at + Vector3.new(0, hop, 0)
	-- What he looks at: the star, the tower; else me, when I am near. Never where the lost thing is.
	local eyes = nil
	if see.mood == "wish" and see.wish == "race" then
		local sx, sz = Wishes.star(see, now)
		eyes = Vector3.new(sx, at.Y + 8, sz)
	elseif see.mood == "wish" and see.wish == "tower" then
		local tx, tz = Wishes.plate(see, see.plates)
		eyes = Vector3.new(tx, at.Y + 10 + Wishes.lift(see, see.plates, now), tz)
	else
		local mine = ctx:Get("Mount"):Place()
		eyes = if mine and (mine.Position - at).Magnitude < Config.NEAR then mine.Position else nil
	end
	figure:Pose(CFrame.lookAt(base, base - face), {
		eyes = eyes,
		wish = see.mood == "wish" and see.wish or nil,
		now = now,
		mood = see.mood,
		squash = squash,
		share = if see.mood == "wish" then see.share else 0,
		hop = math.clamp(math.abs(speed) * 0.25, 0, 1),
		bare = see.wish == "cherry" and see.mood == "wish",
		open = if see.mood ~= "wish"
			then 0
			elseif see.wish == "hug" then 1
			elseif see.wish == "tower" then see.share
			else 0,
	})
	board:Step(dt, now, if see.mood == "wish" or see.mood == "glad" and see.wish == "tower" then see else nil)
end

function Dusk:_step(dt: number)
	step(dt)
end

function Dusk.Init(context)
	ctx = context
	ctx.Net:On("Fact", function(fact)
		local see = Dusk:Now()
		if not see then
			return
		end
		local at = Vector3.new(see.x, ground(see.x, see.z) + 40, see.z)
		if fact.what == "found" and board then
			board:Found(fact.x, fact.z)
		elseif fact.what == "wish" then
			ctx.Stage.Sound:Play("giant.look", { at = at })
			says(see, "asks", at)
		elseif fact.what == "glad" and fact.granted then
			ctx.Stage.Sound:Play("cheer", { at = at })
			says(see, "happy", at)
			ctx.Stage.Fx:Burst("hearts", at + Vector3.new(0, 50, 0), { size = 8 })
		end
	end)
	ctx.Net:On("Thanks", function()
		ctx.Stage.Sound:Play("cheer")
		ctx.Stage.Fx:Confetti()
	end)
end

function Dusk.Start()
	ctx.Store:WhenReady(function()
		ctx:Get("Land"):RegisterTop("dusk", function(x, z)
			local see = Dusk:Now()
			local up = see and Wishes.top(see, x, z, ctx:Now())
			return if up then floor(x, z) + up else nil
		end)
		ctx:OnStep(step, { name = "Dusk" })
		ctx.Bin:Add(clear)
	end)
end

return Dusk
