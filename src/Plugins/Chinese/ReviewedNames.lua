-- Stable PoB IDs for reviewed display names absent from the client-name index.
local oisin = "奥辛之誓" -- https://poe2db.tw/cn/Ois%C3%ADns_Oath
local morrigan = "莫丽根的洞察" -- https://poe2db.tw/cn/M%C3%B3rrigans_Insight

return {
	gems = {
		["Metadata/Items/Gems/SkillGemCorpsewadeCorpseCloud"] = "降解",
		["Metadata/Items/Gems/SkillGemUniqueDuskVigilTriggeredBlazingCluster"] = "灰烬连射",
		["Metadata/Items/Gems/SkillGemUniqueEarthboundTriggeredSpark"] = "电球",
		["Metadata/Items/Gems/SkillGemEmpoweredSparksSupportTwo"] = "强化火花 II",
		["Metadata/Items/Gems/SkillGemOisinsOathSupport"] = oisin,
		["Metadata/Items/Gems/SkillGemMorrigansInsightSupport"] = morrigan,
		["Metadata/Items/Gems/SkillGemSummonSpectre"] = "灵体：{0}",
		["Metadata/Items/Gems/SkillGemSummonBeast"] = "伙伴：{0}",
	},
	gemLabels = {
		["Ice Bite"] = "霜咬",
		["Fan the Flames"] = "煽风点火",
		["Fan the Flames ()"] = "煽风点火",
		["Mana Flare ()"] = "魔力耀斑",
		["Mana Flare()"] = "魔力耀斑",
		["Gale"] = "狂风",
		["Bone Shrapnel Explosion"] = "钙质碎片爆破",
		["Fiery Explosion"] = "炽烈爆炸",
		["Oisin's Oath"] = oisin,
		["Morrigan's Insight"] = morrigan,
	},
}
