--[[
	Socks: the small ones who live behind the corners. One leans out as long as nobody comes; whoever comes near and looks at
	it sees it jump back behind its wall, and after a while one eye comes out again.

		Socks.New(place, kind, nook, scale) -> sock      kind "berry" "lagoon" "violet"; nook = the corner it lives behind
		Socks.Peek(place, dt)
]]

type Any = any

local C, A = CFrame.new, CFrame.Angles
local NEAR = 210 -- studs from the lens at which it takes fright

local Socks = {}

function Socks.New(place: Any, kind: string, nook: CFrame, scale: number): Any
	local sock = { nook = nook, scale = scale, out = 1, calm = 0, seed = place.Rng:Float(0, 6) }
	sock.thing = place:Put("halls/sock_" .. kind, nook, { scale = scale * 0.8, shadow = false })
	Socks.Set(sock, 0)
	return sock
end

-- out: 0 = behind the wall, 1 = leaning out of it.
function Socks.Set(sock: Any, sway: number)
	local s, out = sock.scale, sock.out
	sock.thing:PivotTo(sock.nook * C((5 + 13 * out) * s, 0.5 * s, -17.6 * s) * A(0, 0, -0.2 * out + sway))
end

function Socks.Peek(place: Any, dt: number)
	local list = place.Data.socks
	if not list then
		return
	end
	local camera = workspace.CurrentCamera
	local eye, look = camera.CFrame.Position, camera.CFrame.LookVector
	for _, sock in list do
		local to = sock.nook.Position - eye
		local far = to.Magnitude
		if far < NEAR and to:Dot(look) > far * 0.55 then
			sock.calm = 0
		else
			sock.calm += dt
		end
		local want = if sock.calm > 0.6 then 1 else 0
		local before = sock.out
		-- Back at once, out again slowly.
		sock.out += math.clamp(want - sock.out, -dt * 5, dt * 0.9)
		if sock.out ~= before then
			Socks.Set(sock, math.sin(sock.out * 9 + sock.seed) * 0.05 * sock.out)
		end
	end
end

return Socks
