local json = require("dkjson")
local tree = require("Plugins.BuildPlanner.Tree")
local terms = require("Plugins.Chinese.Terms")
local names = require("Plugins.Chinese.PlanningNames")
local tools = {}
local arrayType = { __jsontype = "array" }
local statFields = { "Life", "EnergyShield", "Mana", "Spirit", "TotalDPS", "CombinedDPS", "FullDPS",
	"TotalDotDPS", "PoisonDPS", "IgniteDPS", "BleedDPS", "Speed", "CritChance", "HitChance", "TotalEHP",
	"PhysicalMaximumHitTaken", "FireMaximumHitTaken", "ColdMaximumHitTaken", "LightningMaximumHitTaken",
	"ChaosMaximumHitTaken", "BlockChance", "SpellBlockChance", "Armour", "Evasion", "ManaRegen", "MovementSpeedMod",
	"LifeLeechRateTotal", "EnergyShieldLeechRateTotal", "LifeLeechAmountPerHit", "EnergyShieldLeechAmountPerHit",
	"EnergyShieldRechargeDelay", "EnergyShieldRechargeDelayOnCharmUse",
	"FreezeAvoidChance", "LifeRecoup", "RagePerEnemyHitTaken", "InherentRageLoss", "EffectiveLootRarityMod" }
local statAliases = {
	LifeLeechRate = "LifeLeechRateTotal",
	EnergyShieldLeechRate = "EnergyShieldLeechRateTotal",
	LifeLeechPerHit = "LifeLeechAmountPerHit",
	EnergyShieldLeechPerHit = "EnergyShieldLeechAmountPerHit",
}

local function statSummary(out)
	local stats = {}
	for _, field in ipairs(statFields) do
		local value = out[field]
		if type(value) == "number" and value == value and math.abs(value) < math.huge then stats[field] = value end
	end
	for alias, field in pairs(statAliases) do
		if stats[field] ~= nil then stats[alias] = stats[field] end
	end
	return stats
end

local function export()
	return assert(build:SaveDB("MCP"), "Could not serialize the build")
end

local function restore(xml, name)
	loadBuildFromXML(xml, name)
	assert(build.calcsTab and build.calcsTab.mainOutput and not __mainObject__.promptMsg, "Could not load the PoE2 build.")
end

local function edit(operation, preview)
	local before, name = export(), build.buildName
	local ok, value = pcall(operation)
	if preview or not ok then restore(before, name) end
	if not ok then error(value, 0) end
	return value
end

function tools.calculate_build(args)
	local function calculate()
		if args.weapon_set then
			assert(args.weapon_set >= 1 and args.weapon_set <= 3, "Weapon set must be 1, 2, or 3.")
			build.itemsTab.activeItemSet.weaponSet = args.weapon_set
		end
		if args.enemy_type then
			build.configTab.input.enemyIsBoss = args.enemy_type
			build.configTab:BuildModList()
		end
		if args.weapon_set or args.enemy_type then
			wipeGlobalCache()
			build.calcsTab:BuildOutput()
		end
		local env, out = build.calcsTab.mainEnv, build.calcsTab.mainOutput
		local skill = env.player.mainSkill
		local rows = setmetatable({}, { __jsontype = "array" })
		for _, row in ipairs(out.SkillDPS or {}) do
			if row.dps and row.dps == row.dps and math.abs(row.dps) < math.huge then
				rows[#rows + 1] = { name = row.name, count = row.count, dps = row.dps, part = row.skillPart }
			end
		end
		return { game = "poe2", name = build.buildName, level = build.characterLevel,
			main_skill = skill and skill.activeEffect and skill.activeEffect.grantedEffect.name,
			weapon_set = env.weaponSet, requested_weapon_set = args.weapon_set,
			enemy_level = env.enemyLevel or build.configTab.enemyLevel,
			enemy_type = build.configTab.input.enemyIsBoss or "None", stats = statSummary(out), full_dps_skills = rows,
			tree_version = build.spec.treeVersion,
			points = tree.points(build) }
	end
	if args.weapon_set or args.enemy_type then return edit(calculate, true) end
	return calculate()
end

function tools.load_build(args)
	return edit(function()
		restore(args.xml, args.name or "MCP PoE 2")
		return tools.calculate_build({})
	end)
end

function tools.export_build()
	return { xml = export() }
end

function tools.search_passives(args)
	return tree.search(build, args)
end

function tools.search_gems(args)
	local query = args.query:lower()
	local gems = setmetatable({}, { __jsontype = "array" })
	for id, gem in pairsSortByKey(build.data.gems) do
		if gem.name:lower():find(query, 1, true) or names.gemMatches(query, id, gem) then
			gems[#gems + 1] = { id = id, name = gem.name, display_name = names.gem(id, gem),
				granted_effect_id = gem.grantedEffectId, support = not not gem.grantedEffect.support,
				tags = gem.tagString, max_level = gem.naturalMaxLevel, tier = gem.Tier }
			if #gems >= (args.limit or 20) then break end
		end
	end
	return { gems = gems }
end

function tools.plan_passive_path(args)
	return edit(function() return tree.change(build, args, false) end, true)
end

function tools.allocate_passive_path(args)
	return edit(function() return tree.change(build, args, false) end)
end

function tools.refund_passive(args)
	return edit(function() return tree.change(build, args, true) end)
end

local function describeItem(item)
	local rows = setmetatable({}, { __jsontype = "array" })
	for _, kind in ipairs({ "implicit", "explicit", "rune", "enchant" }) do
		for _, line in ipairs(item[kind .. "ModLines"]) do
			rows[#rows + 1] = { kind = kind, text = line.line, display_text = terms.stat(line.line), supported = not line.extra,
				desecrated = not not line.desecrated, fractured = not not line.fractured }
		end
	end
	local charm
	if item.charmData and (item.charmData.trigger or item.charmData.chargeOnKillChance) then
		charm = { trigger = item.charmData.trigger, charge_on_kill_chance = item.charmData.chargeOnKillChance }
	end
	return { base = item.baseName, display_base = terms.baseName(item.baseName), rarity = item.rarity, name = item.title, modifiers = rows,
		charm = charm,
		rune_origin = item.runeOrigin, unmodifiable = not not item.unmodifiable, unidentified = not not item.unidentified,
		flavour_line_count = #item.importedFlavour,
		untranslated = item.untranslatedChineseLines or setmetatable({}, { __jsontype = "array" }) }
end

local function parseItem(text)
	local item = new("Item"):Item(text)
	assert(item.base, "PoB2 could not identify this item's base.")
	return item
end

function tools.inspect_equipment_text(args)
	return describeItem(parseItem(args.item_text))
end

function tools.list_equipment_slots()
	local slots = setmetatable({}, arrayType)
	for _, slot in ipairs(build.itemsTab.orderedSlots) do
		if slot:IsShown() and not slot.inactive then
			local item = build.itemsTab.items[slot.selItemId]
			slots[#slots + 1] = { id = slot.slotName, weapon_set = slot.weaponSet,
				item = item and item.name, base = item and terms.baseName(item.baseName) }
		end
	end
	return { slots = slots, weapon_set = build.calcsTab.mainEnv.weaponSet }
end

function tools.compare_equipment(args)
	local itemsTab = build.itemsTab
	local slot = itemsTab.slots[args.slot_id]
	assert(slot and slot:IsShown() and not slot.inactive, "Inactive or unknown slot. Use list_equipment_slots.")
	local item = parseItem(args.item_text)
	assert(not next(item.untranslatedChineseLines or {}), "Item has untranslated lines. Use inspect_equipment_text.")
	assert(itemsTab:IsItemValidForSlot(item, args.slot_id), "This item cannot be equipped in this slot.")
	local calculate, base = build.calcsTab:GetMiscCalculator()
	local before = statSummary(base)
	local after = statSummary(calculate({ repSlotName = args.slot_id, repItem = item }, true))
	local delta = {}
	for field, value in pairs(after) do
		if before[field] then delta[field] = value - before[field] end
	end
	return { slot_id = args.slot_id, item = describeItem(item), before = before, after = after, delta = delta,
		weapon_set = build.calcsTab.mainEnv.weaponSet, tree_version = build.spec.treeVersion }
end

return function(request)
	local args = assert(json.decode(request))
	local tool = assert(tools[args.tool], "Unknown PoB2 tool")
	return json.encode(tool(args.arguments), { indent = false })
end
