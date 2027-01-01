local mod = DBM:NewMod(2915, "DBM-Party-Midnight", 10, 1329)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = DBM:GetTOC() >= 120200
mod:SetEncounterID(3555)
mod:SetZone(3062)

mod:RegisterCombat("combat")

--local warnMassacre			= mod:Warning({type = "count", spellId = 1321503, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local warnImpale				= mod:Warning({type = "count", spellId = 1321321, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local warnTitanicBola			= mod:Warning({type = "count", spellId = 1321866, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local warnTitanCaltrops		= mod:Warning({type = "count", spellId = 1331567, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})--Mythic only

--Likely primary timers
--local timerMassacreCD				= mod:NewCDCountTimer(20.5, 1321503, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
--local timerImpaleCD				= mod:NewCDCountTimer(20.5, 1321321, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
--local timerTitanicBolaCD			= mod:NewCDCountTimer(20.5, 1321866, nil, nil, nil, 3)
--local timerTitanCaltropsCD		= mod:NewCDCountTimer(20.5, 1331567, nil, nil, nil, 3, nil, DBM_COMMON_L.MYTHIC_ICON)--Mythic only

--mod:AddAuraSoundOption(1321415, true, 1321321, 1, 1, "placeholder", 2)--Crushing Leap (Impale)
--mod:AddAuraSoundOption(1321373, true, 1321321, 1, 1, "placeholder", 2)--Impaled (Impale)
--mod:AddAuraSoundOption(1322335, true, 1321503, 1, 1, "placeholder", 2)--Thrill of Battle (Massacre)
--mod:AddAuraSoundOption(1322376, true, 1321321, 1, 1, "placeholder", 2)--Thraegar Remains (Impale)
--mod:AddAuraSoundOption({1322577, 1322549}, true, 1322577, 1, 1, "placeholder", 2)--Venerating Reprisal
--mod:AddAuraSoundOption(1322580, true, 1322577, 1, 1, "placeholder", 2)--Titanic Radiation (Venerating Reprisal)

--local badStateDetected = false

--[[
---@param self DBMMod
---@param dontSetAlerts boolean?
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		--warnMassacre:SetAlert(1123, "placeholder", 2, 2)
		--warnImpale:SetAlert(1124, "placeholder", 2, 2)
		--warnTitanicBola:SetAlert(1125, "placeholder", 2, 2)
		--warnTitanCaltrops:SetAlert(1241, "placeholder", 2, 2)
	end
	--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	--Likely primary timers
	--timerMassacreCD:SetTimeline(1123, onlyColor)
	--timerImpaleCD:SetTimeline(1124, onlyColor)
	--timerTitanicBolaCD:SetTimeline(1125, onlyColor)
	--timerTitanCaltropsCD:SetTimeline(1241, onlyColor)
end
--]]
