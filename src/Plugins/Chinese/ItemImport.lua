local terms = require("Plugins.Chinese.Terms")
local clientText = require("Plugins.Chinese.ClientText")
local planningNames = require("Plugins.Chinese.PlanningNames")
local importer = {}
local rarity = { ["普通"] = "Normal", ["魔法"] = "Magic", ["稀有"] = "Rare", ["传奇"] = "Unique", ["暗金"] = "Unique" }
local labels = {
	["物品等级"] = "Item Level", ["品质"] = "Quality", ["插槽"] = "Sockets", ["等级"] = "Level",
	["力量"] = "Str", ["敏捷"] = "Dex", ["智慧"] = "Int", ["智力"] = "Int", ["护甲"] = "Armour",
	["闪避值"] = "Evasion Rating", ["能量护盾"] = "Energy Shield", ["精魂"] = "Spirit",
	["暴击率"] = "Critical Hit Chance", ["攻击暴击率"] = "Critical Hit Chance",
	["每秒攻击次数"] = "Attacks per Second", ["物理伤害"] = "Physical Damage", ["元素伤害"] = "Elemental Damage",
	["混沌伤害"] = "Chaos Damage", ["格挡率"] = "Chance to Block", ["格挡几率"] = "Chance to Block",
	["冰霜伤害"] = "Cold Damage", ["火焰伤害"] = "Fire Damage", ["闪电伤害"] = "Lightning Damage",
	["装填时间"] = "Reload Time",
}
local states = {
	["需求:"] = "Requirements:", ["需求"] = "Requirements:", ["已腐化"] = "Corrupted", ["被腐化"] = "Corrupted",
	["未鉴定"] = "Unidentified", ["已镜像"] = "Mirrored", ["已分割"] = "Split", ["已神圣化"] = "Sanctified",
	["不可改变"] = "Unmodifiable",
}

local function trim(text)
	return text:match("^%s*(.-)%s*$")
end

function importer.sanitise(raw)
	if not raw:find("\nFlavour: ", 1, true) then return sanitiseText(raw) end
	return (raw:gsub("[^\r\n]+", function(line)
		if line:sub(1, 9) == "Flavour: " and clientText.flavour[line:sub(10)] then return line end
		return sanitiseText(line)
	end))
end

local function header(text)
	local label, value = text:match("^([^:]+):%s*(.-)$")
	return label and label:gsub("%s+", ""), value
end

local function metadata(text, label, value)
	if states[text] then return states[text] end
	if labels[label] then
		return labels[label] .. ": " .. value:gsub("%s+%(已强化%)", " (augmented)")
	end
	if label == "需求" and value ~= "" then
		local result = {}
		for part in value:gsub("%s*%(augmented%)", ""):gmatch("[^,]+") do
			local name, amount = trim(part):match("^(.-)%s*(%d+)$")
			if not name or name == "" then amount, name = trim(part):match("^(%d+)%s*(.-)$") end
			local key = labels[name]
			if not key or not amount then return end
			result[#result + 1] = key == "Level" and ("Level " .. amount) or (amount .. " " .. key)
		end
		return "Requires: " .. table.concat(result, ", ")
	end
end

local function usageNote(text, charges)
	local recovered = text:match("^[%d.]+ 秒内回复 [%d.]+ (.+)$")
	return charges and (text:match("^持续 [%d.]+ 秒$")
		or recovered == "生命" or recovered == "魔力"
		or text:match("^每次使用会从 %d+ 充能次数中消耗 %d+ 次$")
		or text:match("^目前有 %d+ 充能次数$")
		or text:find("满足条件时自动使用。只有装备于腰带上时才会充能。", 1, true) == 1
		or text:find("点击右键以喝下药剂。", 1, true) == 1)
end

local function highlight(text)
	if text:find("强化", 1, true) or text:find("附魔", 1, true) then return "{ Enhancement }" end
	local flags = {}
	for _, pair in ipairs({
		{ "基底属性", "Implicit" }, { "破裂", "Fractured" }, { "亵渎", "Desecrated" },
		{ "前缀", "Prefix" }, { "后缀", "Suffix" }, { "符文", "Rune" },
	}) do
		if text:find(pair[1], 1, true) then flags[#flags + 1] = pair[2] end
	end
	return "{ " .. table.concat(flags, " ") .. " Modifier }"
end

function importer.convert(raw)
	local rows, converted, unknown = {}, {}, setmetatable({}, { __jsontype = "array" })
	local rarityIndex, itemRarity, charges
	for line in raw:gsub("^\239\187\191", ""):gmatch("[^\r\n]+") do
		line = trim(terms.surface(line)):gsub("^##%s+", "")
		if line:match("^%-%-%-+$") then line = "--------" end
		if line ~= "你无法使用这项装备, 它的数值将被忽略" then rows[#rows + 1] = line end
		local label, value = header(line)
		if #rows == 1 and label == "物品类别" then charges = value:find("药剂", 1, true) or value == "咒符" end
		if #rows <= 2 and label == "稀有度" then rarityIndex, itemRarity = #rows, rarity[value] end
	end
	if not rarityIndex or not itemRarity then return raw end
	local firstName = rarityIndex + 1
	while rows[firstName] == "--------" do firstName = firstName + 1 end
	local baseIndex = (itemRarity == "Rare" or itemRarity == "Unique") and firstName + 1 or firstName
	if rows[baseIndex] == "--------" or not rows[baseIndex] then baseIndex = firstName end
	for i = rarityIndex, #rows do
		local line = rows[i]
		local label, value = header(line)
		local output
		if i == rarityIndex then
			output = "Rarity: " .. itemRarity
		elseif i < firstName then
			-- Some copied items have a separator before the actual name.
		elseif i == baseIndex then
			output = terms.englishBase(line, itemRarity == "Magic") or line
		elseif i == firstName and itemRarity == "Unique" then
			output = terms.englishUnique(line) or line
		elseif i < baseIndex or line == "--------" then
			output = line
		elseif line:match("^{.*}$") then
			output = highlight(line)
		elseif itemRarity == "Unique" and (clientText.flavour[line] or planningNames.isFlavour(line)) then
			output = "Flavour: " .. line
		elseif label == "出售获得通货" or line == "引路石掉落" or usageNote(line:gsub("%s*%(augmented%)", ""), charges) then
			-- Clipboard-only notes do not contribute a modifier.
		else
			output = metadata(line, label, value)
			if not output then
				local body, mark = line:match("^(.-)(%s+%([a-z]+%))$")
				body = (body or line):gsub("%s+—%s*数值不可调整$", "")
					:gsub("(%d)%s*%([+-]?%d+%.?%d*%s*%-%s*[+-]?%d+%.?%d*%)", "%1")
				local english = terms.englishStat(body)
				local source = mark == " (rune)" and clientText.runeOrigin[body]
				output = source and ("Rune Origin: " .. source) or english and english .. (mark or "") or line
				if not english and not source and terms.isChinese(body) then unknown[#unknown + 1] = line end
			end
		end
		if output then converted[#converted + 1] = output end
	end
	return table.concat(converted, "\n"), unknown
end

return importer
