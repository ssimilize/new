-- For the scenes of holding: the real server on real land, one wild one in her hands, and a finger that plays.
--		local held = Held.open(s, { line, stuff, size, game?, food?, clients?, frame?, own?, eager?, loves?, late? })
--		                                          late = seconds until her hands are made
--		held:Play(seconds, every?, finger?)      finger(lap) -> { down, x, y } on its body; default: what its body asks
--		held:Click("Back")                       one of the pictures
local Fight = require("../../ring/tools/Fight")

local Held = {}
Held.__index = Held

function Held.open(s, options)
	local f = Fight.open(s, {
		mine = "staticat",
		systems = { "big", "bag", "land", "friends", "mount", "wild", "hero", "hold" },
		clients = options.clients or { "big", "bag", "land", "hold", "hud", "wild" },
		wild = { line = options.line, stuff = options.stuff, size = options.size },
	})
	local self = setmetatable(
		{ s = s, f = f, h = f.h, c = f.c, p = f.p, clock = 0, frame = options.frame or 1 / 30 },
		Held
	)
	local Hold, Big, Bag = f.h:System("Hold"), f.h:System("Big"), f.h:System("Bag")
	if options.food then
		Bag:Add(f.p, "treat", options.food, 1, "scene")
	end
	-- In the game a fight goes before, and the hands are made while it lasts.
	local Lap = require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Hold.Lap)
	for _ = 1, 900 do
		if Lap.Soon(f.c.kernel._systems.Hold.ctx) then -- her own, where the hero is among the clients
			break
		end
		s:Step(1 / 30)
	end

	if options.late then
		local kit = f.c.kernel.Core.World.Kit
		local real, asked = kit.Expect, 0
		function kit.Expect(...)
			asked += 1 -- once a frame, as long as they are missing
			return asked > options.late * 30 and real(...)
		end
	end
	local before = Big:Free(f.p)
	for _ = 1, options.size or 0 do
		Big:Shake({ f.p }, f.key)
	end
	assert(Hold:Offer(f.p, {
		key = f.key,
		line = options.line,
		stuff = options.stuff or "ink",
		size = options.size or 0,
		way = "giveBack",
		lights = Big:Free(f.p) - before,
		own = options.own,
		hearts = options.own,
		eager = options.eager,
		loves = options.loves,
	}))
	Hold:Now(f.p).game = options.game or Hold:Now(f.p).game
	f.c.kernel.Player.Character:PivotTo(CFrame.new(300, f.h:System("Land"):Height(300, 300), 300)) -- mount would have put her there
	if not options.clients then
		f:Ground(300, 300)
	end
	s:PaintedSky()
	return self
end

function Held:Play(seconds: number, every: number?, finger: any?)
	local s, c = self.s, self.c
	local hold = c.kernel:Get("Hold")
	local Touch = require(s.game:GetService("ReplicatedStorage").Systems.Hold.Touch)
	local till, last = self.clock + seconds, self.clock
	while self.clock < till - 1e-6 do
		local lap = hold:Lap()
		if lap and lap.phase == "play" then
			local want = if finger then finger(lap) else Touch.auto(lap.touch)
			local camera = s.workspace.CurrentCamera
			local at = camera:WorldToViewportPoint(lap.base * (lap.MIDDLE + Vector3.new(want.x, want.y, 0)))
			local place = Vector2.new(at.X, at.Y - 58)
			if want.down and not self.finger then
				self.finger = c:Finger(place)
			elseif want.down then
				self.finger:Move(place)
			elseif self.finger then
				self.finger:Up()
				self.finger = nil
			end
		elseif self.finger then
			self.finger:Up()
			self.finger = nil
		end
		s:Step(self.frame)
		self.clock += self.frame
		if self.clock - last >= (every or 0.5) - 1e-6 then
			last = self.clock
			lap = hold:Lap()
			local label = string.format("%.1f %s", self.clock, if lap then lap.phase else "-")
			if lap then
				local t = lap.touch
				label ..= string.format(" %s %d%% right %d%%", t.game, t.full * 100, t.right * 100)
			end
			s:Shot(label)
		end
	end
end

function Held:Click(name: string)
	local root = self.c.kernel:Get("Hud"):Find("ring")
	local button = root and root:FindFirstChild(name)
	if button then
		self.c:Click(button)
	end
end

return Held
