local mod = DBM:NewMod(2914, "DBM-Party-Midnight", 10, 1329)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = DBM:GetTOC() >= 120200
mod:SetEncounterID(3554)
mod:SetZone(3062)

mod:RegisterCombat("combat")

--local specWarnRuptureSpires		= mod:NewSpecialWarningCount(1323219, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnReverberatingSmash	= mod:NewSpecialWarningCount(1323499, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnChargedQuake		= mod:NewSpecialWarningCount(1323664, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnAzeriteBastion		= mod:NewSpecialWarningCount(1323684, nil, nil, nil, 2, 2, nil, nil, "placeholder")--Mythic only

--Likely primary timers
--local timerRuptureSpiresCD		= mod:NewCDCountTimer(20.5, 1323219, nil, nil, nil, 3, nil, DBM_COMMON_L.IMPORTANT_ICON)
--local timerReverberatingSmashCD	= mod:NewCDCountTimer(20.5, 1323499, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
--local timerChargedQuakeCD			= mod:NewCDCountTimer(20.5, 1323664, nil, nil, nil, 3)

--Likely secondary timers
--local timerAzeriteBastionCD		= mod:NewCDCountTimer(20.5, 1323684, nil, nil, nil, 3, nil, DBM_COMMON_L.MYTHIC_ICON..DBM_COMMON_L.IMPORTANT_ICON)--Mythic only

--mod:AddAuraSoundOption(1323527, true, 1323664, 1, 1, "placeholder", 2)--Resonating Quake (Charged Quake)
--mod:AddAuraSoundOption(1325205, true, 1325205, 1, 1, "placeholder", 2)--Resonating Echo (Triggered by: Reverberating Smash, Charged Quake)
--mod:AddAuraSoundOption(1330206, true, 1330206, 1, 1, "placeholder", 2)--Shape Azerite

--local badStateDetected = false

--[[
---@param self DBMMod
---@param dontSetAlerts boolean?
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		--specWarnRuptureSpires:SetAlert(1134, "placeholder", 2, 2)
		--specWarnReverberatingSmash:SetAlert(1135, "placeholder", 2, 2)
		--specWarnChargedQuake:SetAlert(1136, "placeholder", 2, 2)
		--specWarnAzeriteBastion:SetAlert(1137, "placeholder", 2, 2)
	end
	--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	--Likely primary timers
	--timerRuptureSpiresCD:SetTimeline(1134, onlyColor)
	--timerReverberatingSmashCD:SetTimeline(1135, onlyColor)
	--timerChargedQuakeCD:SetTimeline(1136, onlyColor)

	--Likely secondary timers
	--timerAzeriteBastionCD:SetTimeline(1137, onlyColor)
end
--]]
