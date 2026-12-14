-- PoE2 configuration labels. Keys and option values remain those of the engine.
local common = require("Plugins.Chinese.Data.shared-ui")
local contextLabels = require("Plugins.Chinese.PoE2Labels")
local planningNames = require("Plugins.Chinese.PlanningNames")
local configLabels = require("Plugins.Chinese.ConfigLabels")
local workflow = require("Plugins.Chinese.WorkflowLabels")
local editor = require("Plugins.Chinese.EditorLabels")
local stats = require("Plugins.Chinese.StatLabels")
local offence = require("Plugins.Chinese.OffenceLabels")
local defence = require("Plugins.Chinese.DefenceLabels")
local labels = {
	["Quest Rewards"] = "任务奖励", General = "通用", ["Custom Modifiers"] = "自定义词缀",
	Minimum = "最小值", Average = "平均值", Maximum = "最大值", None = "无",
	Unlucky = "不幸", ["Very Unlucky"] = "非常不幸", Normal = "普通",
	No = "否", ["Standard Boss"] = "普通首领", ["Guardian/Pinnacle Boss"] = "守卫／巅峰首领",
	["Uber Pinnacle Boss"] = "终极巅峰首领",
	["Monster Stats"] = "怪物属性", LIFE = "生命", ["ENERGY SHIELD"] = "能量护盾", ARMOUR = "护甲",
	EVASION = "闪避", BLOCK = "格挡", RESISTS = "抗性", ["MOVEMENT SPEED"] = "移动速度",
	Helmet = "头盔", Gloves = "手套", Boots = "鞋子", Belt = "腰带", Amulet = "项链", ["Body Armour"] = "胸甲",
	["Weapon 1"] = "主手武器", ["Weapon 2"] = "副手武器", ["Ring 1"] = "戒指 1", ["Ring 2"] = "戒指 2",
	["Ring 3"] = "戒指 3", ["Flask 1"] = "生命药剂", ["Flask 2"] = "魔力药剂", ["Charm 1"] = "咒符 1",
	["Charm 2"] = "咒符 2", ["Charm 3"] = "咒符 3", ["No configuration options to display."] = "没有可显示的配置项。",
	["No matches"] = "无匹配结果", ["<No matches>"] = "<无匹配结果>", ["Search"] = "搜索",
	["Effective DPS"] = "有效 DPS", Unbuffed = "无增益", Buffed = "启用增益", ["In Combat"] = "战斗中",
	["Skill Options"] = "技能选项", ["Enemy Stats"] = "敌人属性", ["Enemy Conditions"] = "敌人状态",
	["Combat Options"] = "战斗配置", ["Map Modifiers"] = "地图词缀", ["For Effective DPS"] = "有效 DPS 设置",
	["For Combat"] = "战斗状态", ["Always"] = "始终", ["Damage over Time"] = "持续伤害",
	["Crits Only"] = "仅暴击", Base = "基础值", ["Max Hit"] = "最大单次击中",
}

local prefixes = {
	["Version:"] = "版本：", ["Tier:"] = "阶级：", ["Level:"] = "等级：", ["Quality:"] = "品质：",
	["Cost & Reservation Multiplier:"] = "消耗与保留倍率：", ["Reservation Multiplier:"] = "保留倍率：",
	["Cost Multiplier:"] = "消耗倍率：", ["Additional Reservation:"] = "额外保留：", ["Reservation:"] = "保留：",
	["Cost:"] = "消耗：", ["Attack Speed:"] = "攻击速度：", ["Attack Time:"] = "攻击时间：", ["Source:"] = "来源：",
	["Variant:"] = "版本：", ["Variants:"] = "版本：", ["Limited to:"] = "限制数量：", ["Runic Ward:"] = "符文防护：",
	["Sockets:"] = "插槽：", ["Affix:"] = "词缀：", ["Tags:"] = "标签：", ["Attributes in Radius:"] = "范围内属性：",
	["Points used:"] = "已用点数：", ["Jewel sockets:"] = "珠宝插槽：", ["Game Version:"] = "游戏版本：",
	["Distance to start:"] = "距起点：", ["Required Level:"] = "需求等级：", ["Extra Skillpoints:"] = "额外天赋点：",
	["Already active from:"] = "已生效，来源：", ["Labyrinth:"] = "迷宫：", ["Act:"] = "章节：",
	["Current build:"] = "当前构筑：",
	["Physical Damage:"] = "物理伤害：", ["Elemental Damage:"] = "元素伤害：", ["Chaos Damage:"] = "混沌伤害：",
	["Attacks per Second:"] = "每秒攻击次数：", ["Reload Time:"] = "装填时间：", ["Weapon Range:"] = "武器范围：",
	["Armour:"] = "护甲：", ["Evasion Rating:"] = "闪避值：", ["Ward:"] = "符文结界：", ["Chance to Block:"] = "格挡率：",
	["Total DPS:"] = "总每秒伤害：", ["Elemental DPS:"] = "元素每秒伤害：", ["Spirit:"] = "精魂：", ["Charm Slots:"] = "咒符栏位：",
	["Main Skill:"] = "主技能：", ["Socket Group:"] = "插槽组：", ["Search:"] = "搜索：",
	["Mana Cost:"] = "魔力消耗：", ["Spirit Reservation:"] = "精魂保留：", ["Category:"] = "类别：",
	["Requires:"] = "需求：", ["Cast Time:"] = "施法时间：", ["Critical Hit Chance:"] = "暴击率：",
	["Attack Damage:"] = "攻击伤害：", ["Cooldown Time:"] = "冷却时间：", ["Bonded:"] = "连结：",
	["Character import status:"] = "角色导入状态：", ["Save location:"] = "保存位置：",
	["Spectre Reservation:"] = "灵体精魂保留：", ["Companion Reservation:"] = "伙伴精魂保留：",
	["Life Multiplier:"] = "生命倍率：", ["Energy Shield:"] = "能量护盾：", ["Armour Multiplier:"] = "护甲倍率：",
	["Evasion Multiplier:"] = "闪避倍率：", ["Resistances:"] = "抗性：", ["Base Damage:"] = "基础伤害：",
	["Base Attack Speed:"] = "基础攻击速度：", ["Base Movement Speed:"] = "基础移动速度：", ["Spawn:"] = "出没地点：",
}

local config = {
	resistancePenalty = "元素抗性惩罚", detonateDeadCorpseLife = "敌方灵柩生命上限",
	multiplierCurrentManaPercentage = "当前魔力百分比", conditionStationary = "静止时间",
	conditionMoving = "始终移动", conditionFullLife = "始终处于满血状态", conditionLowLife = "始终处于低血状态",
	conditionFullMana = "始终处于满魔状态", conditionLowMana = "始终处于低魔状态",
	conditionFullEnergyShield = "始终处于满能量护盾状态", conditionLowEnergyShield = "始终处于低能量护盾状态",
	conditionHaveEnergyShield = "始终拥有能量护盾", multiplierCurrentEnergyShield = "当前能量护盾百分比",
	EHPUnluckyWorstOf = "生存计算的不幸设置", armourCalculationMode = "护甲计算模式",
	enemyIsBoss = "敌人类型", enemyLevel = "敌人等级",
	ailmentMode = "异常状态计算模式", cooldownMode = "冷却时间计算模式", physMode = "随机元素计算模式",
	lifeRegenMode = "生命再生计算模式", resourceGainMode = "资源获取计算模式", warcryMode = "战吼增助计算模式",
	conditionEnemyIgnited = "敌人已被点燃", conditionEnemyChilled = "敌人已被冰缓", conditionEnemyFrozen = "敌人已被冻结",
	conditionEnemyShocked = "敌人已被感电", conditionEnemyElectrocuted = "敌人已被触电",
	conditionEnemyPoisoned = "敌人已中毒", conditionEnemyBleeding = "敌人正在流血", conditionEnemyBlinded = "敌人已被致盲",
	conditionEnemyFireExposure = "敌人受到火焰曝露", conditionEnemyColdExposure = "敌人受到冰霜曝露",
	conditionEnemyLightningExposure = "敌人受到闪电曝露", conditionEnemyHaveEnergyShield = "敌人拥有能量护盾",
	conditionEnemyOnConsecratedGround = "敌人位于奉献地面上", conditionEnemyIsolated = "敌人处于孤立状态",
	conditionEnemyCoveredInAsh = "敌人被灰烬覆盖", conditionEnemyCoveredInFrost = "敌人被冰霜覆盖",
	conditionShockEffect = "感电效果（未满时）", conditionChillEffect = "冰缓效果", multiplierWitheredStackCount = "凋零层数",
	conditionEnemyRareOrUnique = "敌人为稀有怪物", presetBossSkills = "首领技能预设", deliriousPercentage = "亢奋程度",
}

local configHelp = {
	detonateDeadCorpseLife = "设置尸体爆破及类似技能所用的目标灵柩生命上限。",
	conditionLowMana = "魔力保留达到 50% 时自动视为低魔力。此选项可强制启用该状态。",
	conditionLowEnergyShield = "能量护盾保留达到 50% 时自动视为低能量护盾。此选项可强制启用该状态。",
	ailmentMode = "平均值计入暴击和非暴击施加的异常状态。仅暴击模式使用暴击施加异常状态时的伤害。",
	cooldownMode = "基础值使用通常的冷却时间。平均值会计入不消耗冷却等效果。",
	armourCalculationMode = "最小值从不以双倍护甲防御，平均值按触发概率计算，最大值始终以双倍护甲防御。",
	conditionEnemyShocked = "启用对已感电敌人的相关词缀，并允许输入施加的感电效果。",
	conditionShockEffect = "如果已有保证施加的感电，计算会采用其中效果更高的一项。",
	conditionEnemyFireExposure = "使敌人的火焰抗性降低 20%。",
	conditionEnemyColdExposure = "使敌人的冰霜抗性降低 20%。",
	conditionEnemyLightningExposure = "使敌人的闪电抗性降低 20%。",
	conditionEnemyIsolated = "敌人在 6 米之内没有友军时视为孤立。",
}

local interface = {}

local requirementWords = { Requires = "需求", Level = "等级", Str = "力量", Strength = "力量",
	Dex = "敏捷", Dexterity = "敏捷", Int = "智慧", Intelligence = "智慧", Omni = "全知" }

local function exact(text)
	return labels[text] or contextLabels[text] or common[text] or workflow[text] or editor[text]
		or stats[text] or offence[text] or defence[text]
end

local qualifiers = { MH = "主手", OH = "副手", Minion = "召唤生物" }
local function statName(text)
	local name = exact(text)
	if name then return name end
	local key, stat = text:match("^(%a+) (.+)$")
	if qualifiers[key] then
		local short = exact(stat)
		if short then return qualifiers[key] .. short end
	end
end

function interface.label(text)
	local translation = exact(text)
	if translation or type(text) ~= "string" then return translation or text end
	local prefix, plain = text:match("^(%^x%x%x%x%x%x%x)(.+)$")
	if not prefix then prefix, plain = text:match("^(%^%d)(.+)$") end
	local original = plain or text
	prefix = prefix or ""
	translation = exact(original)
	if translation then return prefix .. translation end
	local stripped = StripEscapes(original)
	translation = statName(stripped)
	if translation then return prefix .. translation end
	local socket = original:match("^Socket #(%d+)$")
	if socket then return prefix .. "插槽 #" .. socket end
	local progress, tail = original:match("^(Building .-Report.-)(%.%.%..*)$")
	if progress and exact(progress) then return prefix .. exact(progress) .. tail end
	local actNumber = original:match("^Act: Act (%d+)$")
	if actNumber then return prefix .. "章节：第 " .. actNumber .. " 章" end
	local from, to = original:match("^([%d,%.%-]+) to ([%d,%.%-]+)$")
	if from then return prefix .. from .. " 至 " .. to end
	local space, heading, value = original:match("^(%s*)([^:]+:)(.*)$")
	local localized = heading and prefixes[heading]
	if localized then
		local leading, body = value:match("^(%s*)(.*)$")
		local colour = body:match("^%^x%x%x%x%x%x%x") or body:match("^%^%d") or ""
		local content = body:sub(#colour + 1)
		return prefix .. space .. localized .. leading .. colour .. (exact(content) or content)
	end
	if heading and value == "" then
		translation = statName(StripEscapes(heading:sub(1, -2)))
		if translation then return prefix .. space .. translation .. "：" end
	end
	local act, area = stripped:match("^Act (%d+):%s*(.+)$")
	if act then return prefix .. "第 " .. act .. " 章：" .. planningNames.area(area) end
	local interlude, interludeArea = stripped:match("^Interlude (%d+):%s*(.+)$")
	if interlude then return prefix .. "间章 " .. interlude .. "：" .. planningNames.area(interludeArea) end
	local gem = planningNames.skillLabel(original)
	if gem ~= original then return prefix .. gem end
	return text
end

-- Only rewrite the stock requirement and comparison formats inside tooltips.
-- Preserve colour escapes (including red unmet requirements), rolls and user names.
function interface.tooltipLine(text)
	local plain = StripEscapes(text)
	local colour = text:match("^%^x%x%x%x%x%x%x") or text:match("^%^%d") or ""
	local points, set = plain:match("^You have allocated (%d+) too many weapon set (%d+) passives$")
	if points then return colour .. "武器组 " .. set .. " 超出 " .. points .. " 个天赋点" end
	points, set = plain:match("^You have (%d+) Weapon set (%d+) passives available$")
	if points then return colour .. "武器组 " .. set .. " 还有 " .. points .. " 个可用天赋点" end
	local distance, extra = plain:match("^(%d+) points to node(.*)$")
	if distance and (extra == "" or extra == " (Can be allocated without pathing to it)") then
		return colour .. "到达此天赋需要 " .. distance .. " 点" .. (extra ~= "" and " ^8（可直接分配）" or "")
	end
	local count = plain:match("^(%d+) nodes in trace path$")
	if count then return colour .. "选定路径上有 " .. count .. " 个天赋" end
	count = plain:match("^(%d+) points gained from unallocating these nodes$")
	if count then return colour .. "取消分配这些天赋可返还 " .. count .. " 点" end
	local gold = plain:match("^([%d,%. ]+) Gold required to unallocate th[ie]se? nodes?$")
	if gold then return colour .. gold .. " 金币^7（退还天赋所需）" end
	local damage = plain:match("^(.-) exceeds in game limit$")
	if damage then return colour .. interface.label(damage) .. "超过游戏上限" end
	local pool, skills = plain:match("^You do not have enough (.-) to use: (.+)$")
	if pool then
		local resource = ({ ["Energy Shield and Mana"] = "能量护盾和魔力", ["Unreserved life%"] = "未保留生命比例",
			["Unreserved Mana%"] = "未保留魔力比例" })[pool] or interface.label(pool)
		return colour .. resource .. "不足，无法使用：" .. planningNames.skillLabel(skills)
	end
	local attr, subject = plain:match("^You do not meet the (%a+) requirement of (.+)$")
	if requirementWords[attr] then
		if subject == "your total " .. attr .. " support gems." then subject = "全部辅助宝石" end
		return colour .. "未满足「" .. planningNames.skillLabel(subject) .. "」的" .. requirementWords[attr] .. "需求"
	end
	if plain:match("^%s*Requires[: ]") and not plain:match("^%s*Requires Class") then
		local line = text:gsub("Requires:?%s*", "需求：")
		for word, translation in pairs(requirementWords) do
			line = line:gsub(word .. "%f[%A]", translation)
		end
		return (line:gsub(", ", "，"))
	end
	local ability = plain:match("^%s*Tip: Press Ctrl%+D.- to (%a+) the display of stat differences%.$")
	if ability == "enable" or ability == "disable" then
		return (text:match("^(.-)Tip:") or "") .. "提示：按 Ctrl+D " .. (ability == "enable" and "显示" or "隐藏") .. "属性差异。"
	end
	for verb, pattern in pairs({ ["卸下"] = "Removing this item from (.-) will give you:",
		["装备到"] = "Equipping this item in (.-) will give you:" }) do
		local prefix, slot = text:match("^(.-)" .. pattern .. "$")
		if slot then return prefix .. verb .. interface.label(slot) .. "后的属性变化：" end
	end
	local localized = interface.label(text)
	if plain:match("^%s*Weapon Range:") then return (localized:gsub("metres", "米")) end
	return localized
end

local function configLabel(text)
	if type(text) ~= "string" then return text end
	local localized = configLabels[StripEscapes(text)]
	if not localized then return interface.label(text) end
	return (text:match("^%^x%x%x%x%x%x%x") or text:match("^%^%d") or "") .. localized
end

function interface.config(option)
	return config[option.var] or configLabel(option.label)
end

function interface.configTooltip(option)
	return configHelp[option.var] or configLabel(option.tooltip)
end

function interface.configChoices(choices)
	local result = {}
	for index, choice in ipairs(choices) do
		local item = copyTable(choice)
		local act, penalty = item.label:match("^Act (%d) (%(.-%))$")
		local endgame = item.label:match("^Endgame (%(.-%))$")
		item.label = act and ("第 " .. act .. " 章 " .. penalty)
			or endgame and ("终局 " .. endgame) or configLabel(item.label)
		result[index] = item
	end
	return result
end

return interface
