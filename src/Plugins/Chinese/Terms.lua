local json = require("dkjson")
local search = require("Plugins.Chinese.Search")
local clientText = require("Plugins.Chinese.ClientText")
local planningNames = require("Plugins.Chinese.PlanningNames")
local terms = {}
local skillWeapons = { ["Energy Blade One Handed"] = "能量之刃（单手）", ["Energy Blade Two Handed"] = "能量之刃（双手）" }
local forward, reverse, reviewed, reviewedDisplay, bases, baseNames, uniqueNames, affixes
local supplementary, supplementaryReverse, legacyReverse, itemDisplay, modTerms
local keystones, keystoneMods, globalSpirit
local modIndex = {}
local number = "%d+%.?%d*"
local range = "%-?%(%-?" .. number .. "%-%-?" .. number .. "%)"
local field = "{(%d+)}"
local aliases = { ["最大生命"] = "生命上限", ["最大魔力"] = "魔力上限", ["增加"] = "提高" }
-- Variant clipboard spellings checked against the PoE2 stat identity and parser.
local clipboardForms = {
	{ "物品稀有度提高 {0}%", "{0}% increased Rarity of Items found" },
	{ "受到伤害的{0}%吸纳为生命、魔力和能量护盾", "{0}% of Damage taken Recouped as Life, Mana and Energy Shield" },
	{ "附加 {0} - {1} 冰霜伤害", "Adds {0} to {1} Cold Damage" },
	{ "+{0}% 的溢出几率发射一个额外投射物", "+{0}% Surpassing chance to fire an additional Projectile" },
	{ "配置 渴求力量", "Allocates Lust for Power" },
	{ "偷取的溢出生命回复效果作用于能量护盾", "Excess Life Recovery from Leech is applied to Energy Shield" },
	{ "陷入冻结时自动使用", "Used when you become Frozen" },
	{ "使用时开始能量护盾充能", "Energy Shield Recharge starts on use" },
	{ "烈士意志", "Unwavering Stance" },
	{ "效果期间不具有固有的怒火损失", "No Inherent loss of Rage during effect" },
	{ "榴弹技能发射 1 个额外投射物", "Grenade Skills Fire an additional Projectile" },
	{ "暴击球数量上限 {0}", "+{0} to Maximum Power Charges" },
	{ "每个暴击球使所有元素抗性 {0}%", "+{0}% to all Elemental Resistances per Power Charge" },
	{ "获得技能: 等级 {0} 力量抽取", "Grants Skill: Level {0} Power Siphon" },
	{ "获得技能: 力量巅峰", "Grants Skill: Pinnacle of Power" },
	{ "获得技能: 招架", "Grants Skill: Parry" },
	{ "获得技能: 架盾", "Grants Skill: Raise Shield" },
	{ "获得技能: 破片陷阱", "Grants Skill: Shrapnel Trap" },
	{ "获得技能: 等级 {0} 释放毒素", "Grants Skill: Level {0} Release Toxins" },
	{ "获得技能: 等级 {0} 能量连接", "Grants Skill: Level {0} Conduit" },
	{ "你最多可装备 2 枚普洛斯彼罗的硬币", "You can equip up to 2 Prospero's Coins" },
	{ "你的其他 物品稀有度词缀均不生效", "Your other Modifiers to Rarity of Items found do not apply" },
	{ "召唤生物伤害提高 {0}%", "Minions deal {0}% increased Damage" },
	{ "图腾放置速度提高 {0}%", "{0}% increased Totem Placement speed" },
	{ "每秒回复 {0}% 生命", "Regenerate {0}% of maximum Life per second" },
	{ "非吟唱技能消耗 -{0} 魔力", "Non-Channelling Skills Cost -{0} Mana" },
	{ "投射物分叉时有 {0}% 的几率发射一枚额外投射物", "Projectiles have {0}% chance for an additional Projectile when Forking" },
	{ "粉碎护甲，相当于造成物理伤害的 {0}%", "Break Armour equal to {0}% of Physical Damage dealt" },
	{ "召唤生物每秒再生 {0}% 生命", "Minions Regenerate {0}% of maximum Life per second" },
	{ "触发技能有 {0}% 的几率返还消耗能量的一半", "{0}% chance for Trigger skills to refund half of Energy Spent" },
	{ "击杀时有 {0}% 的几率获得一个狂怒球", "{0}% chance to gain a Frenzy Charge on kill" },
	{ "无法造成物理伤害", "Deal no Physical Damage" },
	{ "击中被冰缓敌人时造成的伤害提高 {0}%", "{0}% increased Damage with Hits against Chilled Enemies" },
	{ "无法施加元素异常状态", "Cannot inflict Elemental Ailments" },
	{ "咒符每秒获得 1 点充能", "Charms gain 1 charge per Second" },
	{ "召唤生物伤害降低 {0}%", "Minions deal {0}% reduced Damage" },
	{ "附加 {0} - {1} 火焰伤害", "Adds {0} to {1} Fire Damage" },
	{ "附加 {0} - {1} 闪电伤害", "Adds {0} to {1} Lightning Damage" },
	{ "附加 {0} - {1} 混沌伤害", "Adds {0} to {1} Chaos Damage" },
	{ "附加 {0} - {1} 物理伤害", "Adds {0} to {1} Physical Damage" },
	{ "护甲、闪避和能量护盾提高 {0}%", "{0}% increased Armour, Evasion and Energy Shield" },
	{ "+{0} 全部属性", "+{0} to all Attributes" },
	{ "精魂提高 {0}%", "{0}% increased Spirit" },
	{ "精魂降低 {0}%", "{0}% reduced Spirit" },
	{ "物理伤害造成定身", "Physical Damage is Pinning" },
	{ "残片收集距离延长 {0}%", "Remnants can be collected from {0}% further away" },
	{ "收集残片时恢复 {0}% 魔力上限", "Recover {0}% of Maximum Mana when you collect a Remnant" },
	{ "有 {0}% 的几率额外生成一个残片", "{0}% chance to create an additional Remnant" },
	{ "有 {0} 个咒符栏位", "Has {0} Charm Slot" },
	{ "具有 {0} 个咒符位", "Has {0} Charm Slots" },
}

local function surface(text)
	return text:gsub("％", "%%"):gsub("＋", "+"):gsub("－", "-"):gsub("−", "-")
		:gsub("（", "("):gsub("）", ")"):gsub("，", ","):gsub("　", " "):gsub("：", ":")
end

local function compact(text)
	return surface(text):lower():gsub("%s+", "")
end

local function escape(text)
	return (text:gsub("([%%%^%$%(%)%.%[%]%*%+%-%?])", "%%%1"))
end

local function lookupKey(text)
	return (text:gsub(number, "#"):gsub("[%+%-]#", "#"))
end

local function index(map, source, target)
	local normalized = compact(source)
	local key = lookupKey((normalized:gsub(field, "#")))
	local captureIds, pattern, previous = {}, {}, 1
	for first, id, last in normalized:gmatch("()" .. field .. "()") do
		local literal = normalized:sub(previous, first - 1)
		if literal:sub(-1) == "+" then
			pattern[#pattern + 1] = escape(literal:sub(1, -2)) .. "%+?"
		else
			pattern[#pattern + 1] = escape(literal)
		end
		pattern[#pattern + 1] = "([()%d%.%-]+)"
		captureIds[#captureIds + 1] = id
		previous = last
	end
	pattern[#pattern + 1] = escape(normalized:sub(previous))
	map[key] = map[key] or {}
	map[key][#map[key] + 1] = { "^" .. table.concat(pattern) .. "$", captureIds, target }
end

local function load()
	if forward then return end
	local file = assert(io.open("Plugins/Chinese/Data/poe2-zh-CN.json", "rb"))
	local data = assert(json.decode(file:read("*a")))
	file:close()
	assert(data.schema == 1, "Unsupported PoE2 translation data")
	forward, reverse, reviewed, reviewedDisplay, bases, baseNames, uniqueNames = {}, {}, {}, {}, {}, {}, {}
	for _, row in ipairs(data.terms) do
		index(forward, row[1], row[2])
		index(reverse, row[2], row[1])
	end
	supplementary, supplementaryReverse = {}, {}
	for _, row in ipairs(data.extra_terms or {}) do
		index(supplementary, row[1], row[2])
		index(supplementaryReverse, row[2], row[1])
	end
	legacyReverse = {}
	for _, row in ipairs(data.legacy_imports or {}) do
		index(legacyReverse, row[1], row[2])
	end
	itemDisplay = {}
	for _, row in ipairs(data.item_display or {}) do
		index(itemDisplay, row[1], row[2])
	end
	modTerms = data.mod_terms or {}
	keystones, keystoneMods = data.keystones or {}, data.keystone_mods or {}
	globalSpirit = {}
	for _, row in ipairs(data.global_spirit_terms or {}) do
		index(globalSpirit, row[1], row[2])
	end
	for _, row in ipairs(data.bases) do
		local en, cn = row[1], row[2]
		if bases[cn] == nil then bases[cn] = en elseif bases[cn] ~= en then bases[cn] = false end
		if baseNames[en] == nil then baseNames[en] = cn elseif baseNames[en] ~= cn then baseNames[en] = false end
	end
	for _, row in ipairs(data.legacy_bases or {}) do
		if bases[row[1]] == nil then bases[row[1]] = row[2] end
	end
	for _, row in ipairs(data.uniques or {}) do
		if uniqueNames[row[2]] == nil then uniqueNames[row[2]] = row[1]
		elseif uniqueNames[row[2]] ~= row[1] then uniqueNames[row[2]] = false end
		baseNames[row[1]] = row[2]
	end
	for en, cn in pairs(planningNames.uniqueItems()) do
		if uniqueNames[cn] == nil then uniqueNames[cn] = en
		elseif uniqueNames[cn] ~= en then uniqueNames[cn] = false end
		baseNames[en] = cn
	end
	for cn, en in pairs(clientText.uniqueNames) do
		if uniqueNames[cn] == nil then uniqueNames[cn] = en end
		if not baseNames[en] then baseNames[en] = cn end
	end
	for _, row in ipairs(data.legacy_unique_imports or {}) do
		if uniqueNames[row[1]] == nil then uniqueNames[row[1]] = row[2] end
	end
	for _, row in ipairs(clipboardForms) do
		index(reviewed, row[1], row[2])
		index(reviewedDisplay, row[2], row[1])
	end
	affixes = data.affixes
end

local function convert(text, source)
	local normalized = compact(text)
	local key = lookupKey((normalized:gsub(range, "#")))
	local result
	for _, pair in ipairs(source[key] or {}) do
		local found = { normalized:match(pair[1]) }
		if found[1] then
			local values, valid = {}, true
			for i, id in ipairs(pair[2]) do
				local value = found[i]
				if not value or not (value:match("^%-?" .. number .. "$")
					or value:match("^" .. range .. "$"))
					or values[id] and values[id] ~= value then
					valid = false
					break
				end
				values[id] = value
			end
			if valid then
				local candidate = pair[3]:gsub(field, values):gsub("%+%-", "-")
				if result and compact(result) ~= compact(candidate) then return nil end
				result = candidate
			end
		end
	end
	return result
end

local function scoped(id)
	if not id or not modTerms[id] then return nil end
	if not modIndex[id] then
		modIndex[id] = {}
		for _, pair in ipairs(modTerms[id]) do index(modIndex[id], pair[1], pair[2]) end
	end
	return modIndex[id]
end

function terms.stat(text, id)
	if type(text) ~= "string" then return text end
	local allocated = text:match("^Allocates (.+)$")
	if allocated then return "配置 " .. planningNames.passiveLabel(allocated) end
	load()
	if keystoneMods[id] then
		local index = text:match("^(%d+)$")
		if index and keystones[tonumber(index)] then return keystones[tonumber(index)] end
		local first, last = text:match("^%((%d+)%-(%d+)%)$")
		if first and keystones[tonumber(first)] and keystones[tonumber(last)] then
			return "随机基石天赋（编号 " .. first .. "–" .. last .. "）"
		end
	end
	local source = scoped(id)
	local shown = (source and convert(text, source)) or convert(text, itemDisplay) or convert(text, forward)
		or convert(text, supplementary) or convert(text, reviewedDisplay) or text
	if shown ~= text and text:find("^DNT%-UNUSED") then
		return (shown:gsub("^DNT%-UNUSED%s*", "（未使用）"))
	end
	return shown
end

function terms.passiveStat(text)
	local exact = planningNames.passiveLine(text)
	if exact ~= text then return exact end
	return terms.stat(text)
end

function terms.runeOrigin(name)
	for label, id in pairs(clientText.runeOrigin) do
		if name == id then return label end
	end
	return name
end

function terms.coloredStat(text)
	if not text then return nil end
	local prefix, line = text:match("^(%^x%x%x%x%x%x%x)(.*)$")
	if not prefix then prefix, line = text:match("^(%^%d)(.*)$") end
	line = line or text
	local suffix = main and main.notSupportedTooltipText
	if suffix and suffix ~= "" and line:sub(-#suffix) == suffix then
		line = line:sub(1, -#suffix - 1)
	else
		suffix = ""
	end
	local bonded = line:match("^Bonded:%s*(.+)$")
	local shown = bonded and ("连结：" .. terms.stat(bonded)) or terms.stat(line)
	return (prefix or "") .. shown .. suffix
end

function terms.englishStat(text)
	load()
	return convert(text, reviewed) or convert(text, reverse) or convert(text, supplementaryReverse)
		or convert(text, legacyReverse)
end

function terms.baseName(text)
	load()
	return baseNames[text] or skillWeapons[text] or text
end

-- The rare item library uses generated English template titles. Do not
-- interpret a player's custom rare title as a template in equipped slots.
local types = {
	Helmet = "头盔", Gloves = "手套", Boots = "鞋子", Chest = "胸甲", Shield = "盾牌",
	Amulet = "项链", Ring = "戒指", Belt = "腰带", Jewel = "珠宝", Quiver = "箭袋",
	Bow = "弓", Crossbow = "战弩", Spear = "长矛", Sceptre = "权杖", Wand = "法杖",
	Staff = "长杖", Talisman = "护符", ["1H Mace"] = "单手锤", ["2H Mace"] = "双手锤",
}
local traits = {
	["Armour/Evasion"] = "护甲／闪避", ["Armour/Energy Shield"] = "护甲／能量护盾",
	["Evasion/Energy Shield"] = "闪避／能量护盾", Armour = "护甲", Evasion = "闪避",
	["Energy Shield"] = "能量护盾", ["Movement Speed"] = "移速", Spirit = "精魂",
	Strength = "力量", Dexterity = "敏捷", Intelligence = "智慧", Attribute = "属性",
	Mana = "魔力", Resistance = "抗性", ["Chaos Resistance"] = "混沌抗性", Poison = "中毒",
	Critical = "暴击", Minion = "召唤生物", Discipline = "纪律", Malice = "恶意",
	["Purity Aura"] = "净化光环", Physical = "物理", Elemental = "元素", Lightning = "闪电",
	Cold = "冰霜", Fire = "火焰", Chaos = "混沌", Radius = "范围",
}
function terms.templateName(text)
	if not text then return nil end
	local bonus, title = text:match("^(%+%d+ )(.+)$")
	title = title or text
	if types[title] then return (bonus or "") .. types[title] end
	if title == "Energy Shield" then return (bonus or "") .. "能量护盾" end
	local trait, kind = title:match("^(.-) (%dH Mace)$")
	if not kind then trait, kind = title:match("^(.+) (%a+)$") end
	if traits[trait] and types[kind] then return (bonus or "") .. traits[trait] .. types[kind] end
	return terms.baseName(text)
end

-- Magic equipment titles are generated. Resolve affixes by their mod ID
-- within the item's own pool, leaving ambiguous and custom text intact.
local affixPools = setmetatable({}, { __mode = "k" })
local function magicAffix(item, text, kind)
	if text == "" then return "" end
	local pool = item.affixes
	if not pool then return nil end
	local byName = affixPools[pool]
	if not byName then
		byName = {}
		for id, mod in pairs(pool) do
			if mod.affix and affixes[id] then
				local matches = byName[mod.affix] or {}
				matches[id] = mod
				byName[mod.affix] = matches
			end
		end
		affixPools[pool] = byName
	end
	local label
	for id, mod in pairs(byName[text] or {}) do
		if mod.type == kind and (not mod.weightKey or (item.GetModSpawnWeight and item:GetModSpawnWeight(mod) > 0)) then
			if label and label ~= affixes[id] then return nil end
			label = affixes[id]
		end
	end
	return label
end

function terms.itemName(item)
	if not item.baseName then return item.name or item.title or "未知装备" end
	local base = item.baseName:gsub(" %(.+%)", "")
	local translated = terms.baseName(base)
	if item.title and item.title ~= "" then
		local title = (item.rarity == "UNIQUE" or item.rarity == "RELIC") and terms.baseName(item.title) or item.title
		return title == translated and title or title .. "，" .. translated
	end
	local name = item.name or base
	local start, finish = name:find(base, 1, true)
	if not start then return terms.baseName(name) end
	if item.rarity == "MAGIC" and translated ~= base then
		local prefix = magicAffix(item, name:sub(1, start - 1):gsub("%s+$", ""), "Prefix")
		local suffix = magicAffix(item, name:sub(finish + 1):gsub("^%s+", ""), "Suffix")
		if prefix and suffix then return prefix .. suffix .. translated end
	end
	return name:sub(1, start - 1) .. translated .. name:sub(finish + 1)
end

function terms.englishBase(text, partial)
	load()
	if bases[text] or not partial then return bases[text] or nil end
	local best, size, ambiguous = nil, 0, false
	for name, english in pairs(bases) do
		if english and #name >= size and text:find(name, 1, true) then
			if #name > size then
				best, size, ambiguous = english, #name, false
			elseif english ~= best then
				ambiguous = true
			end
		end
	end
	return not ambiguous and best or nil
end

function terms.englishUnique(text)
	load()
	return uniqueNames[text] or nil
end

function terms.affix(id, text)
	load()
	return affixes[id] or text
end

function terms.lines(lines, id)
	-- A single modifier can contain several independently wrapped client descriptions.
	local result, first = {}, 1
	while first <= #lines do
		local last = #lines
		local native, shown
		repeat
			native = table.concat(lines, "\n", first, last)
			shown = terms.stat(native, id)
			if shown ~= native or last == first then break end
			last = last - 1
		until false
		if shown == native and lines.localMod == false then
			shown = convert(native, globalSpirit) or native
		end
		result[#result + 1] = shown:gsub("\n", " / ")
		first = last + 1
	end
	return table.concat(result, " / ")
end

function terms.matches(query, ...)
	if not search.isChinese(query) then return false end
	for term, replacement in pairs(aliases) do query = query:gsub(term, replacement) end
	for i = 1, select("#", ...) do
		local text = select(i, ...)
		if type(text) == "string" and (search.matches(query, text) or search.matches(query, terms.stat(StripEscapes(text)))) then
			return true
		end
	end
	return false
end

terms.isChinese = search.isChinese
terms.surface = surface
return terms
