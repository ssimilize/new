-- What peek.py can draw. Each gives a list of { name, eye, to, fov, floor, things = { { recipe, CFrame, scale } } }.
return function(get, CFrame, Vector3)
	local V = Vector3.new
	local Scenes = {}

	-- The old one: the pieces as they were before 24 Dec 2026.
	local function old(eyes)
		local list = { { "toon/umble_head", CFrame.new() }, { eyes, CFrame.new() } }
		for _, side in { -1, 1 } do
			table.insert(
				list,
				{ if side == 1 then "toon/umble_ear_l" else "toon/umble_ear_r", CFrame.new(side * 19, 17, 9) }
			)
		end
		return list
	end
	function Scenes.old()
		return {
			{
				name = "old",
				eye = V(70, 24, 130),
				to = V(0, 10, 18),
				fov = 40,
				things = old("toon/umble_eyes"),
			},
		}
	end

	local function head(face, at, ears)
		local Umble = get("Systems.Walk.Umble")
		local f = if type(face) == "string" then Umble.face(face) else face
		at = at or CFrame.new()
		local list = { { "toon/umble_head", at }, { "toon/umble_crown", at } }
		for part, place in Umble.parts(f) do
			table.insert(list, {
				"toon/umble_" .. (string.match(part, "^brow_%a$") or string.match(part, "^%a+")),
				at * place,
			})
		end
		for _, side in { -1, 1 } do
			table.insert(list, {
				if side == 1 then "toon/umble_ear_l" else "toon/umble_ear_r",
				at * Umble.ear(side, f.ear + (ears or 0), 0),
			})
		end
		return list
	end
	Scenes.head_ = head

	local AROUND = {
		{ "front", V(0, 16, 150) },
		{ "three quarters", V(86, 26, 122) },
		{ "side", V(150, 14, 22) },
		{ "below", V(50, -62, 118) },
		{ "above", V(-60, 96, 100) },
		{ "back", V(-90, 40, -100) },
	}
	for _, name in { "awake", "doze", "happy", "glad", "yawn", "asleep", "wow", "peek", "hum" } do
		Scenes[name] = function()
			local list = {}
			for _, at in AROUND do
				table.insert(list, {
					name = name .. " " .. at[1],
					eye = at[2] + V(0, 0, 20),
					to = V(0, 9, 20),
					fov = 32,
					things = head(name),
				})
			end
			return list
		end
	end
	function Scenes.faces()
		local list = {}
		for _, name in { "awake", "doze", "happy", "asleep", "peek", "glad", "wow", "hum", "yawn" } do
			table.insert(
				list,
				{ name = name, eye = V(48, 22, 158), to = V(0, 9, 20), fov = 31, things = head(name) }
			)
		end
		return list
	end
	-- The working sheet: four sides at rest, then every other face.
	function Scenes.look()
		local list = Scenes.awake()
		table.remove(list, 5)
		local faces = Scenes.faces()
		for i = 2, #faces do
			table.insert(list, faces[i])
		end
		return list
	end
	function Scenes.near()
		local list = {}
		for i, one in Scenes.look() do
			if i == 2 or i == 4 or i == 7 or i == 10 then
				one.fov = 23
				table.insert(list, one)
			end
		end
		return list
	end
	-- All of him: his deck at 64, on four legs.
	local function all(up, face, how)
		local Umble, Pose = get("Systems.Walk.Umble"), get("Systems.Walk.Pose")
		local list = {}
		local f = Umble.face(face or "awake")
		local deck = CFrame.new(0, 64 * (up or 1), 0)
		table.insert(list, { "toon/umble_body", deck })
		table.insert(list, { "toon/umble_moss", deck })
		local neck = deck * CFrame.new(0, -15, 57)
		table.insert(list, { "toon/umble_neck", neck })
		for _, one in head(f, neck * CFrame.new(0, 17, 35) * CFrame.Angles(math.rad(5), 0, 0)) do
			table.insert(list, one)
		end
		for i, leg in { { -1, 1, 0 }, { 1, 1, 10 }, { 1, -1, -8 }, { -1, -1, 6 } } do
			local fore = leg[2] == 1
			local hip = deck * V(leg[1] * 34, -19, leg[2] * 44)
			local lift = (how and i == 2) and 9 or 0
			local sole = V(leg[1] * 34, lift, leg[2] * 44 + leg[3])
			local step = CFrame.new(sole) * CFrame.Angles(math.rad(lift * 2), 0, 0)
			local upper, lower = Pose.leg(hip, step * V(0, Pose.ANKLE, -3), V(0, 0, 1), fore)
			table.insert(list, { "toon/umble_leg", upper })
			table.insert(list, { "toon/umble_shin", lower })
			table.insert(
				list,
				{ "toon/umble_foot", CFrame.new(sole) * CFrame.Angles(math.rad(lift * 2), 0, 0) }
			)
		end
		local at = deck * CFrame.new(0, -16, -55)
		for k, one in { { 36, -24 }, { 34, -44 }, { 30, -14 } } do
			local piece = at * CFrame.Angles(0, math.rad(6 * k), 0) * CFrame.Angles(math.rad(one[2]), 0, 0)
			piece = CFrame.new(at.Position)
				* CFrame.Angles(0, math.rad(6 * k), 0)
				* CFrame.Angles(math.rad(one[2]), 0, 0)
			table.insert(list, { "toon/umble_tail_" .. k, piece })
			at = piece * CFrame.new(0, 0, -one[1])
		end
		return list
	end
	function Scenes.body()
		local list = {}
		local things = all(1, "awake", true)
		for _, at in
			{
				{ "front", V(0, 60, 330) },
				{ "three quarters", V(220, 90, 270) },
				{ "side", V(330, 50, 20) },
				{ "back", V(-190, 90, -290) },
				{ "from the ground", V(120, 8, 190) },
				{ "above", V(150, 230, 170) },
			}
		do
			table.insert(
				list,
				{ name = at[1], eye = at[2], to = V(0, 42, 10), fov = 36, floor = 0, things = things }
			)
		end
		return list
	end
	-- Asleep round a ranch: a hill with a green rim, as home and land lay it.
	local function hill(x, z)
		local r = math.sqrt(x * x + z * z)
		local t = math.clamp((r - 50) / 22, 0, 1)
		return -11 * t * t * (3 - 2 * t)
	end
	local function rest(edge, now)
		local at = get("Systems.Walk.Pose").rest(edge, now, hill)
		local list = head("asleep", at.head)
		for i = #list, 1, -1 do
			if string.find(list[i][1], "_ear_") then
				table.remove(list, i)
			end
		end
		for key, recipe in
			{
				neck = "neck",
				ear_l = "ear_l",
				ear_r = "ear_r",
				paw1 = "foot",
				paw2 = "foot",
				mound1 = "mound",
				mound2 = "mound",
				mound3 = "mound",
				tail1 = "tail_1",
				tail2 = "tail_2",
				tail3 = "tail_3",
			}
		do
			table.insert(list, { "toon/umble_" .. recipe, at[key] })
		end
		table.insert(list, { "peek/hill", CFrame.new() })
		return list
	end
	function Scenes.rest()
		local list, things = {}, rest(44, 2)
		for _, at in
			{
				{ "from the meadow", V(20, 14, 260), V(-20, 6, 20), 40 },
				{ "his face", V(30, 14, 200), V(-44, 8, 80), 36 },
				{ "from the gate", V(6, 7, 40), V(-40, 2, 78), 60 },
				{ "from the left", V(-230, 40, 110), V(-20, 0, 20), 40 },
				{ "from behind", V(130, 60, -200), V(0, 0, -10), 44 },
				{ "above", V(-30, 230, 150), V(-10, 0, 16), 42 },
			}
		do
			table.insert(
				list,
				{ name = at[1], eye = at[2], to = at[3], fov = at[4], floor = -11, things = things }
			)
		end
		return list
	end
	function Scenes.flank()
		local things = all(1, "glad", true)
		return {
			{
				name = "his flank",
				eye = V(190, 60, 110),
				to = V(20, 42, 6),
				fov = 34,
				floor = 0,
				things = things,
			},
			{
				name = "his haunch",
				eye = V(150, 70, -170),
				to = V(20, 40, -30),
				fov = 34,
				floor = 0,
				things = things,
			},
		}
	end
	function Scenes.three()
		local list = {}
		for _, name in { "doze", "awake", "happy" } do
			table.insert(
				list,
				{ name = name, eye = V(26, 12, 158), to = V(0, 10, 20), fov = 33, things = head(name) }
			)
		end
		return list
	end
	function Scenes.gaze() -- as far as his eyes go, and nothing white behind a shut lid
		local list = {}
		for _, name in { "awake", "awake", "asleep", "happy" } do
			local f = get("Systems.Walk.Umble").face(name)
			f.lookX, f.lookY = if #list == 1 then 1 else -1, 0.5
			table.insert(
				list,
				{ name = name, eye = V(150, 14, 70), to = V(0, 10, 20), fov = 30, things = head(f) }
			)
		end
		return list
	end
	function Scenes.cheeks() -- both cheeks in every face that opens his mouth: no cut behind the corner
		local list = {}
		for _, name in { "glad", "hum", "wow", "yawn", "happy", "awake" } do
			for _, side in { 1, -1 } do
				table.insert(list, {
					name = name .. (if side == 1 then " left" else " right"),
					eye = V(side * 105, 4, 100),
					to = V(0, 4, 22),
					fov = 32,
					things = head(name),
				})
			end
		end
		return list
	end
	function Scenes.corners() -- the corner of his mouth from ahead, as the film sees him
		local list = {}
		for _, name in { "glad", "hum", "wow", "yawn" } do
			for _, side in { 1, -1 } do
				table.insert(list, {
					name = name .. (if side == 1 then " left" else " right"),
					eye = V(side * 46, 0, 150),
					to = V(side * 8, -4, 30),
					fov = 20,
					things = head(name),
				})
			end
		end
		return list
	end
	function Scenes.below() -- as one sees him from the ground
		local list = {}
		for _, name in { "awake", "glad", "happy" } do
			table.insert(
				list,
				{ name = name, eye = V(-34, -30, 150), to = V(0, 6, 20), fov = 32, things = head(name) }
			)
		end
		return list
	end
	function Scenes.kitten() -- his chest and his thighs from the ground
		local things = all(1, "awake", true)
		return {
			{ name = "chest", eye = V(75, 7, 190), to = V(5, 40, 30), fov = 50, floor = 0, things = things },
			{ name = "beside", eye = V(190, 7, 60), to = V(0, 44, 10), fov = 55, floor = 0, things = things },
		}
	end
	function Scenes.small() -- the four thumb-sized ones of the village
		local list = {}
		for _, id in { "up", "toon", "plush", "jelly" } do
			for _, eye in { V(5, 5, 12), V(0, 4, 13) } do
				table.insert(list, {
					name = id,
					eye = eye,
					to = V(0, 2.4, 0),
					fov = 34,
					things = { { "village/umble_" .. id, CFrame.new() } },
				})
			end
		end
		return list
	end
	function Scenes.far()
		local things = {
			{ "toon/umble_far_body", CFrame.new(0, 64, 0) },
			{ "toon/umble_far_head", CFrame.new(0, 66, 92) },
		}
		for _, side in { -1, 1 } do
			table.insert(things, { "toon/umble_far_leg", CFrame.new(side * 34, 45, 44) })
			table.insert(things, { "toon/umble_far_leg", CFrame.new(side * 34, 45, -44) })
		end
		local list = {}
		for _, at in { V(200, 90, 300), V(330, 60, 20) } do
			table.insert(
				list,
				{ name = "far", eye = at, to = V(0, 42, 10), fov = 40, floor = 0, things = things }
			)
		end
		local at = get("Systems.Walk.Pose").rest(44, 2, hill)
		local lying = {
			{ "toon/umble_far_sleep", at.head },
			{ "toon/umble_far_curl", CFrame.new(), 1.1 },
			{ "peek/hill", CFrame.new() },
		}
		for _, eye in { V(60, 40, 330), V(-230, 60, 110) } do
			table.insert(
				list,
				{ name = "far asleep", eye = eye, to = V(-10, 6, 20), fov = 34, floor = -11, things = lying }
			)
		end
		return list
	end
	return Scenes
end
