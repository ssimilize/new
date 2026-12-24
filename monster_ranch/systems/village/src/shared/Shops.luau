--!strict
--[[
	Shops: the eighteen who would like to live on a ranch (design/wild/home/TOGETHER.md 5). Everybody is a figure of a land with
	another hat: a cousin of the one out there.

	  id        its recipe is <land>/<id>
	  beside    what must stand beside a house, so that it sits down in front of the door (Match): a thing, or `flat` studs of free
	            ground, `sky` = nothing over the house, `edge` = so near to the fence, `count` = so many of them
	  goods     four, by the size the house has tonight: { id, kind }. Looks, toys, treats and jokes: nothing here makes strong
	  soon      not built yet: it does not come
]]

export type Good = { id: string, kind: string }
export type Row = {
	id: string,
	land: string,
	name: string,
	beside: { [string]: any },
	goods: { Good },
	soon: boolean,
}

local List: { Row } = {}

local function row(
	id: string,
	land: string,
	name: string,
	beside: { [string]: any },
	goods: { string },
	soon: boolean?
)
	local list: { Good } = {}
	for index, text in goods do
		local kind, good = string.match(text, "^(%l+) (%l+)$")
		list[index] = { id = assert(good, text), kind = assert(kind, text) }
	end
	table.insert(List, {
		id = id,
		land = land,
		name = name,
		beside = beside,
		goods = list,
		soon = soon == true,
	})
end

-- The first six
row(
	"goose",
	"toon",
	"Washer-goose",
	{ kind = "wet" },
	{ "look shine", "look scarf", "toy line", "joke sail" }
)
row(
	"baker",
	"moon",
	"Baker",
	{ ids = "work_oven work_mill" },
	{ "treat biscuit", "treat buns", "treat cake", "toy cakehouse" }
)
row(
	"pincushion",
	"plush",
	"Tailor",
	{ ids = "work_dye" },
	{ "look button", "look bow", "toy trousers", "joke shawl" }
)
row("dillo", "clay", "Bowler", { flat = 20 }, { "toy marbles", "toy jump", "toy ninepins", "joke ball" })
row(
	"cat",
	"film",
	"Film-cat",
	{ words = "bed sheet wall screen frame quilt" },
	{ "toy flicker", "toy shadows", "toy cinema", "joke clouds" }
)
row(
	"bear",
	"plush",
	"Bear",
	{ words = "bed cushion pillow quilt hammock chair" },
	{ "toy teddy", "joke hug", "toy story", "joke sleepover" }
)

-- Later
row(
	"mole",
	"toon",
	"Lamp-mole",
	{ kind = "leaf" },
	{ "joke finds", "toy hole", "toy cellar", "toy well" },
	true
)
row(
	"cow",
	"jelly",
	"Milk-cow",
	{ kind = "bounce" },
	{ "treat sip", "treat shake", "toy pool", "joke wave" },
	true
)
row(
	"octo",
	"jelly",
	"Juggler",
	{ kind = "spin" },
	{ "toy three", "toy guests", "toy monsters", "look lanterns" },
	true
)
row("llama", "clay", "Pot-lady", { work = true }, { "toy whistle", "look pot", "toy jar", "joke tub" }, true)
row(
	"elephant",
	"foil",
	"Balloon-elephant",
	{ sky = true },
	{ "toy grin", "toy kitten", "toy hoist", "joke tiptoe" },
	true
)
row(
	"giraffe",
	"foil",
	"Lamp-giraffe",
	{ words = "lamp lantern candle torch glow spot", count = 3 },
	{ "toy sparks", "toy swing", "toy carousel", "joke blink" },
	true
)
row(
	"cub",
	"painted",
	"Painter",
	{ words = "pond pool puddle river falls", edge = 12 },
	{ "look stamp", "look colours", "toy door", "look sky" },
	true
)
row(
	"hedgehog",
	"painted",
	"Picnic-hedgehog",
	{ ids = "work_oven", words = "table picnic blanket" },
	{ "treat wish", "toy blanket", "toy table", "treat soup" },
	true
)
row(
	"frog",
	"film",
	"Banjo-frog",
	{ kind = "ring" },
	{ "toy hum", "look steps", "toy floor", "joke hop" },
	true
)
row(
	"cria",
	"fluff",
	"Curler",
	{ kind = "wet", words = "mirror mirrorball" },
	{ "look curl", "look fur", "toy slide", "joke comb" },
	true
)
row("yeti", "fluff", "Snow-man", { words = "slide slider ramp" }, {
	"toy ball",
	"toy sledge",
	"toy fort",
	"look snow",
}, true)
row(
	"robot",
	"moon",
	"Lost-and-found robot",
	{ ids = "work_copier work_collector" },
	{ "joke count", "toy copy", "toy drawers", "look statue" },
	true
)

local ById: { [string]: Row } = {}
for _, one in List do
	ById[one.id] = one
end

return { List = List, ById = ById }
