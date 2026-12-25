-- What the pictures of Plush share: the true server and screen, one rider with all her lights, on the real ground.
-- Setup(s, clients?) -> w       asked twice for the same run (plush/all) it gives the same world, with a rider who has let go
local made: { [any]: any } = {}
return function(s: any, more: { string }?): any
	if made[s] then
		made[s].Client:Let()
		made[s].walk(0, 0, 0.5)
		return made[s]
	end
	local RS = s.game:GetService("ReplicatedStorage")
	local Config = require(RS.Systems.Plush.Config)
	local clients = { "big", "land", "friends", "mount", "hud", "world_plush", "plush" }
	for _, name in more or {} do
		table.insert(clients, name)
	end
	local c, h, player = s:Play({
		systems = { "big", "bag", "land", "friends", "mount", "plush" },
		clients = clients,
	}, function(c)
		c:Advance(0.5)
	end)
	local Big, Mount, Land = h:System("Big"), h:System("Mount"), h:System("Land")
	for _, why in { "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" } do
		Big:Grant(player, why)
	end
	s.Core.World.Kit:Ready(s.Core.World.Kit:Names("plush"), 100)
	local w: any =
		{ c = c, h = h, player = player, Config = Config, Client = c.kernel:Get("Plush"), Mount = Mount }
	function w.size(size: number)
		Big:SetSize(player, Mount:Lead(player), size)
	end
	function w.put(x: number, z: number, up: number?)
		local wx, wz = Config.at(x, z)
		Mount:Put(player, wx, Land:Height(wx, wz) + (up or 0), wz, "scene")
		s:Step(1)
	end
	-- A scene lets the server step once a second (scripts/scene, frames). Plush pulls, rubs and hugs ten times a second: here it does.
	-- tools/shot.py stops a run after 420 seconds and then has no picture at all: before that a scene ends itself, and what is taken is kept.
	w.till = math.huge
	local function beat(dt: number)
		if os.clock() > w.till then
			error("the time is over", 0)
		end
		s:Step(dt)
		h:Step()
		h.kernel.State:FlushAll()
	end
	-- Walks this way for so long; the picture after it stands in the middle of the movement.
	function w.walk(dx: number, dz: number, seconds: number)
		local human = c.character:FindFirstChildOfClass("Humanoid")
		s._dump.records[human].props.MoveDirection = Vector3.new(dx, 0, dz)
		-- Big steps on the way, small ones before the picture: a mock second on a full PC is many real ones.
		if seconds <= 0.11 then
			beat(seconds)
			return
		end
		local fine = math.min(seconds, 0.4)
		for _ = 1, math.floor((seconds - fine) * 10 + 0.5) do
			beat(0.1)
		end
		for _ = 1, math.ceil(fine * 30) do
			beat(1 / 30)
		end
	end
	-- Takes a cord and walks this way until it is out: never by the clock, each has its own length.
	function w.pull(id: string, dx: number, dz: number, most: number?): boolean
		w.Client:Grab(id)
		for _ = 1, (most or 6) * 10 do
			w.walk(dx, dz, 0.1)
			local cord = (h:Client(player).global.Plush.cords or {})[id]
			if cord and cord.out >= 0.98 then
				return true
			end
		end
		print("the cord " .. id .. " never came out: the picture is not what its name says")
		return false
	end
	function w.at(): Vector3
		return c.kernel:Get("Mount"):Place().Position
	end
	-- From here to there, heights above the ground of each.
	function w.look(from: { number }, to: { number }, wide: number?)
		local function point(p)
			local x, z = Config.at(p[1], p[3])
			return Vector3.new(x, Land:Floor(x, z) + p[2], z)
		end
		s:Camera(CFrame.lookAt(point(from), point(to)), wide or 60)
	end
	-- As a player sees it: the game's own eye (it goes around walls), turned this way. dx, dz = where it looks, pitch in degrees.
	function w.view(dx: number, dz: number, pitch: number?)
		local eye = c.kernel:Get("Mount"):Eye()
		for _ = 1, 14 do
			eye.yaw, eye.pitch = math.atan2(-dx, -dz), math.rad(pitch or 0)
			s:Step(0.1)
		end
	end
	-- Beside her, as large as she is.
	function w.beside(side: number, back: number, up: number, wide: number?)
		local at = w.at()
		s:Camera(
			CFrame.lookAt(at + Vector3.new(side, up, back), at + Vector3.new(0, up * 0.3, 0)),
			wide or 64
		)
	end
	made[s] = w
	return w
end
