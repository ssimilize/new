--!strict
--[[
	Press, the pure rules of what comes out of the press (content/Works: medal, dominoes, spring, bridge). Server and client alike; the
	numbers: Config.

		Press.picture(memories) -> { kind, land, size, day } | nil      the newest first time of a monster, pressed into a medal
		Press.row(fits, x, z, fx, fz) -> { { x, z, turn } } | nil       twelve bricks in a straight row, as near in front of her as there is
		                                                               room: ranch numbers, fx fz = the way she looks
		Press.span(x, y, z, yaw, endY) -> span       the bridge laid from her feet the way she looks: { x, y, z = its middle at the height
		                                             of the start, yaw, rise = how much higher the far end lies }
		Press.ends(x, z, yaw) -> x, z                where its far end comes down
		Press.deck(x, z, rise) -> height | nil       of the deck over its start, in its own numbers (+z the start, -z the far end)
		Press.on(span, x, y, z) -> boolean           do these feet stand on it
		Press.gap(ground, x, y, z, yaw) -> boolean   is there something in front of her that a bridge is for: ground(x, z) -> studs, water too
		Press.spring(dx, dz, up, tall) -> boolean    do her feet touch the spring: from its middle, over its foot, how high it is drawn
		Press.price(bought, day) -> stars | nil      what the next stone against stars costs today; bought = { day, n } | nil
]]
local replicated = game:GetService("ReplicatedStorage")
local Memories = require(replicated.Content.Memories)
local Config = require(script.Parent.Config)

export type Picture = { kind: string, land: string, size: number, day: number }
export type Span = { x: number, y: number, z: number, yaw: number, rise: number }

local Press = {}

function Press.picture(memories: { [string]: any }): Picture?
	local best: Picture? = nil
	for _, row in Memories.List do -- the order of the list decides between two of one day: here and there the same
		local told = memories[row.id]
		if told then
			local land, size, day = string.match(tostring(told), "^(%S*) (%d+) (%d+)$")
			local one = {
				kind = row.id,
				land = land or "",
				size = tonumber(size) or 0,
				day = tonumber(day) or 0,
			}
			if not best or one.day >= best.day then
				best = one
			end
		end
	end
	return best
end

function Press.row(
	fits: (number, number) -> boolean,
	x: number,
	z: number,
	fx: number,
	fz: number
): { { x: number, z: number, turn: number } }?
	local want = Config.DOMINOES
	local facing = math.round(math.atan2(fx, fz) / (math.pi / 2)) % 4
	for _, side in { 0, 1, 3, 2 } do -- the way she looks first
		local quarter = (facing + side) % 4
		local dx, dz =
			math.round(math.sin(quarter * math.pi / 2)), math.round(math.cos(quarter * math.pi / 2))
		local fromX = math.round((x + dx * want.ahead) / 2) * 2
		local fromZ = math.round((z + dz * want.ahead) / 2) * 2
		for ring = 0, want.around do
			for i = -ring, ring do
				for j = -ring, ring do
					if math.max(math.abs(i), math.abs(j)) ~= ring then
						continue
					end
					local row = {}
					for n = 1, want.n do
						local far = (n - 1) * want.apart
						local atX, atZ = fromX + i * 2 + dx * far, fromZ + j * 2 + dz * far
						if not fits(atX, atZ) then
							break
						end
						row[n] = { x = atX, z = atZ, turn = quarter * 2 }
					end
					if #row == want.n then
						return row
					end
				end
			end
		end
	end
	return nil
end

function Press.price(bought: { day: number, n: number }?, day: number): number?
	local n = if bought and bought.day == day then bought.n else 0
	for _, row in Config.BUY do
		if n < row[1] then
			return row[2]
		end
		n -= row[1]
	end
	return nil
end

function Press.ends(x: number, z: number, yaw: number): (number, number)
	return x - math.sin(yaw) * Config.BRIDGE.long, z - math.cos(yaw) * Config.BRIDGE.long
end

function Press.span(x: number, y: number, z: number, yaw: number, endY: number): Span
	local half, steep = Config.BRIDGE.long / 2, Config.BRIDGE.steep
	return {
		x = x - math.sin(yaw) * half,
		y = y,
		z = z - math.cos(yaw) * half,
		yaw = yaw,
		rise = math.clamp(endY - y, -steep, steep),
	}
end

function Press.deck(x: number, z: number, rise: number): number?
	local bridge = Config.BRIDGE
	if math.abs(x) > bridge.wide / 2 or math.abs(z) > bridge.long / 2 then
		return nil
	end
	local share = (bridge.long / 2 - z) / bridge.long
	return rise * share + bridge.hump * 4 * share * (1 - share)
end

function Press.on(span: Span, x: number, y: number, z: number): boolean
	local dx, dz = x - span.x, z - span.z
	local c, s = math.cos(span.yaw), math.sin(span.yaw)
	local high = Press.deck(dx * c - dz * s, dz * c + dx * s, span.rise)
	return high ~= nil and math.abs(y - span.y - high) < 6
end

-- A dip or water in the way, or a ledge at the far end.
function Press.gap(
	ground: (number, number) -> (number, number?),
	x: number,
	y: number,
	z: number,
	yaw: number
): boolean
	local deep, long = Config.BRIDGE.deep, Config.BRIDGE.long
	local endX, endZ = Press.ends(x, z, yaw)
	local far = ground(endX, endZ)
	if far - y >= 2 * deep and far - y <= Config.BRIDGE.steep then
		return true
	end
	for step = 20, long - 20, 10 do
		local share = step / long
		local land, water = ground(x + (endX - x) * share, z + (endZ - z) * share)
		local line = y + (far - y) * share
		if land < math.min(y, far) - deep or water and water > land + 1 and line > water then
			return true
		end
	end
	return false
end

function Press.spring(dx: number, dz: number, up: number, tall: number): boolean
	local reach = tall * Config.SPRING.reach
	return dx * dx + dz * dz < reach * reach and up > -2 and up < Config.SPRING.floor
end

return Press
