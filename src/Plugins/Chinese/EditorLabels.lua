-- Display strings only. Keep gem ids, item base types and search syntax unchanged.
local labels = {
	-- Skills and gem comparison
	["Lineage"] = "血脉辅助", ["Non-Lineage"] = "非血脉辅助",
	["+1 to Gem Level"] = "宝石等级 +1", ["-1 to Gem Level"] = "宝石等级 -1",
	["Count:"] = "数量：", ["New Skill Set"] = "新技能组",
	["Create Skill Set"] = "创建技能组", ["Copy Skill Set"] = "复制技能组",
	["Rename Skill Set"] = "重命名技能组", ["Set Name"] = "组名",
	["Normal gems default to their highest valid corrupted gem level."] = "普通宝石默认使用腐化后可达到的最高等级。",
	["Awakened gems default to their highest valid non-corrupted gem level."] = "觉醒宝石默认使用未腐化时的最高等级。",
	["All gems default to their highest valid non-corrupted gem level that your character meets the level requirement for."] = "默认使用角色等级允许的最高未腐化宝石等级。",
	["This hides gems with a minimum level requirement above your character level, preventing them from showing up in the dropdown list."] = "下拉列表会隐藏最低等级需求高于角色等级的宝石。",
	["This skill reserves Spirit in all weapon sets and must be enabled in all sets."] = "此技能在所有武器组中都会保留精魂，必须在所有武器组中启用。",
	["Default attack skills can only be used in the weapon set that grants them."] = "普通攻击只能在提供该技能的武器组中使用。",
	["Skills granted by items in weapon slots can only be used in that item's weapon set."] = "武器栏装备提供的技能只能在该装备所在的武器组中使用。",
	["This skill cannot be used with the weapons equipped in Set 1."] = "武器组 1 当前装备的武器无法使用此技能。",
	["This skill cannot be used with the weapons equipped in Set 2."] = "武器组 2 当前装备的武器无法使用此技能。",
	["This skill cannot be used with the weapons equipped in Set 3."] = "武器组 3 当前装备的武器无法使用此技能。",
	["Set 3"] = "武器组 3", ["Weapon 1 Set 3"] = "第三组主手武器", ["Weapon 2 Set 3"] = "第三组副手武器",
	["This socket group cannot be deleted as it is created by an equipped item."] = "此插槽组由已穿戴的装备提供，无法删除。",
	["Disabling this group will give you:"] = "停用此插槽组后的属性变化：",
	["Enabling this group will give you:"] = "启用此插槽组后的属性变化：",
	["Remove this gem."] = "移除此宝石。",
	["At +20% Quality:"] = "品质达到 +20% 时：",
	["Setting to 20 quality will give you:"] = "将品质设为 20% 后的属性变化：",
	["Disabling this gem will give you:"] = "停用此宝石后的属性变化：",
	["Enabling this gem will give you:"] = "启用此宝石后的属性变化：",
	["Selecting this gem will give you:"] = "选择此宝石后的属性变化：",
	["Note: `count` numeric value scales the DPS of associated skill by a scalar."] = "对应技能的每秒伤害会乘以这里填写的数量。",
	["To be used with totems, minions, shot-gunning of projectiles (e.g., VD, magma-orbs),"] = "可用于计算多个图腾、召唤生物或多枚投射物同时命中的伤害，",
	["multi-hit projectiles (e.g. ball-lightning), traps, mines."] = "也适用于能多次击中的投射物、陷阱和地雷。",
	["Inactive Gems:"] = "未生效的宝石：",
	["Additional Effects From Quality:"] = "品质提供的额外效果：",
	["   Legacy Gem"] = "   旧版宝石",
	["   Gem only exists in Standard League"] = "   此宝石仅在标准赛季中存在",
	["Instant"] = "瞬发",
	["Shift + Right-Click to add a build note (PoE2 .build export)"] = "按住 Shift 并右键点击可添加备注，导出 .build 文件时会一并保留。",
	["Prefix tag searches with a colon and exclude tags with a dash. e.g. :fire:lightning:-cold:area"] = "在标签前加英文冒号，排除标签时再加减号。例如 :fire:lightning:-cold:area",

	-- Item editor and trade
	["Add to build"] = "加入构筑", ["Buy similar"] = "搜索相似装备",
	["Contains searches from the official trading site to help find"] = "在官方交易站搜索，",
	["similar or better items for this build"] = "寻找适合此构筑的同类装备或更好的替代品。",
	["Loading..."] = "加载中…",
	["No items found that match those filters."] = "没有符合筛选条件的装备。",
	["Unknown Item"] = "未知装备", ["No longer obtainable"] = "已无法获取",
	["New Item Set"] = "新装备组", ["Create Item Set"] = "创建装备组",
	["Copy Item Set"] = "复制装备组", ["Rename Item Set"] = "重命名装备组",
	["Delete Item Set"] = "删除装备组", ["Delete Item"] = "删除装备",
	["Create Custom Item from Text"] = "从文本创建自定义装备", ["Edit Item Text"] = "编辑装备文本",
	["The item is invalid."] = "装备文本无效。",
	["Check that the item's title and base name are in the correct format."] = "请检查装备名称和基底名称的格式。",
	["For Rare and Unique items, the first 2 lines must be the title and base name. E.g.:"] = "稀有和传奇装备的第一行应为装备名称，第二行应为基底名称。例如：",
	["For Normal and Magic items, the base name must be somewhere in the first line. E.g.:"] = "普通和魔法装备的第一行必须包含基底名称。例如：",
	["Rarity:"] = "稀有度：", ["Type:"] = "类型：",
	["Added Passives:"] = "新增天赋：", ["No Anoint"] = "未涂油", ["Enchants"] = "附魔",
	["Corrupted Item"] = "腐化装备", ["Desecrated"] = "渎灵", ["Rune-Influenced"] = "符文影响",
	["Emotion"] = "情绪", ["Mutated"] = "变异", ["Sanctified"] = "已圣化", ["Twice Corrupted"] = "双重腐化",
	[" Custom:"] = " 自定义：", ["Adding this mod will give: "] = "添加此词缀后的属性变化：",
	["Tip: Hold Shift to display a tooltip for the granted skill."] = "按住 Shift 可查看装备提供的技能详情。",
	["Tip: Hold Shift to display a tooltip for the granted skills."] = "按住 Shift 可查看装备提供的技能详情。",
	["Activate this flask."] = "启用此药剂。", ["Activate this charm."] = "启用此咒符。",
	["Effective flask stats:"] = "药剂实际属性：", ["Effective charm stats:"] = "咒符实际属性：",
	["Activating this flask will give you:"] = "启用此药剂后的属性变化：",
	["Deactivating this flask will give you:"] = "停用此药剂后的属性变化：",
	["Activating this charm will give you:"] = "启用此咒符后的属性变化：",
	["Deactivating this charm will give you:"] = "停用此咒符后的属性变化：",

	-- Equipment filters, sockets and catalysts
	["One Hand Axe"] = "单手斧", ["One Hand Mace"] = "单手锤", ["One Hand Sword"] = "单手剑",
	["Two Hand Axe"] = "双手斧", ["Two Hand Mace"] = "双手锤", ["Two Hand Sword"] = "双手剑",
	["Flail"] = "连枷", ["Spear"] = "战矛", ["Quarterstaff"] = "节杖",
	["Unarmed"] = "空手", ["Talisman"] = "魔符", ["TrapTool"] = "陷阱工具", ["Staff: Warstaff"] = "长杖：战杖",
	["Prospero's Coin"] = "普洛斯彼罗的硬币", ["Prospero's Coin 1"] = "硬币 1", ["Prospero's Coin 2"] = "硬币 2",
	["Transcendent Limb"] = "超凡肢体", ["Transcendent Limb: Transcendent Arm"] = "超凡肢体：手臂",
	["Transcendent Limb: Transcendent Leg"] = "超凡肢体：腿部",
	["Charm"] = "咒符", ["Life Flask"] = "生命药剂", ["Mana Flask"] = "魔力药剂",
	["Flask: Life"] = "药剂：生命", ["Flask: Mana"] = "药剂：魔力",
	["Jewel Socket"] = "珠宝孔", ["Jewel: Radius"] = "珠宝：范围", ["Jewel: Timeless"] = "珠宝：永恒",
	["Helmet Rune 1"] = "头盔符文 1", ["Body Rune 1"] = "胸甲符文 1", ["Body Rune 2"] = "胸甲符文 2",
	["Gloves Rune 1"] = "手套符文 1", ["Boots Rune 1"] = "鞋子符文 1",
	["Flesh (Life)"] = "血肉（生命）", ["Neural (Mana)"] = "神经（魔力）", ["Carapace (Defense)"] = "甲壳（防御）",
	["Uul-Netol's (Physical)"] = "乌尔尼多（物理）", ["Xoph's (Fire)"] = "索伏（火焰）",
	["Tul's (Cold)"] = "托沃（冰霜）", ["Esh's (Lightning)"] = "艾许（闪电）",
	["Chayula's (Chaos)"] = "夏乌拉（混沌）", ["Reaver (Attack)"] = "袭击（攻击）",
	["Sibilant (Caster)"] = "嘶语（施法）", ["Skittering (Speed)"] = "飞掠（速度）",
	["Adaptive (Attribute)"] = "应变（属性）", ["Necrotic (Minion)"] = "坏死（召唤生物）",
}

-- GemTooltip indents its type line to clear the icon at both supported sizes.
for kind, name in pairs({
	Attack = "攻击", Banner = "旗帜", Blocking = "格挡", Buff = "增益", Channelling = "吟唱",
	Command = "指令", Link = "连接", Mark = "印记", Meta = "元技能", Minion = "召唤生物",
	Shapeshift = "变形", Spell = "法术", Support = "辅助", Totem = "图腾", Trap = "陷阱",
	Trigger = "触发", Warcry = "战吼",
}) do
	for _, count in ipairs({ 6, 18 }) do
		local indent = string.rep(" ", count)
		labels[indent .. kind] = indent .. name
	end
end

for slot, part in pairs({ Helmet = "头盔", ["Body Armour"] = "胸甲", Gloves = "手套", Boots = "鞋子", Shield = "盾牌" }) do
	for defence, name in pairs({
		Armour = "护甲", Evasion = "闪避", ["Energy Shield"] = "能量护盾",
		["Armour/Evasion"] = "护甲／闪避", ["Armour/Energy Shield"] = "护甲／能量护盾",
		["Evasion/Energy Shield"] = "闪避／能量护盾", ["Armour/Evasion/Energy Shield"] = "护甲／闪避／能量护盾",
	}) do
		labels[slot .. ": " .. defence] = part .. "：" .. name
	end
end

for i = 1, 8 do
	labels["Enchant #" .. i .. ":"] = "附魔 " .. i .. "："
	labels["Rune #" .. i] = "符文 " .. i
	labels["Active Skill #" .. i .. ":"] = "主动技能 " .. i .. "："
	labels["Active Skill #" .. i .. "'s Main Minion Skill:"] = "主动技能 " .. i .. " 的召唤生物主技能："
end

return labels
