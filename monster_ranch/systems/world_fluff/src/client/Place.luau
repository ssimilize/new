--[[
	Fluff Peaks: a herd of llamas taller than the clouds, and all of them have just been woken up.

	The tower is their necks in one braid without an end; every two hundred studs one of them looks out of it and
	follows the flyer with her head. At each height one knoll of wool with somebody small on it and somebody asleep below, and
	one large beast far behind on a cloud, with its feet hanging down. Never more than twelve things in the picture: the sky
	(Stage/Sky/Painters/fluff) is quiet so that wool can be seen against it. The ground is a cat (Cat.luau). The rule of the
	world: it breathes, all of it together, eight beats a breath. And it is made of dust: whoever touches a puff makes the
	whole neighbourhood sneeze.
]]

local Wool = require(game:GetService("ReplicatedStorage").Systems.WorldFluff.Wool)

local Cat = require(script.Parent.Cat)
local Moments = require(script.Parent.Moments)

type Any = any

local BREATH = 8 -- beats, the same for everything: one lung
local PIECE = 200 -- studs from one llama to the next
local HEAD = 1.45 -- how much larger than its recipe a llama is
local BRAID = 120 -- how high the recipe of a storey is
local HERD = { "fluff/llama_curlers", "fluff/llama_mop", "fluff/llama_nap" }

local function tower(place: Any)
	local count = math.max(1, math.floor(place.Height / PIECE + 0.5))
	local tall = place.Height / count
	for index = 0, count - 1 do
		place:Put("fluff/braid", place:At(index / count, 0, 0), {
			scale = tall / BRAID,
			shadow = false,
		})
		local name = HERD[index % #HERD + 1]
		local home = place:At((index + 0.14) / count, index * 0.382 + 0.12, 0)
		-- Head and hair are one: same phase, same turn.
		local function put(what: string, seen: ((boolean, Any) -> ())?)
			local thing, life = place:Put(what, home, {
				scale = HEAD,
				shadow = false,
				live = { sway = 1.6, period = BREATH, phase = index * 0.382 % 1, far = 800 },
			})
			place:Watch(thing, {
				life = life,
				near = 420,
				turn = 3,
				hop = 0,
				seen = if seen
					then function(on)
						seen(on, thing)
					end
					else nil,
			})
		end
		if name == "fluff/llama_curlers" then
			-- Flowers make her sneeze, and she cannot leave them alone.
			put(name, function(on, thing)
				local stage = place.Stage
				if on and stage.Sound then
					local nose = thing:GetPivot() * CFrame.new(0, 50 * HEAD, 112 * HEAD)
					stage.Fx:Burst("feathers", nose.Position, { size = 3 })
					stage.Sound:Play("sneeze", { at = nose.Position, volume = 0.6, pitch = 0.8 })
				end
			end)
		else
			put(name)
		end
		if name == "fluff/llama_mop" then
			-- She sees nothing until the wind of somebody blows her fringe up.
			put("fluff/mop_down", function(on, thing)
				place:Swap(thing, if on then "fluff/mop_up" else "fluff/mop_down")
			end)
		end
	end
end

-- One knoll for each hundred and fifty studs, on the side the one below it is not.
local function near(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 156))
	for index = 1, count do
		local size = rng:Float(1.15, 1.45)
		local radius = rng:Float(122, 186 - 21 * size)
		local cframe = place:At(0.08 + (index - 0.5) / count * 0.84, index * 0.382 + 0.45, radius)
		place:Put("fluff/knoll", cframe, { scale = size, shadow = false })
		place:Put("fluff/tree", cframe * CFrame.new(-7 * size, 0, -5 * size), {
			scale = size * rng:Float(0.9, 1.15),
			live = { sway = 3, period = 4 },
		})
		local thing, life = place:Put(
			"fluff/cria",
			cframe * CFrame.new(5 * size, 0.6, 4 * size),
			{ scale = 1.35 * size, live = { breathe = 0.04, period = 4 } }
		)
		place:Watch(thing, { life = life, near = 170, turn = 3, hop = 4, tilt = 0.2 })
		-- Those who climb see the undersides: somebody always hangs there.
		if index % 2 == 0 then
			local bat, hang = place:Put("fluff/bat", cframe * CFrame.new(0, -15 * size, 4 * size), {
				scale = 1.9 * size,
				live = { sway = 7, period = 4 },
			})
			place:Watch(bat, { life = hang, near = 150, tilt = 0.4 })
		end
	end
end

-- Large and far: a calf and a bear by turns, each on its cloud.
local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 150))
	for index = 1, count do
		local size = rng:Float(1.7, 2.2)
		local thing, life = place:Put(
			if index % 2 == 1 then "fluff/calf" else "fluff/bear",
			place:At(
				0.06 + (index - 0.5) / count * 0.86,
				index * 0.382 + 0.3,
				322 + 30 * size + rng:Float(0, 40)
			),
			{ scale = size, shadow = false, live = { bob = 5, breathe = 0.02, period = BREATH, far = 1000 } }
		)
		place:Watch(thing, { life = life, near = 420, turn = 2 })
	end
end

local function down(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 150))
	for index = 1, count do
		local size = rng:Float(2, 3.2)
		place:Put(
			"fluff/bank",
			place:At(0.04 + (index - 0.5) / count * 0.88, index * 0.618, 330 + 22 * size + rng:Float(0, 90)),
			{ scale = size, shadow = false, live = { drift = 7, bob = 2, period = 26, far = 1000 } }
		)
	end
	-- Feathers: they sink a little and are blown up again.
	for index = 1, place:Few(8) do
		place:Put(
			"fluff/feather",
			place:At(0.06 + index * 0.11, index * 0.618, rng:Float(95, 178))
				* CFrame.Angles(rng:Float(-1, 1), rng:Float(0, 6), 0),
			{
				scale = rng:Float(1.2, 2.2),
				shadow = false,
				live = { drift = 14, bob = 12, sway = 40, period = 8 },
			}
		)
	end
end

-- ─── Air and dust ───────────────────────────────────────────────────────────────────

local Dust = { bump = 0 }

local function step(place: Any)
	local data = place.Data
	local eye = place:Eye()
	local on = eye.Y > place.Floor - 4 and eye.Y < place.Top
	if on ~= (data.air ~= nil) then
		if on then
			data.air = place.Stage.Light:Push("fluff.air", Wool.AIR, 0.3)
		else
			data.air:Release(0.3)
			data.air = nil
		end
	end
	if not data.owned then
		data.owned = true
		place:Own(function()
			if data.air then
				data.air:Release(0.3)
				data.air = nil
			end
			data.owned = nil
		end)
	end
	if on and Dust.bump > 0 then
		Dust.bump = 0
		local stage = place.Stage
		local camera = workspace.CurrentCamera.CFrame
		stage.Fx:Burst("feathers", camera * CFrame.new(0, 0, -26), { size = 4 })
		stage.Sound:Play("sneeze", { volume = 0.9 })
		stage.Camera:Kick({ fov = 4 })
		-- And one after the other everybody near catches it.
		for index = 1, 3 do
			stage.Sound:Play("sneeze", {
				at = camera * CFrame.new((index - 2) * 60, 0, -60),
				volume = 0.6,
				pitch = 1 + index * 0.25,
				delay = 0.2 + index * 0.22,
			})
		end
	end
end

return {
	Id = "fluff",

	Floor = Cat.Build,
	Gate = Cat.Gate,
	Burst = Cat.Burst,
	FloorStep = Cat.Step,

	Build = function(place: Any)
		tower(place)
		near(place)
		far(place)
		down(place)
	end,
	Step = step,

	-- From far away: the cat, the herd, two beasts. At most 12 parts, both together.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			place:Put("fluff/cat", place:At(0, 0, 0), { scale = 2.3, shadow = false })
			return
		end
		for index = 0, 2 do
			place:Put(
				"fluff/braid",
				place:At(index / 3, 0, 0),
				{ scale = place.Height / 3 / BRAID, shadow = false }
			)
			place:Put(HERD[index + 1], place:At((index + 0.2) / 3, index * 0.382 + 0.12, 0), {
				scale = HEAD,
				shadow = false,
			})
		end
		for index = 0, 1 do
			place:Put(
				if index == 0 then "fluff/calf" else "fluff/bear",
				place:At(0.3 + index * 0.4, index * 0.382 + 0.3, 390),
				{ scale = 2.4, shadow = false }
			)
		end
	end,

	Moments = Moments.List,

	-- The flyer touched a puff (init.luau hears it).
	Bump = function()
		Dust.bump = 1
	end,

	Items = {
		star = "fluff/star",
		ring = "fluff/ring",
		glow = "fluff/glow",
		hazard = "fluff/puff",
		nest = "fluff/nest",
		cell = "fluff/cell",
	},
}
