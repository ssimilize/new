--[[
	Skies: the constellations over all ranches. Over the own one all of them, over the others the newest few.

		local skies = Skies.new(ctx)
		skies:Set(key, plot, sky, own)    sky = { [line] = { stars, slot } } as the server tells it, nil: nobody lives there
		skies:Hold(key, line)             a show is on its way there: what is in the sky stays as it is until skies:Show(key, line)
		skies:Step(dt)                    now and then one of them glitters
		skies:At(key, line, slot?) -> CFrame?     the middle of the picture, its face towards the ranch
		skies:Destroy()
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lines = require(ReplicatedStorage.Content.Lines)
local Night = require(ReplicatedStorage.Systems.Starbirth.Night)

local Skies = {}
Skies.__index = Skies

local OTHERS = { 1, 3, 4 } -- constellations over somebody else's ranch, by quality
local SPARKS, FEWER = 9, 2 -- big stars in one picture: here, over there

function Skies.new(ctx: any)
	local folder = Instance.new("Folder")
	folder.Name = "Constellations"
	folder.Parent = workspace
	return setmetatable({
		ctx = ctx,
		folder = folder,
		homes = {}, -- [key] = { plot, sky, own, held = { [line] = true }, drawn = { [line] = { stars, slot, things } } }
		next = 6,
		turn = 0,
	}, Skies) :: any
end

local function drop(self: any, picture: any)
	for _, thing in picture.things do
		self.ctx.World.Kit:Drop(thing)
	end
end

function Skies:_draw(home: any, line: string, row: any)
	local Kit = self.ctx.World.Kit
	local at = home.plot * Night.at(row.slot)
	local options = { parent = self.folder, shadow = false }
	local things = { Kit:Put("birth/" .. line, at, options) }
	for n = 1, math.min(row.stars, if home.own then SPARKS else FEWER) do
		local x, y = Night.spark(line, n)
		table.insert(things, Kit:Put("birth/spark", at * CFrame.new(x, y, 0.8), options))
	end
	home.drawn[line] = { stars = row.stars, slot = row.slot, things = things }
end

function Skies:_sync(home: any)
	local list = {}
	for line, row in home.sky do
		if Lines.ById[line] and type(row) == "table" and row.slot and row.stars then
			table.insert(list, { line = line, row = row })
		end
	end
	table.sort(list, function(a, b)
		return a.row.slot > b.row.slot
	end)
	local most = if home.own then #list else OTHERS[self.ctx.Prefs.Quality()] or 4
	local wanted = {}
	for index = 1, math.min(most, #list) do
		wanted[list[index].line] = list[index].row
	end
	for line, picture in table.clone(home.drawn) do
		local row = wanted[line]
		if not home.held[line] and (not row or row.stars ~= picture.stars or row.slot ~= picture.slot) then
			home.drawn[line] = nil
			drop(self, picture)
		end
	end
	for line, row in wanted do
		if not home.drawn[line] and not home.held[line] then
			self:_draw(home, line, row)
		end
	end
end

function Skies:_home(key: string): any
	local home = self.homes[key]
	if not home then
		home = { sky = {}, held = {}, drawn = {}, plot = CFrame.identity }
		self.homes[key] = home
	end
	return home
end

function Skies:Set(key: string, plot: CFrame, sky: any?, own: boolean?)
	if not sky and not self.homes[key] then
		return
	end
	local home = self:_home(key)
	home.plot, home.sky, home.own = plot, sky or {}, own == true
	self:_sync(home)
	if not sky and next(home.drawn) == nil and next(home.held) == nil then
		self.homes[key] = nil
	end
end

function Skies:Hold(key: string, line: string)
	self:_home(key).held[line] = true
end

function Skies:Show(key: string, line: string)
	local home = self.homes[key]
	if home and home.held[line] then
		home.held[line] = nil
		self:_sync(home)
	end
end

function Skies:At(key: string, line: string, slot: number?): CFrame?
	local home = self.homes[key]
	local row = home and home.sky[line]
	local place = slot or row and row.slot
	return if home and place then home.plot * Night.at(place) else nil
end

function Skies:Step(dt: number)
	self.next -= dt
	if self.next > 0 then
		return
	end
	self.turn += 1
	self.next = 5 + self.turn * 3.7 % 6
	local all = {}
	for _, home in self.homes do
		if home.own then
			for line, picture in home.drawn do
				table.insert(
					all,
					{ at = home.plot * Night.at(picture.slot), line = line, slot = picture.slot }
				)
			end
		end
	end
	if #all == 0 then
		return
	end
	table.sort(all, function(a, b)
		return a.slot < b.slot
	end)
	local one = all[self.turn % #all + 1]
	local x, y = Night.spark(one.line, self.turn)
	self.ctx.Stage.Fx:Burst("stars", (one.at * CFrame.new(x, y, 1)).Position, { size = 7, count = 0.5 })
end

function Skies:Destroy()
	for _, home in self.homes do
		for _, picture in home.drawn do
			drop(self, picture)
		end
	end
	table.clear(self.homes)
	self.folder:Destroy()
end

return Skies
