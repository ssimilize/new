--[[
	Dusk, client: the giant who comes over the horizon at every third sunset. Everything follows from global.Dusk.now and the time.

	API
	  Dusk:Now() -> see | nil           Dusk:_step(dt)     scenes
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Dusk.Config)
local Visit = require(ReplicatedStorage.Systems.Dusk.Visit)
local Wishes = require(ReplicatedStorage.Systems.Dusk.Wishes)
local Joy = require(ReplicatedStorage.Systems.Dusk.Joy)
local Table = require(script.Table)

local Dusk = { Name = "Dusk", Dependencies = { "Land", "Mount" }, OptionalDependencies = { "Hud" } }

local ctx: any
local figure: any = nil
local made: any = nil
local board: any = nil
local mark: any = nil
local was = 0
local squash, speed = 1, 0 -- a spring: all of them are soft
local flown = -1 -- the last beat of his joy that has thrown me
local high = 0
local turn = 0 -- frames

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
		figure, made = nil, nil
	end
	if board then
		board:Destroy()
		board = nil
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

-- Wherever he comes down in his joy, whoever stands near flies up: the farther away, the later and the lower.
local function throws(see: any, now: number)
	local n = Joy.beat(see, now)
	local Mount = ctx:Get("Mount")
	local at = Mount:Place()
	if not at or Mount:Busy() then
		return
	end
	for k = math.max(1, n - 2), n do -- a wave may run longer than a beat
		local hit = Joy.hit(see, k)
		local far = math.sqrt((at.X - hit.x) ^ 2 + (at.Z - hit.z) ^ 2)
		local since = now - see.since - k * Config.ById[see.giant].joy - Joy.wave(hit, far)
		if flown < k and far < hit.reach and since >= 0 and since < 0.4 then
			flown = k
			if at.Y - ground(at.X, at.Z) < 6 then
				Mount:Fling(hit.up * (1 - 0.4 * far / hit.reach))
				ctx.Stage.Sound:Play("bounce", { at = at.Position, pitch = 1.1 - 0.1 * Mount:Size() })
			end
			return
		end
	end
end

-- Read when he comes, not before: there are five of them, and one comes.
local function figureOf(row: any): any
	local name = string.upper(string.sub(row.figure, 1, 1)) .. string.sub(row.figure, 2)
	return (require :: any)(script.Figures[name])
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
	if now < see.at - Config.TOLD then
		return
	end
	local row = Config.ById[see.giant]
	if not figure then
		local Figure = figureOf(row)
		local eyes = workspace.CurrentCamera.CFrame.Position
		if (eyes - Vector3.new(see.x, 0, see.z)).Magnitude > 3200 then
			return
		end
		local ready = ctx.World.Kit:Expect(Figure.Names())
		ctx.World.Kit:Expect(Table.Names(row))
		if not ready then
			return
		end
		figure, made = Figure.new(ctx, row.scale), see.giant .. see.at
		was = now
		local Hud = ctx:Get("Hud")
		mark = Hud
			and Hud:Mark("dusk", {
				icon = row.icon,
				x = see.x,
				z = see.z,
				up = row.high,
				till = see.at + Config.LONG,
				order = 4,
			})
	end
	-- What stands round him may come later than he does: his first wish is 45 seconds away.
	if not board and ctx.World.Kit:Expect(Table.Names(row)) then
		board = Table.new(ctx, floor, row)
	end
	if now < see.at then
		return
	end
	local x, z, hop, way = Visit.at(see, now)
	local at = Vector3.new(x, ground(x, z), z)
	if row.gait.bang > 0 and Visit.landed(see, was, now) then
		bang(at, row.gait.bang)
	end
	local lift = 0
	if see.mood == "joy" then
		local n, share = Joy.beat(see, now)
		if n > Joy.beat(see, was) then
			local hit = Joy.hit(see, n)
			local spot = Vector3.new(hit.x, ground(hit.x, hit.z), hit.z)
			if hit.soft then
				ctx.Stage.Fx:Burst("bubbles", spot + Vector3.new(0, 30, 0), { size = 9 })
				ctx.Stage.Fx:Wave(
					spot + Vector3.new(0, 1.5, 0),
					{ size = 8, colour = Color3.fromRGB(255, 226, 140) }
				)
			else
				bang(spot, math.min(0.9, row.joy / 3))
			end
			if n % math.max(1, math.floor(3 / row.joy)) == 0 then
				ctx.Stage.Fx:Burst("confetti", at + Vector3.new(0, row.high, 0), { size = 9 })
			end
		end
		if see.giant == "king" then
			local fly = math.clamp((share - 0.45) / 0.55, 0, 1)
			hop = 34 * 4 * fly * (1 - fly)
			lift = 0.12 * math.sin(math.clamp(share / 0.45, 0, 1) * math.pi)
		end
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
	local how = {
		eyes = eyes,
		wish = see.mood == "wish" and see.wish or nil,
		see = see,
		way = way,
		fly = if way ~= 0 then hop / row.gait.arc else 0, -- how high he is in his hop, 0 to 1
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
	}
	if board then
		board:Pose(how, see, now)
	end
	-- Seen over the hills he need not move in every frame.
	local far = (workspace.CurrentCamera.CFrame.Position - base).Magnitude
	turn += 1
	if turn % (if far > 1800 then 3 elseif far > 900 then 2 else 1) == 0 then
		figure:Pose(CFrame.lookAt(base, base - face), how)
	end
	if not board then
		return
	end
	board:Step(
		dt,
		now,
		if see.mood == "wish" or see.mood == "glad" and (see.wish == "tower" or see.play) then see else nil
	)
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
		if board then
			local me = game:GetService("Players").LocalPlayer
			board:Fact(fact, me ~= nil and fact.user == me.UserId)
		end
		if fact.what == "wish" then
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
