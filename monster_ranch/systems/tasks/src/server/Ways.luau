--[[
	Ways: those of the thirty ways to a new friend (content/Ways, design/wild/WAYS.md) that live on this shelf. A way hides in a place one
	knows already: at the start of a race somebody scrapes a line into the ground, on the scales sits somebody shy.

	  Session  ways = { [way] = { line, stuff, tries } }      who waits for me there now; her phone shows it to her
	  Save     tries = { [way] = n }                          so often it has got away; each time it is easier (Config.WAYS)

	Its shelf (shelf.Ways):
	  Of(player, way) -> row | nil            Tries(player, way) -> n        Slip(player, way): it has got away once more
	  Give(player, way, size, lines?)         she has done it: into her hands. Everybody who helped gets one of her own; lines = who may come
	                                          after all (the pond: by the size of the print)
	  Here(place, way, reach) -> player | nil    somebody within reach whom it waits for
]]
local Config = require(game:GetService("ReplicatedStorage").Systems.Tasks.Config)

local Ways = {}

local ctx: any
local shelf: any
local places: any

local function mine(player: any): any
	local session = ctx:Session(player)
	return session and session.ways
end

function Ways.Of(player: any, way: string): any
	local all = mine(player)
	return all and all[way] or nil
end

function Ways.Tries(player: any, way: string): number
	local save = ctx:Section(player)
	return save and save.tries[way] or 0
end

function Ways.Slip(player: any, way: string)
	local save, row = ctx:Section(player), Ways.Of(player, way)
	if save and row then
		save.tries[way] = (save.tries[way] or 0) + 1
		ctx:Dirty(player, "tries", way)
		row.tries = save.tries[way]
		ctx:DirtySession(player, "ways")
	end
end

function Ways.Give(player: any, way: string, size: number, lines: { string }?)
	local row = Ways.Of(player, way)
	if row and shelf.Wild then
		row = lines and shelf.Friends:Wish(player, lines, row.land) or row
		mine(player)[way] = nil
		ctx:DirtySession(player, "ways")
		local save = ctx:Section(player)
		if save.tries[way] then
			save.tries[way] = nil
			ctx:Dirty(player, "tries", way)
		end
		shelf.Wild:Rest(player, way)
		shelf.Wild:Give(player, way, { line = row.line, stuff = row.stuff }, size)
	end
end

function Ways.Here(place: any, way: string, reach: number): any
	for _, player in shelf.Mount:Within(place.x, place.z, reach) do
		if Ways.Of(player, way) then
			return player
		end
	end
	return nil
end

local function open(player: any, way: string, rule: any): boolean
	return shelf.Wild:Ready(player, way)
		and (#shelf.Friends:List(player) >= rule.friends or shelf.Wild:Played(player) >= rule.hours * 3600)
end

-- Who comes is worked out anew in each land: it is made of what this land is made of.
local function look()
	for _, player in ctx:Players() do
		local at, all = shelf.Mount:Where(player), mine(player)
		if not at or not all then
			continue
		end
		local land = shelf.Land:At(at.x, at.z)
		for way, rule in Config.WAYS do
			local near = false
			for _, place in places do
				near = near
					or place.kind == rule.kind
						and (place.x - at.x) ^ 2 + (place.z - at.z) ^ 2 < Config.LOOK ^ 2
			end
			local row = all[way]
			if near and not shelf.Mine(player) and (not row or row.land ~= land) then
				local wish = open(player, way, rule) and shelf.Friends:Wish(player, rule.lines, land)
				if wish or row then
					all[way] = wish
							and {
								line = wish.line,
								stuff = wish.stuff,
								land = land,
								tries = Ways.Tries(player, way),
							}
						or nil
					ctx:DirtySession(player, "ways")
				end
			end
		end
	end
end

function Ways.Init(context: any, itsShelf: any, itsPlaces: any)
	ctx, shelf, places = context, itsShelf, itsPlaces
	shelf.Ways = Ways
	if shelf.Wild and shelf.Wild.Give then
		ctx:Every(2, look)
	end
end

return Ways
