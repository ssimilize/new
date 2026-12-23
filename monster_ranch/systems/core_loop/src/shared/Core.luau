--!strict
--[[
	Core: the idle/earn loop as pure logic (no Roblox globals, no requires), so the same module runs
	in Roblox and in Lune specs. Every number comes from the content table passed in
	(content/Upgrades.luau); state is a plain table the caller owns.
]]

export type Upgrade = {
	id: string,
	name: string,
	rate: number,
	baseCost: number,
	growth: number,
	maxLevel: number?,
}
export type Content = {
	baseRate: number,
	softCap: { at: number, power: number },
	upgrades: { Upgrade },
}
export type State = { coins: number, earned: number, levels: { [string]: number } }

local Core = {}

function Core.newState(): State
	return { coins = 0, earned = 0, levels = {} }
end

function Core.find(content: Content, id: string): Upgrade?
	for _, up in content.upgrades do
		if up.id == id then
			return up
		end
	end
	return nil
end

-- Coins per second before the soft cap.
function Core.rawRate(content: Content, levels: { [string]: number }): number
	local rate = content.baseRate
	for _, up in content.upgrades do
		rate += up.rate * (levels[up.id] or 0)
	end
	return rate
end

-- Coins per second after the soft cap: linear up to softCap.at, then at * (raw / at)^power.
function Core.rate(content: Content, levels: { [string]: number }): number
	local raw = Core.rawRate(content, levels)
	local cap = content.softCap
	if raw <= cap.at then
		return raw
	end
	return cap.at * (raw / cap.at) ^ cap.power
end

-- Price of the next level when the upgrade is at `level`.
function Core.cost(up: Upgrade, level: number): number
	return math.floor(up.baseCost * up.growth ^ level)
end

-- buy(state, content, id): true, or false and a reason (unknown, maxed, poor).
function Core.buy(state: State, content: Content, id: string): (boolean, string?)
	local up = Core.find(content, id)
	if up == nil then
		return false, "unknown"
	end
	local level = state.levels[id] or 0
	if up.maxLevel and level >= up.maxLevel then
		return false, "maxed"
	end
	local price = Core.cost(up, level)
	if state.coins < price then
		return false, "poor"
	end
	state.coins -= price
	state.levels[id] = level + 1
	return true, nil
end

-- tick(state, content, dt): earn for dt seconds; returns the coins earned.
function Core.tick(state: State, content: Content, dt: number): number
	local gain = Core.rate(content, state.levels) * math.max(dt, 0)
	state.coins += gain
	state.earned += gain
	return gain
end

-- validate(content): true, or false and the first problem found.
function Core.validate(content: Content): (boolean, string?)
	if content.baseRate < 0 or content.softCap.at <= 0 or content.softCap.power <= 0 then
		return false, "baseRate, softCap.at and softCap.power must be positive"
	end
	local seen: { [string]: boolean } = {}
	for i, up in content.upgrades do
		if type(up.id) ~= "string" or seen[up.id] then
			return false, string.format("upgrade %d: missing or duplicate id", i)
		end
		seen[up.id] = true
		if up.baseCost <= 0 or up.growth < 1 or up.rate <= 0 then
			return false, string.format("upgrade %s: baseCost and rate must be > 0, growth >= 1", up.id)
		end
	end
	return true, nil
end

return Core
