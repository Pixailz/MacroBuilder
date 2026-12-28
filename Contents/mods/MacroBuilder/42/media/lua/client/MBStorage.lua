MBStorage = MBStorage or ISBaseObject:derive("MBStorage")

local defaultFilename = "MacroBuilder_macros.lua"

local function getPlayerId()
	return getCurrentUserSteamID() or getClientUsername() or "LocalPlayer"
end

function MBStorage:new(player)
	local o = {}
	setmetatable(o, self)
	local playerId = getPlayerId()
	o.store = ModData.getOrCreate("MBStorage")
	o.store[playerId] = o.store[playerId] or {}
	o.store[playerId].Macros = o.store[playerId].Macros or {}
	o.store[playerId].MacrosOrder = o.store[playerId].MacrosOrder or {}
	o.Macros = o.store[playerId].Macros
	o.MacrosOrder = o.store[playerId].MacrosOrder
	MB.L:debug(string.format(
		"\nPlayer ID:%s\nMacros Data: %s\nMacros Order data: %s\n",
		playerId,
		tostring(o.Macros),
		tostring(o.MacrosOrder)
	))
	o:sync()
	return o
end


function MBStorage.instantiateStorage()
	if not MB.Storage then
		MB.Storage = MBStorage:new(getPlayer())
	end
end

function MBStorage.releaseStorage()
	if MB.Storage then
		MB.Storage = nil
	end
end

function MBStorage:sync()
	if isClient() then
		ModData.transmit("MBStorage")
	end
end

function MBStorage:addMacro(id)
	if self.Macros[id] then return end
	self.Macros[id] = {
		actions = {},
		setting = {
			mode = "Once",
		}
	}
	table.insert(self.MacrosOrder, id)
	self:sync()
end

function MBStorage:addMacroAction(id, saction)
	local m = self:getMacro(id)
	table.insert(m.actions, saction)
	self:sync()
end


function MBStorage:getMacro(id)
	if self.Macros[id] then return self.Macros[id] end
	return nil
end

function MBStorage:getMacros()
	return self.Macros
end

function MBStorage:getMacrosOrder()
	return self.MacrosOrder
end

function MBStorage:getMacroSetting(id)
	local macro = self:getMacro(id)
	if not macro then return end
	return macro.setting
end

function MBStorage:getMacroActions(id)
	local m = self:getMacro(id)
	if not m then return nil end
	return m.actions
end


function MBStorage:removeMacro(id)
	if not self.Macros[id] then return end
	self.Macros[id] = nil
	for i, v in ipairs(self.MacrosOrder) do
		if v == id then
			table.remove(self.MacrosOrder, i)
		end
	end
	self:sync()
end

function MBStorage:removeMacroAction(id, index)
	local m = self:getMacro(id)
	table.remove(m.actions, index)
	self:sync()
end


function MBStorage:renameMacro(old, new)
	if not self.Macros[old] or self.Macros[new] then return end

	local new_o = {}
	for k, v in pairs(self.Macros[old]) do
		new_o[k] = v
	end
	self.Macros[old] = nil
	self.Macros[new] = new_o
	for i, v in ipairs(self.MacrosOrder) do
		if v == old then
			self.MacrosOrder[i] = new
		end
	end
	self:sync()
end


function MBStorage:moveMacro(fromIndex, toIndex)
	if fromIndex == toIndex
	or not self.MacrosOrder[fromIndex]
	or toIndex < 1
	or toIndex > #self.MacrosOrder then
		return
	end
	local element = table.remove(self.MacrosOrder, fromIndex)
	table.insert(self.MacrosOrder, toIndex, element)
	self:sync()
end


function MBStorage:updateMacroActions(id, sactions)
	local m = self:getMacro(id)
	if not m then return nil end
	m.actions = sactions
	self:sync()
end


function MBStorage:exportMacros(filename)
	filename = filename or defaultFilename

	local data = {
		Macros = self.Macros,
		MacrosOrder = self.MacrosOrder
	}

	local success, encoded = pcall(PData.encode, data)

	if not success then
		MB.L:error("LUA encoding error: " .. tostring(encoded))
		return false
	end

	local writer = getModStorage():writer(filename)

	if not writer then
		return false
	end

	writer:write(encoded)
	writer:close()

	return true
end

local function isMacroValid(id, macro)
	if type(id) ~= "string" or id == ""
		or type(macro) ~= "table"
		or type(macro.actions) ~= "table"
		or type(macro.setting) ~= "table" then
		return false
	end

	local mode = macro.setting.mode
	if mode ~= "Once" and mode ~= "Loop"
		and (mode ~= "Macro" or type(macro.setting.modeArg) ~= "string") then
		return false
	end

	for i, serialized in ipairs(macro.actions) do
		if not PActionQueue.isValidSerialized(serialized) then
			MB.L:error(string.format("Invalid action %d in macro %s", i, id))
			return false
		end
	end

	return true
end

local function areMacrosValid(data)
	if type(data.Macros) ~= "table" or type(data.MacrosOrder) ~= "table" then
		MB.L:error("Invalid macro file")
		return false
	end

	local listed = {}

	for _, id in ipairs(data.MacrosOrder) do
		if listed[id] or not isMacroValid(id, data.Macros[id]) then
			MB.L:error("Invalid macro: " .. tostring(id))
			return false
		end
		listed[id] = true
	end

	for id in pairs(data.Macros) do
		if not listed[id] then
			MB.L:error("Macro missing from the order: " .. tostring(id))
			return false
		end
	end

	return true
end

function MBStorage:importMacros(filename)
	filename = filename or defaultFilename

	local reader = getModStorage():reader(filename)

	if not reader then
		MB.L:error("Unable to open macro file: " .. filename)
		return false
	end

	local lines = {}

	while true do
		local line = reader:readLine()

		if line == nil then
			break
		end

		lines[#lines + 1] = line
	end

	reader:close()

	local success, data = pcall(PData.decode, table.concat(lines, "\n"))

	if not success then
		MB.L:error("LUA decoding error: " .. tostring(data))
		return false
	end

	if not data or not areMacrosValid(data) then
		return false
	end

	local playerStore = self.store[getPlayerId()]
	playerStore.Macros = data.Macros
	playerStore.MacrosOrder = data.MacrosOrder
	self.Macros = data.Macros
	self.MacrosOrder = data.MacrosOrder

	self:sync()
	return true
end
