--[[
	Calls: the three sleepers at the edge of the picture. Each is a button with its power on it and as many stitches as it still sleeps
	soundly; a tap borrows the power for three seconds, and it sleeps a little less. And the morning: what one has brought along.

	  Calls.build(ctx, rows, tap) -> gui       rows = Live { { id, line, power, calls, busy, helps } }
	  Calls.wake(Hud, fn) -> gui               open my eyes: always allowed, everything found is mine
	  Calls.put(Hud, place, list, build)       puts it there; what takes it away again goes into list
	  Calls.morning(ctx, got)                  got = event Morning
]]

local Calls = {}

local ICONS = {
	bolt = "bolt",
	updraft = "feather",
	copy = "copy",
	comet = "flame",
	bubble = "bubble",
	float = "ring",
	blackhole = "magnet",
	slam = "hammer",
	lasso = "lasso",
	cloud = "cloud",
	bloom = "leaf",
	echo = "twin",
}
local MOST = 8 -- calls of the lightest sleeper

function Calls.build(ctx: any, rows: any, tap: (string) -> ()): any
	local Kit = ctx:Get("Hud").Kit
	local list = {}
	for index = 1, 3 do
		local function row(): any
			return rows()[index]
		end
		list[index] = ctx.UI.Column({
			Name = "Sleeper" .. index,
			LayoutOrder = index,
			Gap = 2,
			Visible = function()
				return row() ~= nil
			end,
			Children = {
				Kit.Button({
					Name = "Call" .. index,
					Icon = function()
						local one = row()
						return one and ICONS[one.power] or "paw"
					end,
					Size = 50,
					Off = function()
						local one = row()
						if one and one.calls < 1 then
							return "It is awake already."
						end
						return if one and not one.helps then "Here that is of no use." else nil
					end,
					Do = function()
						local one = row()
						if one then
							tap(one.id)
						end
					end,
				}),
				Kit.Thread({
					Width = 46,
					Value = function()
						local one = row()
						return if one then one.calls / MOST else 0
					end,
				}),
			},
		})
	end
	return ctx.UI.Row({ Name = "Sleepers", Gap = 6, Children = list })
end

-- A place the hud does not know (yet) shows nothing and breaks nothing.
function Calls.put(Hud: any, id: string, list: { () -> () }, build: () -> any)
	local ok, off = pcall(function()
		return Hud:Put(id, build)
	end)
	if ok and off then
		table.insert(list, off)
	end
end

function Calls.wake(Hud: any, fn: () -> ()): any
	return Hud.Kit.Button({ Name = "Wake", Icon = "home", Size = 46, Do = fn })
end

function Calls.morning(ctx: any, got: any)
	local Stage, UI = ctx.Stage, ctx.UI
	Stage.Sound:Play("size", { body = 0, was = 3 }) -- everything becomes as small as it was
	if got.floors < 1 then
		return
	end
	if got.record then
		Stage.Fx:Confetti()
	end
	UI.Toast({ Text = { "%d floors deep", got.depth }, Icon = if got.week then "star" else "moon" })
	if got.gift then
		UI.Toast({ Text = "Something from the dream came along.", Icon = "gift" })
	end
	if got.wish then
		UI.Toast({ Text = "The wish came true.", Icon = "heart" })
	end
end

return Calls
