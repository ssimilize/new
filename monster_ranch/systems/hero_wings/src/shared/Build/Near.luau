--!native
--!optimize 2
--[[
	Near: how far a place is from a soft line, in plain numbers: asked for every corner and every point of a picture.

		Near.line(points, steps?, face?) -> fn(x, y, z) -> distance, share of the way 0..1, across: studs to one side of
			the line on a sheet that looks to `face`
		Near.weights({ { near = fn, bones = { ... }, at = { ... } } ... }, sharp?) -> bind
			each line pulls what is near it, the closer the more; along a line its bones take turns, bone n stands at share
			at[n]. For the skin between fingers, a veil between ribs. At most four bones a corner
]]
local Lock = require(game:GetService("ReplicatedStorage").Packages.Wear).Lock

type Any = any

local Near = {}

function Near.line(
	points: { Vector3 },
	steps: number?,
	face: Vector3?
): (number, number, number) -> (number, number, number)
	local many = steps or 8
	local line = if #points > 2 then Lock.along(Lock.soft(points, 6), many + 1) else points
	many = #line - 1
	local px, py, pz = table.create(many, 0), table.create(many, 0), table.create(many, 0)
	local dx, dy, dz, over =
		table.create(many, 0), table.create(many, 0), table.create(many, 0), table.create(many, 0)
	for i = 1, many do
		local step = line[i + 1] - line[i]
		px[i], py[i], pz[i] = line[i].X, line[i].Y, line[i].Z
		dx[i], dy[i], dz[i], over[i] = step.X, step.Y, step.Z, 1 / math.max(step:Dot(step), 1e-9)
	end
	local sx, sy, sz = table.create(many, 0), table.create(many, 0), table.create(many, 0)
	if face then
		for i = 1, many do
			local aside = (line[i + 1] - line[i]):Cross(face)
			aside = aside.Unit
			sx[i], sy[i], sz[i] = aside.X, aside.Y, aside.Z
		end
	end
	return function(x, y, z)
		local best, t, across = math.huge, 0, 0
		for i = 1, many do
			local ax, ay, az = x - px[i], y - py[i], z - pz[i]
			local s = (ax * dx[i] + ay * dy[i] + az * dz[i]) * over[i]
			s = if s < 0 then 0 elseif s > 1 then 1 else s
			ax, ay, az = ax - dx[i] * s, ay - dy[i] * s, az - dz[i] * s
			local far = ax * ax + ay * ay + az * az
			if far < best then
				best, t, across = far, (i - 1 + s) / many, ax * sx[i] + ay * sy[i] + az * sz[i]
			end
		end
		return math.sqrt(best), t, across
	end
end

function Near.weights(lines: { Any }, sharp: number?): any
	local power = sharp or 2
	return function(x: number, y: number, z: number, out: { number }): number
		local all = {}
		for _, line in lines do
			local d, t = line.near(x, y, z)
			local pull = 1 / (d ^ power + 1e-4)
			local bones, at = line.bones, line.at
			local n = 1
			while n < #bones and t > at[n + 1] do
				n += 1
			end
			if n == #bones then
				table.insert(all, { bones[n], pull })
			else
				local share = math.clamp((t - at[n]) / (at[n + 1] - at[n]), 0, 1)
				table.insert(all, { bones[n], pull * (1 - share) })
				table.insert(all, { bones[n + 1], pull * share })
			end
		end
		table.sort(all, function(a, b)
			return a[2] > b[2]
		end)
		local many = math.min(4, #all)
		local sum = 0
		for n = 1, many do
			sum += all[n][2]
		end
		for n = 1, many do
			out[n * 2 - 1], out[n * 2] = all[n][1], all[n][2] / sum
		end
		return many
	end
end

return Near
