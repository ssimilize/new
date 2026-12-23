--[[
	Pages: round pages of panels, a gutter between them, as wide as the world. One is the ground of Comic City. The other one is its
	lid: the world over this one brings its own floor, and nothing of that may hang into a comic before its page is turned.
	The way always goes through the middle of a panel; a star is punched out of it, and the hole stays, open to the next page.
	A page = { tiles, y, turn, shift }: place.Data.floorPage and place.Data.lidPage.
]]

type Any = any

local TAU = 2 * math.pi
local UNDER = 112 -- studs from the lid to the top of the world: what hangs from the next floor stays above it
local OUTER = { radius = 262, count = 12 }
local INNER = { radius = 130.5, count = 7 }
local DOWN = CFrame.Angles(math.pi / 2, 0, 0) -- a plug faces +z; in a page it looks down
local PLUGS = { "pow", "bam", "wow" }

local Pages = {}
Pages.Calm = function(): boolean -- init.luau: reduced motion, then nothing flashes
	return false
end

local function spot(page: Any, tile: Any): CFrame
	local angle = tile.angle * TAU + (if tile.outer then page.turn else 0)
	return CFrame.new(page.shift + Vector3.new(0, page.y, 0))
		* CFrame.Angles(0, angle, 0)
		* CFrame.new(0, 0, tile.radius)
end

local function make(place: Any, y: number, turn: number): Any
	local page: Any = { tiles = {}, y = y, turn = turn, shift = Vector3.zero }
	local function add(tile: Any, name: string)
		tile.thing = place:Put("comic/" .. name, spot(page, tile), { shadow = false, stay = true })
		table.insert(page.tiles, tile)
	end
	for index = 1, OUTER.count do
		local gate = index % 4 == 2
		local tile: Any =
			{ angle = (index - 1) / OUTER.count, radius = OUTER.radius, outer = true, gate = gate }
		add(tile, if gate then "pane_open" elseif index % 2 == 0 then "pane_bang" else "pane_star")
		if gate then
			local name = "comic/plug_" .. PLUGS[index // 4 + 1]
			tile.plug = place:Put(name, spot(page, tile) * DOWN, { shadow = false, stay = true })
		end
	end
	for index = 1, INNER.count do
		add({ angle = (index - 0.5) / INNER.count, radius = INNER.radius }, "pane_in")
	end
	return page
end

-- Turns the outer ring, so that this spot lies in the middle of a panel with a star.
local function turn(page: Any, at: Vector3)
	local angle, best = math.atan2(at.X, at.Z) / TAU, math.huge
	for _, tile in page.tiles do
		if tile.gate then
			local need = (angle - tile.angle + 0.5) % 1 - 0.5
			if math.abs(need) < math.abs(best) then
				best = need
			end
		end
	end
	page.turn = best * TAU
	if page.mid then
		-- At the floor the way comes through on a circle everybody knows. Up here it is somewhere else: the page moves there.
		local flat = Vector3.new(at.X, 0, at.Z)
		page.shift = flat - flat.Unit * OUTER.radius
		page.mid:PivotTo(CFrame.new(page.shift + Vector3.new(0, page.y, 0)))
	end
	for _, tile in page.tiles do
		local cframe = spot(page, tile)
		tile.thing:PivotTo(cframe)
		if tile.plug then
			tile.plug:PivotTo(cframe * DOWN)
		end
	end
end

-- Punches the star next to this spot out of the page.
local function punch(place: Any, page: Any, at: Vector3)
	local best, nearest = nil, 150
	for _, tile in page.tiles do
		local far = (spot(page, tile).Position - at).Magnitude
		if tile.plug and far < nearest then
			best, nearest = tile, far
		end
	end
	if best then
		place:Drop(best.plug)
		best.plug = nil
	end
end

local function scraps(place: Any, at: Vector3, up: boolean, bare: boolean?)
	local fx = place.Stage.Fx
	fx:Burst("shatter", at, { colour = Color3.fromRGB(255, 251, 238), size = if up then 5 else 2.5 })
	if Pages.Calm() then
		return
	end
	if not bare then
		fx:Burst("impact", at, { colour = place.Colours.accent, size = 4 })
	end
	fx:Wave(at, { size = 6, normal = if up then Vector3.yAxis else -Vector3.yAxis })
end

function Pages.Build(place: Any)
	place.Data.floorPage = make(place, place.Floor, 0)
end

function Pages.Gate(place: Any, at: Vector3)
	turn(place.Data.floorPage, at)
end

function Pages.Burst(place: Any, cframe: CFrame, up: boolean)
	punch(place, place.Data.floorPage, cframe.Position)
	scraps(place, cframe.Position, up)
end

-- ─── The lid ────────────────────────────────────────────────────────────────────

function Pages.Lid(place: Any)
	local page = make(place, place.Top - UNDER, 0.2)
	page.mid = place:Put("comic/pane_mid", CFrame.new(0, page.y, 0), { shadow = false, stay = true })
	place.Data.lidPage = page
	if place.Data.lidAt then
		turn(page, place.Data.lidAt)
	end
	place:Own(function()
		if place.Data.lidPage == page then
			place.Data.lidPage = nil
		end
	end)
end

-- Where the way goes through the lid: seconds on it, and the spot. nil = it never gets there.
function Pages.Crossing(place: Any, way: Any, down: boolean): (number?, Vector3?)
	local from = if down then way:Falling(place.Place + 1) or 0 else way:Crossing(place.Place)
	local till = if down then way:Falling(place.Place) else way:Crossing(place.Place + 1) or way.Climb
	for t = from or 0, till or 0, 1 / 60 do
		local at = (if down then way:Down(t) else way:Up(t)).Position
		if (down and at.Y <= place.Top - UNDER) or (not down and at.Y >= place.Top - UNDER) then
			return t, at
		end
	end
	return nil
end

-- The body may be built after the moments: then the lid asks for the spot itself.
function Pages.LidGate(place: Any, at: Vector3)
	place.Data.lidAt = at
	if place.Data.lidPage then
		turn(place.Data.lidPage, at)
	end
end

function Pages.LidBurst(place: Any, at: Vector3, up: boolean)
	if place.Data.lidPage then
		punch(place, place.Data.lidPage, at)
		scraps(place, at, up, true)
	end
end

return Pages
