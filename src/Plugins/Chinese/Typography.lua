local typography = {}

function typography.fitLabel(label, size, width)
	if not label or DrawStringWidth(size, "VAR", label) <= width then return label end
	local dots = "..."
	local available = width - DrawStringWidth(size, "VAR", dots)
	if available < 0 then return "" end
	local cut = DrawStringCursorIndex(size, "VAR", label, available, 0)
	local prefix = label:sub(1, math.max(cut - 1, 0))
	while #prefix > 0 and DrawStringWidth(size, "VAR", prefix) > available do
		local last = prefix:match("()[%z\1-\127\194-\244][\128-\191]*$") or #prefix
		prefix = prefix:sub(1, last - 1)
	end
	return prefix .. dots
end

return typography
