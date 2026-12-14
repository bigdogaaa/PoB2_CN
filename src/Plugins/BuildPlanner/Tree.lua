local terms = require("Plugins.Chinese.Terms")
local names = require("Plugins.Chinese.PlanningNames")
local tree = {}
local arrayType = { __jsontype = "array" }

local function array()
	return setmetatable({}, arrayType)
end

function tree.points(build)
	local used, ascendancy, secondary, sockets, first, second, third = build.spec:CountAllocNodes()
	local weaponSetShared = first + second + third - math.max(first, second, third)
	local out = build.calcsTab.mainOutput
	return {
		normal_used = used - weaponSetShared,
		normal_limit = 99 + build.maxWeaponSets + (out.ExtraPoints or 0),
		weapon_set_1_used = first, weapon_set_2_used = second, weapon_set_3_used = third,
		weapon_set_limit = build.maxWeaponSets + (out.PassivePointsToWeaponSetPoints or 0),
		ascendancy_used = ascendancy, secondary_ascendancy_used = secondary, sockets_used = sockets,
	}
end

local function nodeInfo(node)
	local stats = array()
	for _, text in ipairs(node.sd or {}) do stats[#stats + 1] = terms.stat(text) end
	return { id = node.id, name = node.name, display_name = names.passive(node), type = node.type, allocated = not not node.alloc,
		weapon_set = node.alloc and (node.allocMode or 0) or nil, stats = stats }
end

function tree.search(build, args)
	local result, query = array(), args.query:lower()
	for id, node in pairsSortByKey(build.spec.nodes) do
		if type(id) == "number" and node.name and node.type ~= "ClassStart" then
			local match = node.name:lower():find(query, 1, true) or terms.matches(query, names.passive(node))
			for _, stat in ipairs(node.sd or {}) do
				match = match or stat:lower():find(query, 1, true) or terms.matches(query, stat)
			end
			if match then
				result[#result + 1] = nodeInfo(node)
				if #result >= (args.limit or 20) then break end
			end
		end
	end
	return { nodes = result, points = tree.points(build), tree_version = build.spec.treeVersion }
end

local function remember(spec)
	local nodes = {}
	for id, node in pairs(spec.allocNodes) do nodes[id] = node.allocMode or 0 end
	return nodes
end

function tree.change(build, args, refund)
	local spec = build.spec
	local target = assert(spec.nodes[args.node_id], "Unknown node. Discover IDs using search_passives.")
	assert(target.type ~= "ClassStart" and target.type ~= "AscendClassStart", "Cannot edit a starting node.")
	local initial, pointsBefore = remember(spec), tree.points(build)
	local mode = args.weapon_set
	local order = array()
	if refund then
		assert(target.alloc and (target.allocMode or 0) == mode, "Node is not allocated in the requested set.")
		for _, node in ipairs(target.depends or {}) do order[#order + 1] = node.id end
		spec:DeallocNode(target)
		assert(not target.alloc, "PoB did not refund this node.")
	elseif not target.alloc or (target.allocMode or 0) ~= mode then
		assert(not target.alloc or mode == 0, "Refund the node from its current weapon set before reassigning it.")
		local priorMode = spec.allocMode
		spec.allocMode = mode
		local ok, err = pcall(function()
			local path = assert(spec:GetEffectiveAllocationPath(target, target.path), "No valid path from an allocated node.")
			for i = #path, 1, -1 do order[#order + 1] = path[i].id end
			spec:AllocNode(target, path)
		end)
		spec.allocMode = priorMode
		if not ok then error(err, 0) end
		assert(target.alloc and (target.allocMode or 0) == mode, "PoB could not allocate this node in the requested set.")
	end
	build.configTab:BuildModList()
	wipeGlobalCache()
	build.calcsTab:BuildOutput()
	local pointsAfter, final = tree.points(build), remember(spec)
	if not refund then
		assert(pointsAfter.normal_used <= pointsAfter.normal_limit and pointsAfter.ascendancy_used <= 8
			and pointsAfter.secondary_ascendancy_used <= 8 and pointsAfter.weapon_set_1_used <= pointsAfter.weapon_set_limit
			and pointsAfter.weapon_set_2_used <= pointsAfter.weapon_set_limit
			and pointsAfter.weapon_set_3_used <= pointsAfter.weapon_set_limit, "The path exceeds the PoB point limit.")
	end
	local changes, recorded = array(), {}
	local function add(id)
		if not recorded[id] and initial[id] ~= final[id] then
			changes[#changes + 1] = { node_id = id, before = initial[id], after = final[id] }
			recorded[id] = true
		end
	end
	for _, id in ipairs(order) do add(id) end
	for id in pairsSortByKey(initial) do add(id) end
	for id in pairsSortByKey(final) do add(id) end
	return { node = nodeInfo(target), weapon_set = mode, path = order, changes = changes,
		points_before = pointsBefore, points_after = pointsAfter }
end

return tree
