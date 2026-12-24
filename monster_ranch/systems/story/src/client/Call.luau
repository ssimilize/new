--[[
	Call: something she has never done calls her: a star goes up over it, high enough for whoever stands behind a hill, and from that side
	come two notes. Only when nothing has been new for a minute (Pull.new). No word, and nobody has to go.

		Call.from(ctx, at, ears)        at = { x, z } of it, ears = where she is
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ground = require(ReplicatedStorage.Systems.Land.Ground)

local V = Vector3.new
local HEARS = 70 -- studs: from there the notes come, however far it is
local STARS = 3 -- one after the other, each a little higher

local Call = {}

function Call.from(ctx: any, at: any, ears: Vector3)
	local Stage, y = ctx.Stage, Ground.Height(at.x, at.z)
	local there = V(at.x, y, at.z)
	local way = there - ears
	local far = math.max(way.Magnitude, 1)
	local side = ears + way * math.min(1, HEARS / far) + V(0, 8, 0)
	for n = 1, STARS do
		-- As large as it has to be to be read as a star from here.
		local up, late = 16 + far * 0.05 + n * (7 + far * 0.02), 0.3 * (n - 1)
		task.delay(late, function()
			Stage.Fx:Burst("stars", there + V(0, up, 0), { size = math.clamp(far / 45, 2, 9) })
		end)
		Stage.Sound:Play("ready", { at = side, pitch = 1 + 0.25 * (n - 1), volume = 0.7, delay = late })
	end
end

return Call
