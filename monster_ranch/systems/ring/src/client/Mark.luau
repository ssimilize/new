--[[
	Mark: which one is mine. Two of the same kind stood there and nobody knew who was who (night_1). Hers wears a ribbon round its neck
	in a colour of her hero, that of a friend in his, that of a rival in the colour of his flag; a wild one has what the meadow has left
	in its fur: a leaf, a thread, a bubble (Wild:Wear).

		Mark.ribbon(ctx, user | nil, who?) -> Color3           who = a rival of folk: "f_<who>" is the key of his monster
		Mark.wild(ctx, critter, stuff) -> off | nil            off(true) = she shakes it off, and it flies away
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Mark = {}

local PLAIN = Color3.fromRGB(255, 95, 143)
local GOLD = { 0.1, 0.17 } -- of the circle of colours: gold is Big and nothing else

local function colour(value: any): Color3?
	local made = if typeof(value) == "Color3"
		then value
		elseif type(value) == "number" then Color3.fromRGB(
			value // 65536,
			value // 256 % 256,
			value % 256
		)
		else nil
	if not made then
		return nil
	end
	local h, s = made:ToHSV()
	return if s > 0.25 and not (h > GOLD[1] and h < GOLD[2]) then made else nil
end

function Mark.ribbon(ctx: any, user: number?, who: string?): Color3
	if who then
		local folk = ReplicatedStorage.Systems:FindFirstChild("Folk")
		local looks = folk and folk:FindFirstChild("Looks")
		local row = looks and (require(looks) :: any)[who]
		return row and colour(row.flag) or PLAIN
	end
	local Studio = ctx:Get("HeroStudio")
	local look = Studio and Studio.Look and Studio:Look(user)
	local colours = look and look.colours or {}
	return colour(colours.accent) or colour(colours.main) or colour(colours.second) or PLAIN
end

function Mark.wild(ctx: any, critter: any, stuff: string?): any
	local Wild = ctx:Get("Wild")
	return if Wild and Wild.Wear then Wild:Wear(critter, stuff) else nil
end

return Mark
