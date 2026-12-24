--[[
	Ways: those of the thirty ways to a new friend (content/Ways, design/wild/WAYS.md) that live on this shelf. A way hides in a place one
	knows already: at the start of a race somebody scrapes a line into the ground, on the scales sits somebody shy.

	  Session  ways = { [way] = { line, stuff, tries } }      who waits for me there now; her phone shows it to her
	  Save     tries = { [way] = n }                          so often it has got away; each time it is easier (Config.WAYS)

	Its shelf (shelf.Ways):
	  Of(player, way) -> row | nil            Tries(player, way) -> n        Slip(player, way): it has got away once more
	  Give(player, way, size, lines?)         she has done it: into her hands. Everybody who helped gets one of her own; lines = who may come
	                                          after all (the pond: by the size of the print)
	  Turn(player, way, x, z, size)           one of them turns round between there and her, and waits (row.wait = { x, z, near, till }) for
	                                          somebody of its own size who sits down with it: then Give. Too late: with the next herd
	  Here(place, way, reach) -> player | nil    somebody within reach whom it waits for
]]
local Shared = game:GetService("ReplicatedStorage").Systems.Tasks
local Config = require(Shared.Config)
local Rules = require(Shared.Rules)

local Ways = {}

local ctx: any
local shelf: any
local places: any
local sits: { [any]: any } = {} -- [player] = { x, z, since }: she stands still beside the one that waits

local function mine(player: any): any
	local session = ctx:Session(player)
	return session and session.ways
end

-- What the book calls it (content/Ways).
function Ways.Id(way: string): string
	return Config.WAYS[way].id or way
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
		local id = Ways.Id(way)
		shelf.Wild:Rest(player, id)
		shelf.Wild:Give(player, id, { line = row.line, stuff = row.stuff }, size)
	end
end

function Ways.Turn(player: any, way: string, x: number, z: number, size: number)
	local row, at = Ways.Of(player, way), shelf.Mount:Where(player)
	if not row or not at then
		return
	end
	local rule = Config.TURN
	local near = rule.near[size + 1]
	local dx, dz = at.x - x, at.z - z
	local far = math.sqrt(dx * dx + dz * dz)
	local go = math.min(far * 0.6, near * 2.2) / math.max(far, 0.1)
	row.wait = { x = x + dx * go, z = z + dz * go, near = near, size = size, till = ctx:Exact() + rule.waits }
	sits[player] = nil
	ctx:DirtySession(player, "ways")
end

local function turned()
	local now, rule = ctx:Exact(), Config.TURN
	for _, player in ctx:Players() do
		for way, row in mine(player) or {} do
			local wait, at = row.wait, shelf.Mount:Where(player)
			if not wait or not at then
				continue
			end
			local close = (at.x - wait.x) ^ 2 + (at.z - wait.z) ^ 2 < wait.near ^ 2
				and shelf.Size(player) == wait.size
			local sit = sits[player]
			if not close then
				sits[player] = nil
				if now > wait.till then
					row.wait = nil
					ctx:DirtySession(player, "ways")
				end
			elseif not sit or (at.x - sit.x) ^ 2 + (at.z - sit.z) ^ 2 > 2.25 then
				sits[player] = { x = at.x, z = at.z, since = now }
			elseif now - sit.since >= rule.sits then
				sits[player] = nil
				Ways.Give(player, way, wait.size)
				break -- the table has changed
			end
		end
	end
end

function Ways.Gone(player: any)
	sits[player] = nil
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
	return shelf.Wild:Ready(player, Ways.Id(way))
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
			local spot = rule.spot and Rules.world(rule.spot)
			local near = spot ~= nil and (spot.x - at.x) ^ 2 + (spot.z - at.z) ^ 2 < Config.LOOK ^ 2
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
		ctx:Every(0.3, turned)
	end
end

return Ways
