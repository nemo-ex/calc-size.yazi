--- @since 26.8.15

local function plural(count, singular, plural_form)
	return string.format("%d %s", count, count == 1 and singular or plural_form)
end

local function format_item_name(item)
	local name = item.name or tostring(item.url or item)
	if item.cha and item.cha.is_dir then
		name = name .. "/"
	end
	return name
end

local function format_selection_label(total, dirs, files, first_item)
	if total == 1 and first_item then
		return format_item_name(first_item) .. " (selected)"
	end
	if dirs + files ~= total then
		return plural(total, "selected item", "selected items")
	end
	if dirs > 0 and files > 0 then
		return string.format(
			"%d selected (%s, %s)",
			total,
			plural(dirs, "dir", "dirs"),
			plural(files, "file", "files")
		)
	end
	if dirs > 0 then
		return plural(dirs, "selected dir", "selected dirs")
	end
	return plural(files, "selected file", "selected files")
end

local collect_targets = ya.sync(function(state, mode)
	local default_si = state.si == true
	local active = cx and cx.active
	if not active then
		return nil, "No active Yazi tab", default_si
	end

	if mode == "cwd" then
		local cwd = active.current and active.current.cwd
		if not cwd then
			return nil, "Unable to resolve current directory", default_si
		end
		return { cwd }, "Current directory", default_si
	end

	if mode ~= "hover" and active.selected then
		local urls, dirs, files, first_item = {}, 0, 0, nil
		for _, item in pairs(active.selected) do
			if not first_item then
				first_item = item
			end
			urls[#urls + 1] = item.url or item
			if item.cha then
				if item.cha.is_dir then
					dirs = dirs + 1
				else
					files = files + 1
				end
			end
		end
		if #urls > 0 then
			return urls, format_selection_label(#urls, dirs, files, first_item), default_si
		end
	end

	local hovered = active.current and active.current.hovered
	if not hovered then
		return nil, "Directory is empty", default_si
	end

	return { hovered.url }, format_item_name(hovered), default_si
end)

local function measure(urls)
	local total, skipped, last_err = 0, 0, nil
	for _, url in ipairs(urls) do
		local stream, err = fs.calc_size(url)
		if not stream then
			skipped = skipped + 1
			last_err = tostring(err or "unknown error")
		else
			while true do
				local chunk = stream:recv()
				if not chunk then
					break
				end
				total = total + chunk
			end
		end
	end
	if skipped == #urls then
		return nil, skipped, last_err
	end
	return total, skipped, nil
end

local function human_size(bytes, si)
	local base = si and 1000 or 1024
	if bytes < base then
		return string.format("%d B", bytes)
	end
	local units = si
		and { "B", "KB", "MB", "GB", "TB", "PB" }
		or { "B", "KiB", "MiB", "GiB", "TiB", "PiB" }
	local value, idx = bytes, 1
	while value >= base and idx < #units do
		value = value / base
		idx = idx + 1
	end
	return string.format("%.2f %s", value, units[idx])
end

return {
	setup = function(state, opts)
		opts = opts or {}
		state.si = opts.si == true
	end,

	entry = function(_, job)
		local arg = job.args[1]
		local mode = (arg == "cwd" or arg == "hover") and arg or "target"
		local urls, label, default_si = collect_targets(mode)
		if not urls then
			ya.notify({
				title = "calc-size",
				content = label,
				timeout = 4,
				level = "warn",
			})
			return
		end

		local bytes, skipped, err = measure(urls)
		if not bytes then
			ya.notify({
				title = "calc-size",
				content = "Failed to calculate size: " .. err,
				timeout = 5,
				level = "error",
			})
			return
		end

		local use_si = default_si
		if job.args.si then
			use_si = true
		elseif job.args.iec then
			use_si = false
		end
		local message = string.format("%s: %s", label, human_size(bytes, use_si))
		local level = "info"
		if skipped > 0 then
			message = message .. "\nSkipped " .. plural(skipped, "unreadable item", "unreadable items")
			level = "warn"
		end

		ya.notify({
			title = "calc-size",
			content = message,
			timeout = 5,
			level = level,
		})
	end,
}
