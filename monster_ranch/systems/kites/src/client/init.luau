--[[
	Kites, client. Here only what one sees from far away: when the wind is up, three large kites of cloth stand over the hill, on ropes that go up
	into the clouds. The hill itself (Hill, Kite, Mine) is read when she comes near, and taken down a minute after she has gone.

	Store     global.Kites.hills, .lines (server/init)      Net   Caught, Sheep, Nosed, Done
	API
	  Kites:Mine() -> kite | nil       the one she holds       Kites:Hill() -> hill | nil       Kites:Near(id | nil)   scenes: this hill, now
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Systems.Kites.Config)

local Kites = {
	Name = "Kites",
	Dependencies = { "Big", "Land", "Mount", "Folk" },
	OptionalDependencies = { "Hud", "Hero" },
}

local NEAR, AWAY, KEEPS = 500, 700, 60 -- studs, studs, seconds
local PATIENT = 3 -- seconds it waits for its shapes; then the hill stands there with what there is
local BEHIND = 110 -- studs down wind of the reels their ropes begin: whoever holds a rope herself has nothing in front of her eyes
local FAR = 2600 -- from further away there is nothing to see
local CLOTH = { -- to the side, ahead, how high, how large, the colour of its rope
	{ "far_star", -34, 62, 176, 1, Color3.fromRGB(255, 201, 60) },
	{ "far_fish", 40, 90, 226, 1.15, Color3.fromRGB(255, 127, 168) },
	{ "far_cloud", 4, 140, 292, 1.35, Color3.fromRGB(155, 123, 255) },
}

local ctx: any
local hill: any = nil
local gone, came = 0, 0
local signs: { [string]: any } = {}
local time = 0

function Kites:Hill(): any
	return hill
end

function Kites:Mine(): any
	return hill and hill.mine and hill.mine.kite or nil
end

local function eyes(): Vector3
	local at = ctx:Get("Mount"):Place()
	return at.Position
end

-- ─── From far away ───────────────────────────────────────────────────────────────────

local function raise(id: string): any
	local Rope = require(script.Rope)
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "KitesFar", workspace
	local sign = { folder = folder, rows = {}, up = 0 }
	for n, row in CLOTH do
		local thing = ctx:Get("Folk"):Thing("kites/" .. row[1], folder)
		sign.rows[n] = { row = row, thing = thing, rope = Rope.new(folder, row[6], 0.55, true) }
	end
	signs[id] = sign
	return sign
end

local function drop(id: string)
	local sign = signs[id]
	if sign then
		signs[id] = nil
		for _, one in sign.rows do
			one.thing:Destroy()
			one.rope:Destroy()
		end
		sign.folder:Destroy()
	end
end

local function far(id: string, row: any, dt: number)
	local x, z = row.x, row.z
	local at = eyes()
	local see = ctx.Store:Get("global.Kites.hills." .. id) or nil
	local d = math.sqrt((at.X - x) ^ 2 + (at.Z - z) ^ 2)
	local sign = signs[id]
	if not see and not sign or d > FAR then
		drop(id)
		return
	elseif not sign then
		if not ctx.World.Kit:Expect({ "kites/far_star", "kites/far_fish", "kites/far_cloud" }) then
			return
		end
		sign = raise(id)
	end
	sign.up += ((if see then 1 else -0.05) - sign.up) * (1 - math.exp(-dt * (if see then 0.8 else 1.4)))
	if sign.up < 0 then
		drop(id)
		return
	end
	local wx, wz = row.way[1], row.way[2]
	local way, right = Vector3.new(wx, 0, wz), Vector3.new(-wz, 0, wx)
	x, z = x + wx * BEHIND, z + wz * BEHIND
	local foot = Vector3.new(x, ctx:Get("Land"):Floor(x, z) + 1, z)
	local eye = workspace.CurrentCamera.CFrame.Position
	for n, one in sign.rows do
		local r, t = one.row, time * 0.55 + n * 2.1
		local up = sign.up
		local top = foot
			+ way * (r[3] * up + 9 * math.sin(t * 0.8))
			+ right * (r[2] * up + 20 * math.sin(t))
			+ Vector3.new(0, r[4] * up + 9 * math.sin(t * 1.3), 0)
		-- Its face goes to whoever looks, leaning back into the wind.
		local to = Vector3.new(eye.X - top.X, (eye.Y - top.Y) * 0.4, eye.Z - top.Z)
		local size = r[5] * (0.2 + 0.8 * up) * math.clamp(d / 620, 1, 2.1)
		one.thing:At(CFrame.lookAt(top, top - to) * CFrame.Angles(0, 0, 0.26 * math.cos(t)), size)
		one.rope:Set(foot + right * (n - 2) * 42, top - Vector3.new(0, 9 * size, 0), 26 * up)
	end
end

-- ─── ───────────────────────────────────────────────────────────────────────────────

function Kites:Near(id: string?)
	if hill and hill.id ~= id then
		hill:Destroy()
		hill = nil
	end
	if id and not hill then
		local Hill = (require :: any)(script.Hill)
		came = if came == 0 then time else came
		if ctx.World.Kit:Expect(Hill.names(id)) or time - came > PATIENT then
			hill, gone, came = Hill.new(ctx, id), 0, 0
		end
	end
end

local function step(dt: number)
	time += dt
	local at = eyes()
	local holds = hill and hill.mine
	for id, row in Config.HILLS do
		far(id, row, dt)
		local d = math.sqrt((at.X - row.x) ^ 2 + (at.Z - row.z) ^ 2)
		if d < NEAR and not hill then
			Kites:Near(id)
		elseif hill and hill.id == id and not holds then
			gone = if d > AWAY then gone + dt else 0
			if gone > KEEPS then
				Kites:Near(nil)
			end
		end
	end
	if hill then
		hill:Step(dt, ctx:Now())
	end
end

function Kites.Init(context)
	ctx = context
	local Net = ctx.Net
	Net:On("Caught", function(news)
		if hill then
			hill:Caught(news.id, news.kind)
		end
	end)
	Net:On("Sheep", function(news)
		if hill then
			hill:Sheep(nil, news.gently)
		end
	end)
	Net:On("Nosed", function(news)
		if hill and hill.id == news.hill then
			hill:Nosed(news.a, news.b)
		end
	end)
	Net:On("Done", function(news)
		if hill then
			hill:Done(news.n)
		end
	end)
end

function Kites.Start()
	ctx.Store:WhenReady(function()
		ctx:OnStep(step, { name = "Kites" })
	end)
end

return Kites
