--[[
	The masked comet on top of the tower, a hundred studs tall: one fist on the hip, one up in the air, the cape never still.
	It turns towards whoever comes, throws its fist up at every ring, and flies along on the way home (Moments).
]]

type Any = any

local Comet = {}

local PARTS = { "cape", "body", "head", "arm" }

function Comet.Build(place: Any, cframe: CFrame, scale: number)
	local data = place.Data
	local comet: Any = { home = cframe, scale = scale, face = 0, glad = 0, parts = {} }
	data.comet = comet
	for _, name in PARTS do
		comet.parts[name] =
			place:Put("comic/comet_" .. name, cframe, { scale = scale, shadow = false, stay = true })
	end
	Comet.Step(place, 0, 0)
	place:Own(function()
		data.comet = nil
	end)
end

function Comet.Step(place: Any, beat: number, dt: number)
	local comet = place.Data.comet
	if not comet then
		return
	end
	local s = comet.scale
	local share = if comet.guest then comet.share else 0
	local home = comet.home
	local to = home:PointToObjectSpace(place:Eye())
	local want = math.atan2(to.X, to.Z)
	comet.face += ((want - comet.face + math.pi) % (2 * math.pi) - math.pi) * math.min(1, dt * 3)
	comet.glad = math.max(0, comet.glad - dt * 2.5)
	local wave = beat * math.pi
	local jump = math.sin(comet.glad * math.pi) * 8 * s
	local body = home * CFrame.Angles(0, comet.face, 0) * CFrame.new(0, jump, 0)
	if share > 0 then
		body = body:Lerp(comet.guest, share)
	end
	-- It breathes in and stands taller on every second beat.
	body *= CFrame.Angles(0, 0, math.sin(wave / 2) * 0.03)
	comet.now = body
	local far = math.sqrt(to.X * to.X + to.Z * to.Z)
	local up = math.clamp(math.atan2(to.Y - 75 * s, math.max(far, 1)), -0.6, 0.55) * 0.7 * (1 - share)
	comet.parts.body:PivotTo(body)
	comet.parts.head:PivotTo(
		body * CFrame.new(0, 58 * s, 0) * CFrame.Angles(-up, 0, math.sin(wave / 2 - 0.6) * 0.05)
	)
	comet.parts.arm:PivotTo(
		body
			* CFrame.new(14.5 * s, (53 + 2 * math.sin(comet.glad * math.pi)) * s, 0)
			* CFrame.Angles(0, 0, math.sin(wave) * 0.05 + 0.04)
	)
	-- The wind has its own time: long, never quite the same.
	comet.parts.cape:PivotTo(
		body
			* CFrame.new(0, 60 * s, 0)
			* CFrame.Angles(
				0.1 + math.sin(wave * 0.7) * 0.07,
				math.sin(wave * 0.45) * 0.16,
				math.sin(wave * 0.9 + 1) * 0.09
			)
	)
end

-- Where a moment wants it; share 0 = on the tower, 1 = there.
function Comet.Lend(place: Any, cframe: CFrame?, share: number)
	local comet = place.Data.comet
	if comet then
		comet.guest, comet.share = if share > 0 then cframe else nil, share
	end
end

function Comet.Cheer(place: Any)
	local comet = place.Data.comet
	if comet then
		comet.glad = 1
	end
end

return Comet
