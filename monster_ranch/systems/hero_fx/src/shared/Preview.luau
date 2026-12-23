--[[
	Preview: what the scenes of this system have in common (preview/*.scene.luau). The game never asks for it.

		local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
		P.look("surge") -> look        the set as far as any lane has built it, stand-ins for what is missing
		P.hero(s, { set, look?, world?, floor?, own?, clock? }) -> hero       in the light of a world, looking to -Z
		P.run(s, hero, seconds, fn?)   30 frames a second; fn(t, dt) every frame
		P.film(s, hero, { from, to, count, fn, label })      count pictures, evenly spread
		P.board(s, set, fn(kit) -> { { thing, x, y, scale, turn? } }, high?)      drawings beside each other
		P.awaken(s, set, times, { as?, world?, clock? })     an awakening, a picture at each of these seconds;
		                                      as = "flight": she flies and the camera is behind her, as in the game
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

type Any = any

local Preview = {}
local STAND_IN = { hair = "hair/spark", top = "top/nova", bottom = "bottom/drift", shoes = "shoes/strider" }

function Preview.look(set: string): Any
	local Systems: Any = ReplicatedStorage:FindFirstChild("Systems")
	local own = (require(Systems.HeroHair.Palettes) :: Any)[set]
	local filled = {}
	for _, system in Systems:GetChildren() do
		local home = string.sub(system.Name, 1, 4) == "Hero" and system:FindFirstChild("Wear")
		for _, slot in if home then home:GetChildren() else {} do
			for _, module in slot:GetChildren() do
				local fine, one = pcall(require, module)
				if fine and type(one) == "table" and one.set == set and not one.start then
					filled[slot.Name] = slot.Name .. "/" .. module.Name
				end
			end
		end
	end
	for slot, path in STAND_IN do
		filled[slot] = filled[slot] or path
	end
	local pieces = {}
	for _, path in filled do
		table.insert(pieces, path)
	end
	table.sort(pieces)
	return {
		colours = own,
		face = { eye = own.eye, eye2 = own.eye2, brow = own.brow, lash = own.lash, glow = own.glow },
		pieces = pieces,
	}
end

function Preview.hero(s: Any, o: Any): Any
	local Hero: Any = require((Players.LocalPlayer :: Any).PlayerScripts.Core.Hero)
	local Stage = s.Core.Stage
	if o.world == "night" then
		-- The dark of the Deep Sky, the darkest there is: one of its zones has that rule.
		for zone = 1, 12 do
			local fine, look = pcall(Stage.Light.deep, "toon", zone)
			if fine and look.rule == "night" then
				Stage.Light:Look(look, 0)
				break
			end
		end
	elseif o.world then
		Stage.World(o.world, 0)
	else
		Stage.Light:Look("toon", 0)
	end
	if o.clock then
		game:GetService("Lighting").ClockTime = o.clock
	end
	local hero = Hero.New({
		look = o.look or Preview.look(o.set),
		now = true,
		own = o.own ~= false,
		far = o.far,
		stage = Stage,
	})
	hero.Floor = o.floor or 0
	hero:Place(CFrame.new(0, o.floor or 0, 0) * CFrame.Angles(0, o.turn or 0, 0))
	return hero
end

function Preview.run(s: Any, hero: Any, seconds: number, fn: ((number, number) -> ())?)
	local count = math.max(1, math.floor(seconds * 30 + 0.5))
	for i = 1, count do
		if fn then
			fn(i / 30, 1 / 30)
		end
		s:Step(1 / 30)
		hero:Step(1 / 30)
	end
end

function Preview.film(s: Any, hero: Any, o: Any)
	local from, to, count = o.from or 0, o.to, o.count or 8
	local clock = 0
	local function go(seconds: number)
		if seconds > 0.01 then
			local began = clock
			Preview.run(s, hero, seconds, function(t, dt)
				clock = began + t
				if o.fn then
					o.fn(clock, dt)
				end
			end)
		end
	end
	go(from)
	for i = 1, count do
		if i > 1 then
			go((to - from) / (count - 1))
		end
		s:Shot(string.format("%s%.1f", o.label or "", clock))
	end
end

function Preview.awaken(s: Any, set: string, times: { number }, more: Any?)
	local o: Any = more or {}
	local hero =
		Preview.hero(s, { set = set, world = o.world, clock = o.clock, turn = math.pi, own = o.as ~= "far" })
	local fly: any = nil
	if o.as == "flight" then
		hero:Pose("fly")
		hero.Floor = nil
		local z = 0
		fly = function(_, dt)
			z -= 26 * dt
			hero:Place(CFrame.new(0, 12, z) * CFrame.Angles(-0.15, 0, 0))
			s:Camera(CFrame.lookAt(Vector3.new(0, 16.5, z + 14), Vector3.new(0, 13, z)), 60)
		end
	else
		hero:Pose("stand")
		local back = if o.as == "far" then 4 else 0
		s:Camera(
			CFrame.lookAt(Vector3.new(0, 3.6 + back / 2, 11 + back), Vector3.new(0, 3 + back / 2.4, 0)),
			45
		)
	end
	Preview.run(s, hero, 0.2, fly)
	local piece = hero.Make.piece("awakening/" .. set)
	local Versions: Any = require(script.Parent.Versions)
	local show = hero:Awaken(
		Versions.of(piece, o.as or "film"),
		{ film = o.as == nil, say = o.say or string.upper(piece.title or piece.name) }
	)
	local waited = 0
	while not show.state do
		Preview.run(s, hero, 1 / 30, fly)
		waited += 1
		if waited > 900 then
			error("awakening/" .. set .. " has not begun: its start failed or never ends")
		end
	end
	for _, at in times do
		-- (after the end of the film its time stands still)
		local before = -1
		while show.time < at and show.time ~= before do
			before = show.time
			Preview.run(s, hero, 1 / 30, fly)
		end
		s:Shot(string.format("%.1f", at))
	end
	return hero, show
end

-- A board of drawings: list(kit) gives { { thing, x, y, scale }, ... } in studs, 12 wide and 7 high.
function Preview.board(s: Any, set: string, list: (Any) -> { Any }, high: number?)
	local hero = Preview.hero(s, { set = set })
	hero:Place(CFrame.new(0, 0, 60))
	hero:Effect({
		id = "board",
		slot = "aura",
		start = function(kit)
			for _, row in list(kit) do
				row[1]:Put(CFrame.new(-row[2], row[3], 0) * (row[5] or CFrame.new()), row[4])
			end
			return {}
		end,
		step = function() end,
	})
	s:Camera(CFrame.lookAt(Vector3.new(0, 0, -20), Vector3.zero), 2 * math.deg(math.atan((high or 7) / 40)))
	Preview.run(s, hero, 0.1)
	s:Shot("board")
	hero:Destroy()
end

return Preview
