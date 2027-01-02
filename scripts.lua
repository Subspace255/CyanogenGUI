-- modules/scripts.lua
-- Custom loadstring registry, URL/code runner, and runtime add/remove helpers

return function(ctx)
	local state = ctx.state
	local fns = ctx.fns

	state.customScripts = state.customScripts or {}
	state.scriptStatusText = state.scriptStatusText or "Ready"

	local function trim(s)
		return string.match(tostring(s or ""), "^%s*(.-)%s*\$") or ""
	end

	local function compileAndRun(rawInput, label)
		local src = trim(rawInput)
		if src == "" then
			state.scriptStatusText = "Empty loadstring."
			return false
		end

		-- If the user pasted a raw URL instead of a loadstring call, fetch it first.
		if string.match(src, "^https?://") then
			local okFetch, bodyOrErr = pcall(function()
				return game:HttpGet(src)
			end)
			if not okFetch or type(bodyOrErr) ~= "string" then
				state.scriptStatusText = "HttpGet failed: " .. tostring(bodyOrErr)
				return false
			end
			src = bodyOrErr
		end

		local loader = loadstring or load
		if type(loader) ~= "function" then
			state.scriptStatusText = "loadstring unavailable."
			return false
		end

		local fn, compileErr = loader(src, "@" .. tostring(label or "CustomScript"))
		if not fn then
			state.scriptStatusText = "Compile error: " .. tostring(compileErr)
			return false
		end

		local okRun, runErr = pcall(fn)
		if not okRun then
			state.scriptStatusText = "Runtime error: " .. tostring(runErr)
			return false
		end

		state.scriptStatusText = "Ran: " .. tostring(label or "CustomScript")
		return true
	end

	function fns.addCustomScript(name, source)
		local cleanName = trim(name)
		local cleanSrc = trim(source)
		if cleanSrc == "" then
			state.scriptStatusText = "Paste a loadstring or URL first."
			return false
		end
		if cleanName == "" then
			cleanName = "Script " .. tostring(#state.customScripts + 1)
		end

		table.insert(state.customScripts, {
			name = cleanName,
			source = cleanSrc,
		})
		state.scriptStatusText = "Added: " .. cleanName
		if state.uiHooks.rebuildCustomScriptsList then
			state.uiHooks.rebuildCustomScriptsList()
		end
		return true
	end

	function fns.removeCustomScript(index)
		local entry = state.customScripts[index]
		if not entry then
			return false
		end
		table.remove(state.customScripts, index)
		state.scriptStatusText = "Removed: " .. tostring(entry.name)
		if state.uiHooks.rebuildCustomScriptsList then
			state.uiHooks.rebuildCustomScriptsList()
		end
		return true
	end

	function fns.runCustomScriptAt(index)
		local entry = state.customScripts[index]
		if not entry then
			state.scriptStatusText = "Script not found."
			return false
		end
		local ok = compileAndRun(entry.source, entry.name)
		if state.uiHooks.syncScriptStatus then
			state.uiHooks.syncScriptStatus()
		end
		return ok
	end

	function fns.runRawLoadstring(rawInput)
		local ok = compileAndRun(rawInput, "InlineLoadstring")
		if state.uiHooks.syncScriptStatus then
			state.uiHooks.syncScriptStatus()
		end
		return ok
	end
end
