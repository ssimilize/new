--[[
	Bench: the real eye of the ride (Eye, Sight, Guard) over the real land of Toon Meadows, without a client. For eyes.luau and rides.luau.

		bench.start(who, bodies, balls, alone?) -> ride      who = what Mount gives Eye:Follow; bodies as shared/Sight wants them
		ride.step(dt) -> cframe, fov, focus                  the guard's last word; ride.eye, ride.look
]]
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Loader = require("../../scripts/runtime/Loader")
Loader.init(string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", ""))

local quiet = setmetatable({}, {
	__index = function()
		return {
			Connect = function()
				return { Disconnect = function() end }
			end,
		}
	end,
})
local true_ = Loader.game
Loader.setGlobal("game", {
	GetService = function(_, name: string)
		return if name == "UserInputService" then quiet else true_:GetService(name)
	end,
})

local seen =
	{ CurrentCamera = { CFrame = roblox.CFrame.new(0, 900, 0), ViewportSize = roblox.Vector2.new(844, 390) } }
Loader.setGlobal("workspace", seen)
local Sight, Solids = Loader.get("Systems.Mount.Sight"), Loader.get("Systems.Mount.Solids")
local Hulls, Rules = Loader.get("Systems.Mount.Hulls"), Loader.get("Content.Big")
local Ground, Things = Loader.get("Systems.Land.Ground"), Loader.get("Systems.Land.Things")
local Guard = Loader.get("ClientCore.Stage.Guard")
local Eye = Loader.require(true_:GetService("StarterPlayer").StarterPlayerScripts.Systems.Mount.Eye)
local V3, FRAME = roblox.Vector3.new, 1 / 60

local solids = Solids.new()
-- LAND=plush (or jelly): that land with its things instead of the meadows.
local LAND = process.env.LAND or "toon"
for index, row in Things.of(LAND) do
	local shape = Solids.Shape(row.recipe)
	if shape then
		local place, scale = Things.place(row, 1), row.scale or 1
		local _, yaw = place:ToOrientation()
		solids:Set(
			row.key or LAND .. index,
			row.recipe,
			place.X,
			place.Y + shape.foot * scale,
			place.Z,
			yaw,
			scale,
			row
		)
	end
end
local function height(x: number, z: number): number
	return math.max(Ground.Height(x, z), 0)
end
local lines = {}
for line in Hulls do
	if Sight.hull(line, 2) and Sight.hull(line, 3) and Sight.hull(line, 4) then
		table.insert(lines, line)
	end
end
table.sort(lines)

-- As core/client/Stage/Camera does it.
local Camera = {}
function Camera.look(from: any, at: any, yaw: number?): any
	local way = at - from
	local flat = math.sqrt(way.X * way.X + way.Z * way.Z)
	local heading = if flat > 0.01 then math.atan2(-way.X, -way.Z) else yaw or 0
	return roblox.CFrame.new(from)
		* roblox.CFrame.fromOrientation(math.clamp(math.atan2(way.Y, flat), -1.5, 1.5), heading, 0)
end

local bench = {
	roblox = roblox,
	Sight = Sight,
	Hulls = Hulls,
	Rules = Rules,
	Ground = Ground,
	Loader = Loader,
	Ink = if process.env.INK == "0" then nil else Loader.get("Systems.Mount.Ink"), -- INK=0: as it was before
	solids = solids,
	height = height,
	land = LAND,
	lines = lines,
	FRAME = FRAME,
}

function bench.start(who: any, bodies: any, balls: any, alone: boolean?): any
	local look: any = {
		solids = solids,
		height = height,
		low = bench.Ink and function(x: number, z: number): number
			return math.max(height(x, z), bench.Ink(x, z) or 0)
		end,
		bodies = bodies,
		through = function()
			return true
		end,
		tall = 2,
	}
	local take: any
	local ctx = {
		Bin = { Add = function() end },
		Critters = { Through = function() end },
		Stage = {
			Camera = {
				look = Camera.look,
				Take = function(_, options)
					take = options
					return {
						Filming = function()
							return true
						end,
						Release = function() end,
					}
				end,
			},
		},
	}
	local eye = Eye.new(ctx, height, function()
		look.tall = who.tall
		return look
	end, function() end)
	local guard = {}
	local scene = {
		height = height,
		ink = bench.Ink,
		bodies = function()
			return balls
		end,
		cast = function(...)
			solids:Cast(...)
		end,
	}
	eye:Follow(function()
		return who
	end)
	local ride = { eye = eye, look = look }
	function ride.step(dt: number): (any, number, any)
		local cframe, fov, focus = take.step(dt)
		local subject, size, critter = take.subject()
		local shot = {
			name = "Mount",
			film = false,
			subject = subject,
			size = size,
			who = critter,
			things = true,
			through = take.through,
			bodies = take.bodies,
			horizon = take.horizon(),
		}
		ride.clean = cframe
		local at = if alone then cframe else Guard.step(guard, scene, shot, cframe, fov, dt)
		seen.CurrentCamera.CFrame = at
		return at, fov, focus
	end
	return ride
end

return bench
