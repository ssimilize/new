--[[
	Pets, server: the jar of stars, every pet and the team.

	Save      jar; pets[line] = { eaten, rank, twins, coats, worn, name, hearts, gift, shown }; team = { jump, fly }
	Actions   Feed, Swap, Team, Name, Dress       Event   Gift
	Topics    Changed { what }, Arrived, Twin, Fed, Grown
	API       README.md. Only this system writes the jar and the pets; others go through the functions below.
]]

local replicated = game:GetService("ReplicatedStorage")
local Lines = require(replicated.Content.Lines)
local Laws = require(replicated.Content.Laws)
local Providers = require(replicated.Packages.Providers)
local shared = replicated.Systems.Pets
local Config = require(shared.Config)
local Rules = require(shared.Rules)

local Pets = {
	Name = "Pets",
	Profile = {
		Version = 1,
		Default = function()
			return { jar = 0, pets = {}, team = { jump = {}, fly = {} } }
		end,
	},
}

local ctx
local places = Providers.new("Pets.Places")
local seats = Providers.new("Pets.Seats")

function Pets.Init(context)
	ctx = context
	ctx.Net:Handle("Feed", Pets._Feed)
	ctx.Net:Handle("Swap", Pets._Swap)
	ctx.Net:Handle("Team", Pets._SetTeam)
	ctx.Net:Handle("Name", Pets._Rename)
	ctx.Net:Handle("Dress", Pets._Dress)
end

-- A team from an older game may name a pet that is gone from the content; nobody else is moved.
function Pets.PlayerAdded(player)
	local save = ctx:Section(player)
	local seen = {}
	for _, group in { save.team.jump, save.team.fly } do
		for i = #group, 1, -1 do
			local line = group[i]
			if not Lines.ById[line] or not save.pets[line] or seen[line] then
				table.remove(group, i)
			else
				seen[line] = true
			end
		end
	end
end

-- ─── Stars ───────────────────────────────────────────────────────────────────────────

function Pets:Stars(player): number
	local save = ctx:Section(player)
	return if save then save.jar else 0
end

-- Returns what was really added: whole stars, never less than none.
function Pets:AddStars(player, amount: number, why: string): number
	local save = ctx:Section(player)
	if not save or type(amount) ~= "number" or amount ~= amount or amount < 1 then
		return 0
	end
	local added = math.min(math.floor(math.min(amount, Config.MOST)), Config.MOST - save.jar)
	save.jar += added
	ctx:Dirty(player, "jar")
	ctx.Analytics.Economy(player, true, "Stars", added, save.jar, why)
	return added
end

-- All of it or nothing.
function Pets:TakeStars(player, amount: number, why: string): boolean
	local save = ctx:Section(player)
	if not save or type(amount) ~= "number" or not (amount >= 0 and amount <= save.jar) then
		return false
	end
	amount = math.ceil(amount)
	save.jar -= amount
	ctx:Dirty(player, "jar")
	ctx.Analytics.Economy(player, false, "Stars", amount, save.jar, why)
	return true
end

-- ─── Reading ─────────────────────────────────────────────────────────────────────────

local function petOf(player, line: string): Rules.Pet?
	local save = ctx:Section(player)
	return if save and Lines.ById[line] then save.pets[line] else nil
end

function Pets:Has(player, line: string): boolean
	return petOf(player, line) ~= nil
end

-- Read only: change a pet through the functions below.
function Pets:Get(player, line: string): Rules.Pet?
	return petOf(player, line)
end

function Pets:Lines(player): { string }
	local list = {}
	for _, row in Lines.List do
		if petOf(player, row.id) then
			table.insert(list, row.id)
		end
	end
	return list
end

function Pets:Kg(player, line: string): number
	return Rules.kg(petOf(player, line))
end

function Pets:Form(player, line: string): number
	return Laws.form(self:Kg(player, line))
end

function Pets:Heaviest(player): (string?, number)
	local best, most = nil, 0
	for _, line in self:Lines(player) do
		local kg = self:Kg(player, line)
		if kg > most then
			best, most = line, kg
		end
	end
	return best, most
end

function Pets:Team(player): Rules.Team
	local team = ctx:Section(player).team
	return { jump = table.clone(team.jump), fly = table.clone(team.fly) }
end

function Pets:Shine(player, lines: { string }): number
	return Rules.teamShine(ctx:Section(player).pets, lines)
end

function Pets:Coats(player): number
	local count = 0
	for _, pet in ctx:Section(player).pets do
		count += #pet.coats
	end
	return count
end

-- ─── Writing ─────────────────────────────────────────────────────────────────────────

local function changed(player, what: string)
	ctx.Bus:Publish("Changed", player, { what = what })
end

-- After her weight changed: tells it when she shows another form than `before`.
local function weighed(player, line: string, pet: Rules.Pet, before: number)
	local form = Laws.form(Rules.kg(pet))
	if form ~= before then
		pet.shown = math.max(pet.shown, form)
		ctx.Bus:Publish("Grown", player, { line = line, from = before, to = form })
	end
end

export type Welcome = { new: boolean, twins: number, family: number, up: boolean, newCoat: boolean }

-- An egg opened: she moves in, or a twin joins the family. Only eggs calls this.
function Pets:Welcome(player, line: string, coat: string?): Welcome
	assert(Lines.ById[line], "Pets:Welcome: no line " .. tostring(line))
	local save = ctx:Section(player)
	local pet = save.pets[line]
	local new = pet == nil
	local up = false
	if not pet then
		pet = Rules.newborn()
		save.pets[line] = pet
		if #save.team.jump == 0 then -- the first pet takes the first place by herself
			table.insert(save.team.jump, line)
			ctx:Dirty(player, "team")
		end
	else
		local before = Rules.family(pet.twins)
		pet.twins += 1
		up = Rules.family(pet.twins) > before
	end
	local newCoat = coat ~= nil and not table.find(pet.coats, coat)
	if newCoat then
		table.insert(pet.coats, coat)
		pet.worn = coat
	end
	ctx:Dirty(player, "pets", line)
	local family = Rules.family(pet.twins)
	if new then
		ctx.Bus:Publish("Arrived", player, { line = line })
	else
		ctx.Bus:Publish("Twin", player, { line = line, twins = pet.twins, family = family, up = up })
	end
	changed(player, "line")
	return { new = new, twins = pet.twins, family = family, up = up, newCoat = newCoat }
end

-- Hearts for a wish or a cuddle. A present they open is put on at once.
function Pets:AddHearts(player, line: string, count: number): number
	local pet = petOf(player, line)
	if not pet then
		return 0
	end
	local before = Rules.gift(pet.hearts)
	pet.hearts += math.max(0, math.floor(count))
	local gift = Rules.gift(pet.hearts)
	ctx:Dirty(player, "pets", line)
	if gift > before then
		pet.gift = gift
		ctx.Net:Fire(player, "Gift", { line = line, gift = gift })
		changed(player, "look")
	end
	return pet.hearts
end

-- She left for the stars and comes back as a newborn that grows four times as fast. Only starbirth calls this.
function Pets:StarBirth(player, line: string): number
	local pet = petOf(player, line)
	if not pet then
		return 0
	end
	pet.eaten = 0
	pet.rank += 1
	ctx:Dirty(player, "pets", line)
	changed(player, "weight")
	return pet.rank
end

-- ─── The team ────────────────────────────────────────────────────────────────────────

-- fn(player) -> places on the ramp above the first.
function Pets:RegisterPlaces(name: string, fn)
	return places:Register(name, fn)
end

-- fn(player) -> seats a crew pet may take now.
function Pets:RegisterSeats(name: string, fn)
	return seats:Register(name, fn)
end

function Pets._SetTeam(player, args)
	local save = ctx:Section(player)
	local why = Rules.checkTeam(
		args,
		save.pets,
		math.clamp(1 + places:Sum(player), 1, Config.JUMPERS),
		math.clamp(seats:Sum(player), 0, Config.CREW)
	)
	if why then
		ctx:Fail(why)
	end
	save.team = { jump = table.clone(args.jump), fly = table.clone(args.fly) }
	ctx:Dirty(player, "team")
	changed(player, "team")
	return { jump = args.jump, fly = args.fly }
end

-- ─── Actions of the card and the bowl ────────────────────────────────────────────────

local function mine(player, line: string): Rules.Pet
	local pet = petOf(player, line)
	if not pet then
		ctx:Fail("That pet does not live here yet.")
	end
	return pet :: Rules.Pet
end

function Pets._Feed(player, args)
	local save = ctx:Section(player)
	local pet = mine(player, args.line)
	local fed = math.min(args.stars, save.jar, Config.MOST - pet.eaten)
	if fed > 0 then
		local before = Laws.form(Rules.kg(pet))
		save.jar -= fed
		pet.eaten += fed
		ctx:Dirty(player, "jar")
		ctx:Dirty(player, "pets", args.line)
		ctx.Bus:Publish("Fed", player, { line = args.line, stars = fed, kg = Rules.kg(pet) })
		weighed(player, args.line, pet, before)
		changed(player, "weight")
	end
	local kg = Rules.kg(pet)
	return { fed = fed, jar = save.jar, kg = kg, form = Laws.form(kg) }
end

-- The bowls change places: everything eaten and the star ranks. Names, coats and hearts stay where they are.
function Pets._Swap(player, args)
	local a, b = mine(player, args.a), mine(player, args.b)
	if a ~= b then
		local formA, formB = Laws.form(Rules.kg(a)), Laws.form(Rules.kg(b))
		a.eaten, b.eaten = b.eaten, a.eaten
		a.rank, b.rank = b.rank, a.rank
		ctx:Dirty(player, "pets", args.a)
		ctx:Dirty(player, "pets", args.b)
		weighed(player, args.a, a, formA)
		weighed(player, args.b, b, formB)
		changed(player, "weight")
	end
	return { a = Rules.kg(a), b = Rules.kg(b) }
end

function Pets._Rename(player, args)
	local pet = mine(player, args.line)
	local text = string.gsub(string.gsub(args.name, "%c", ""), "^%s*(.-)%s*$", "%1")
	local name: string | false = false
	if text ~= "" then
		local filtered = ctx.Services.Text.Filter(text, player.UserId)
		if not ctx:IsReady(player) then
			return { name = pet.name }
		elseif not filtered then
			ctx:Fail("The name did not get through. Please try again.")
		elseif filtered ~= text then
			ctx:Fail("Please pick another name for her.")
		end
		name = filtered
	end
	pet.name = name
	ctx:Dirty(player, "pets", args.line)
	changed(player, "look")
	return { name = name }
end

function Pets._Dress(player, args)
	local pet = mine(player, args.line)
	local coat, gift = args.coat, args.gift
	if coat and coat ~= "none" and not table.find(pet.coats, coat) then
		ctx:Fail("She has not found that coat yet.")
	elseif gift and gift > Rules.gift(pet.hearts) then
		ctx:Fail("Her hearts have not opened that yet.")
	end
	if coat then
		pet.worn = if coat == "none" then false else coat
	end
	if gift then
		pet.gift = gift
	end
	ctx:Dirty(player, "pets", args.line)
	changed(player, "look")
	return { worn = pet.worn, gift = pet.gift }
end

return Pets
