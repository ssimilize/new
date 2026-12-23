--[[
	Star Birth, server: a giant leaves over the seesaw, a constellation stays, a newborn comes home.

	Save      births (all of them); sky[line] = { stars, slot }: one star for each birth of that line, slot = the
	          how many-eth constellation it is, so it never moves
	Action    Begin           Events   Begun, Born, Off (to everybody)           Topic   Born
	Public    global.Ranch.plots.p<n>.constellations, through Ranch:RegisterVisitorView
	API       README.md

	Nothing is written until the launch is over. Then record, weight and rank change in one step without a pause, and
	all of them lie in one profile: no save can hold one without the others.
]]

local replicated = game:GetService("ReplicatedStorage")
local Laws = require(replicated.Content.Laws)
local Lines = require(replicated.Content.Lines)
local SeesawRules = require(replicated.Systems.Seesaw.Rules)
local shared = replicated.Systems.Starbirth
local Config = require(shared.Config)
local Rules = require(shared.Rules)

local Starbirth = {
	Name = "Starbirth",
	Dependencies = { "Pets", "Flight", "Seesaw" },
	OptionalDependencies = { "Ranch" },
	Profile = {
		Version = 1,
		Default = function()
			return { births = 0, sky = {} }
		end,
	},
}

export type Star = { stars: number, slot: number }
type Birth = {
	asked: number, -- the id the phone sent: the same one again gets the same answer
	line: string,
	rank: number, -- her bowl at the button
	eaten: number,
	show: any, -- what Begin answered; `born` or `off` is added at the end
	over: boolean,
}

local ctx, Pets, Flight, Seesaw
local births: { [any]: Birth } = {} -- the running one, or the last one for a repeat

-- ─── Reading ─────────────────────────────────────────────────────────────────────────

-- [line] = { stars, slot }, a copy. A line that is gone from the content stays in the save and is left out here.
function Starbirth:Constellations(player): { [string]: Star }
	local save, out = ctx:Section(player), {}
	for line, row in if save then save.sky else {} do
		if Lines.ById[line] then
			out[line] = { stars = row.stars, slot = row.slot }
		end
	end
	return out
end

function Starbirth:Births(player): number
	local save = ctx:Section(player)
	return if save then save.births else 0
end

-- The line that is leaving now.
function Starbirth:Running(player): string?
	local birth = births[player]
	return if birth and not birth.over then birth.line else nil
end

local function teamOf(player): ({ Rules.Pet }, number)
	local team, rows = Pets:Team(player), {}
	for index, line in team.jump do
		rows[index] = { line = line, kg = Pets:Kg(player, line), rank = Pets:Get(player, line).rank }
	end
	return rows, #team.fly
end

-- What the button shows; nil for a pet that does not jump.
function Starbirth:Preview(player, line: string): Rules.Preview?
	local team, crew = teamOf(player)
	return Rules.preview(team, line, {
		flight = Flight:Last(player),
		jar = Pets:Stars(player),
		crew = crew,
	})
end

-- ─── The end ─────────────────────────────────────────────────────────────────────────

local function off(player, birth: Birth, why: string)
	birth.over = true
	birth.show.off = why
	ctx.Net:FireAll("Off", { user = player.UserId, id = birth.show.id, why = why })
end

-- The launch is over. Nothing in here may yield, and Pets:StarBirth comes last: it is the first thing that others
-- hear of, and whoever saves then finds everything in its place.
local function born(player, birth: Birth, beat)
	if birth.over then
		return
	end
	local line = birth.line
	local pet = Pets:Get(player, line)
	-- Bowls can be swapped while she stands there. A rank is only for the bowl that was weighed, or one as full.
	if not pet or pet.rank ~= birth.rank or pet.eaten < birth.eaten then
		off(player, birth, "bowl")
		return
	end
	birth.over = true
	Pets:AddStars(player, pet.eaten - birth.eaten, "birth") -- fed on the plank: that meal was not for the sky

	local save = ctx:Section(player)
	local row = save.sky[line]
	if not row then
		local slot = 1
		for _ in save.sky do
			slot += 1
		end
		row = { stars = 0, slot = slot }
		save.sky[line] = row
	end
	row.stars += 1
	save.births += 1
	ctx:Dirty(player, "sky", line)
	ctx:Dirty(player, "births")
	local rank = Pets:StarBirth(player, line)

	local result = {
		user = player.UserId,
		id = birth.show.id,
		line = line,
		name = pet.name,
		rank = rank,
		kg = birth.show.kg,
		stars = row.stars,
		slot = row.slot,
		births = save.births,
		grades = beat.grades,
		beat = beat.beat,
		full = beat.full,
	}
	birth.show.born = result
	ctx:RequestSave(player)
	ctx.Net:FireAll("Born", result)
	ctx.Analytics.Custom(player, "Star_Birth", rank, { line = line })
	ctx.Bus:Publish("Born", player, result)
end

-- ─── The beginning ───────────────────────────────────────────────────────────────────

local function begin(player, args)
	local last = births[player]
	if last and last.asked == args.id then
		return last.show
	end
	local line = args.line
	local pet = Pets:Get(player, line)
	if not pet then
		return { refused = "unknown" }
	end
	local team = teamOf(player)
	local preview = Rules.preview(team, line)
	if not preview then
		return { refused = "not_jumping" }
	elseif not preview.ready then
		return { refused = preview.reason }
	elseif not Flight:Clear(player) then -- Seesaw does not ask when no flight follows
		return { refused = "flying" }
	end

	local jumpers, falls = {}, {}
	for index, other in Rules.jumpers(team, line) do
		falls[index] = Lines.ById[other.line].fall
		jumpers[index] = { line = other.line, fall = falls[index], kg = other.kg }
	end
	local birth: Birth
	local launch = Seesaw:Launch(player, {
		by = "birth",
		jumpers = jumpers,
		ruler = Laws.METRES * preview.others / preview.kg, -- the seesaw's own rule, with her on the light end
		flight = false,
		done = function(_, beat)
			born(player, birth, beat)
		end,
	})
	if not launch then
		return { refused = "busy" }
	end
	local ranch = if ctx:HasSystem("Ranch") then ctx:GetSystem("Ranch") else nil
	birth = {
		asked = args.id,
		line = line,
		rank = pet.rank,
		eaten = pet.eaten,
		over = false,
		show = {
			user = player.UserId,
			plot = ranch and ranch:PlotOf(player),
			id = launch.id,
			seed = launch.seed,
			by = launch.by,
			jumpers = launch.jumpers,
			crew = launch.crew,
			ruler = launch.ruler,
			last = launch.last,
			line = line,
			kg = preview.kg,
			rank = pet.rank,
			name = pet.name,
			coat = pet.worn,
			gift = pet.gift,
		},
	}
	births[player] = birth
	ctx:After(launch.last + Config.GRACE, function() -- a phone that fell silent costs her nothing
		born(player, birth, SeesawRules.judge({}, #jumpers))
	end)
	ctx.Net:FireAll("Begun", birth.show)
	return birth.show
end

-- ─── Life ────────────────────────────────────────────────────────────────────────────

function Starbirth.Init(context)
	ctx = context
	Pets = ctx:GetSystem("Pets")
	Flight = ctx:GetSystem("Flight")
	Seesaw = ctx:GetSystem("Seesaw")
	ctx.Net:Handle("Begin", begin)
end

function Starbirth.Start()
	if ctx:HasSystem("Ranch") then
		ctx:GetSystem("Ranch"):RegisterVisitorView("constellations", function(player)
			local sky = Starbirth:Constellations(player)
			return if next(sky) then sky else nil
		end)
	end
end

function Starbirth.PlayerRemoving(player)
	local birth = births[player]
	births[player] = nil
	if birth and not birth.over then
		off(player, birth, "left")
	end
end

return Starbirth
