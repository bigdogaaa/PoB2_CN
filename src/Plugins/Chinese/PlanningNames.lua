local json = require("dkjson")
local search = require("Plugins.Chinese.Search")
local reviewed = require("Plugins.Chinese.ReviewedNames")
local names = {}
local data
local flavourLines
local areaAliases
local minions
local passiveLabels

local function load()
	if not data then
		local file = assert(io.open("Plugins/Chinese/Data/planning-names.json", "rb"))
		data = assert(json.decode(file:read("*a")))
		file:close()
	end
	return data
end

-- A selected variant can keep its parent node ID. Anointments also use
-- text without an ID. Only use a name if it has one unambiguous translation.
function names.passiveLabel(english)
	if not passiveLabels then
		passiveLabels = {}
		for _, entries in ipairs({load().passives, load().passives_1_0 or {}}) do
			for _, entry in pairs(entries) do
				local previous = passiveLabels[entry[1]]
				if previous == nil then
					passiveLabels[entry[1]] = entry[2]
				elseif previous ~= entry[2] then
					passiveLabels[entry[1]] = false
				end
			end
		end
	end
	return passiveLabels[english] or english
end

function names.passive(node)
	local english = node.dn or node.name
	local entry = load().passives[tostring(node.id)]
	if entry and entry[1] == english then return entry[2] end
	local newer = (load().passives_1_0 or {})[tostring(node.id)]
	if newer and newer[1] == english then return newer[2] end
	return names.passiveLabel(english)
end

function names.gem(gemId, gem)
	return load().gems[gemId] or load().gems[gem.gameId] or reviewed.gems[gemId] or gem.name
end

function names.gemMatches(query, gemId, gem)
	return search.matches(query, names.gem(gemId, gem))
end

function names.gemLabel(text)
	return (load().gem_labels or {})[text] or reviewed.gemLabels[text] or text
end

function names.minion(id, fallback)
	if not minions then
		local file = assert(io.open("Plugins/Chinese/Data/spectres.json", "rb"))
		minions = assert(json.decode(file:read("*a")))
		file:close()
	end
	local monster = minions.ids[id]
	if monster and monster[1] == fallback then return monster[2] end
	return minions.names[fallback] or fallback
end

function names.skillLabel(text)
	if text == "<No active skills>" then return "<无主动技能>" end
	local kind, monster = text:match("^(%a+):%s*(.+)$")
	if kind == "Spectre" then return "灵体：" .. names.minion(nil, monster) end
	if kind == "Companion" then return "伙伴：" .. names.minion(nil, monster) end
	local single = names.gemLabel(text)
	if single ~= text or not text:find(", ", 1, true) then return single end
	-- Generated skill groups and the active buffs in Calcs are comma-separated.
	-- Only translate a list if every entry resolves to a known skill.
	local result = {}
	for entry in (text .. ", "):gmatch("(.-), ") do
		local name = names.gemLabel(entry)
		if name == entry then return text end
		result[#result + 1] = name
	end
	return table.concat(result, "、")
end

function names.area(text)
	local areas = load().areas or {}
	if areas[text] then return areas[text] end
	local function key(name)
		return name:lower():gsub("^the%s+", "")
	end
	if not areaAliases then
		areaAliases = {}
		for english, chinese in pairs(areas) do
			local id = key(english)
			if areaAliases[id] == nil then areaAliases[id] = chinese
			elseif areaAliases[id] ~= chinese then areaAliases[id] = false end
		end
	end
	return areaAliases[key(text)] or text
end

function names.description(text)
	return (load().skill_descriptions or {})[text] or text
end

function names.passiveLine(text)
	return (load().passive_lines_1_0 or {})[text] or text
end

function names.uniqueItems()
	return load().uniques or {}
end

function names.flavour(id)
	local text = (load().flavour or {})[id]
	if not text then return nil end
	local lines = {}
	for line in text:gmatch("[^\r\n]+") do lines[#lines + 1] = line end
	return lines
end

function names.isFlavour(text)
	if not flavourLines then
		flavourLines = {}
		for _, value in pairs(load().flavour or {}) do
			for line in value:gmatch("[^\r\n]+") do
				flavourLines[line:gsub("，", ","):gsub("：", ":"):gsub("^%s*(.-)%s*$", "%1")] = true
			end
		end
	end
	return flavourLines[text] or false
end

function names.character(name)
	return load().classes[name] or name
end

-- New 1.0 entries from the Simplified Chinese client Ascendancy table.
local newAscendancies = {
	["Master at Arms"] = "武器大师", Knight = "骑士", Assassin = "刺客", Infiltrator = "潜行者",
}
function names.ascendancy(name)
	return load().ascendancies[name] or newAscendancies[name] or (name == "None" and "未升华") or name
end

return names
