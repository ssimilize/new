-- What a guest with her lantern finds asleep once the table is set, for small and full ranches.   lune run labs/night/guest
local process = require("@lune/process")
local Loader = require("../../scripts/runtime/Loader")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local function N(name)
	return Loader.get("Systems.Night." .. name)
end
local Field, Waves, Light, Play, Rules, Verbs =
	N("Field"), N("Waves"), N("Light"), N("Play"), N("Rules"), Loader.get("Systems.Chain.Verbs")
local function act(recipe)
	return Verbs.of(recipe).act
end
local START = { p1 = { recipe = "work_mill", x = -14, z = 4, turn = 1, size = 1 } }
local LIST =
	{ "toon_slide", "toon_gong", "jelly_pudding", "toon_cannon", "plush_bed", "toon_tree", "clay_mud" }
for _, many in { 0, 3, 7 } do
	local pieces = table.clone(START)
	for i = 1, many do
		local a = i / many * 2 * math.pi
		pieces["p" .. i + 1] = {
			recipe = LIST[i],
			x = math.round(math.sin(a) * 26),
			z = math.round(math.cos(a) * 26),
			turn = 0,
			size = 1,
		}
	end
	for _, night in { 1, 2, 5, 12, 30 } do
		local plan = Waves.of(night, 1)
		local field = Field.new({ pieces = pieces, plan = plan, act = act })
		local book = Light.new({
			hands = { [7] = Light.awake(4 + many, 0, night), [8] = Rules.GUEST },
			things = field.things,
		})
		local play = Play.new({
			plan = plan,
			yard = field.yard,
			book = book,
			acts = field.acts,
			places = field.places,
		})
		Field.table(field, play, 7, {})
		local all, asleep = 0, 0
		for _, thing in book.things do
			all += 1
			if thing.lights + thing.coming == 0 then
				asleep += 1
			end
		end
		print(
			string.format(
				"%d own pieces, night %2d: %d ways, %2d things, %d asleep, %d left in the owner's hand",
				many + 1,
				night,
				#field.yard,
				all,
				asleep,
				book.hands[7]
			)
		)
	end
end
