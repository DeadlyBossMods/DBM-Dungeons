local mod = DBM:NewMod(2913, "DBM-Party-Midnight", 10, 1329)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = DBM:GetTOC() >= 120200
mod:SetEncounterID(3553)
mod:SetZone(3062)

mod:RegisterCombat("combat")

--local specWarnStoneStorm				= mod:NewSpecialWarningCount(1319664, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnFracturingWreckingBall	= mod:NewSpecialWarningCount(1310995, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnHeadSmash				= mod:NewSpecialWarningCount(1319952, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnExcavatingTremor		= mod:NewSpecialWarningCount(1319991, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnDiggingForTreasure		= mod:NewSpecialWarningCount(1324932, nil, nil, nil, 2, 2, nil, nil, "placeholder")
--local specWarnShinyShakedown			= mod:NewSpecialWarningCount(1320215, nil, nil, nil, 2, 2, nil, nil, "placeholder")

--Likely primary timers
--local timerStoneStormCD				= mod:NewCDCountTimer(20.5, 1319664, nil, nil, nil, 3)
--local timerFracturingWreckingBallCD	= mod:NewCDCountTimer(20.5, 1310995, nil, nil, nil, 3)
--local timerExcavatingTremorCD			= mod:NewCDCountTimer(20.5, 1319991, nil, nil, nil, 3)
--local timerDiggingForTreasureCD		= mod:NewCDCountTimer(20.5, 1324932, nil, nil, nil, 3)
--local timerShinyShakedownCD			= mod:NewCDCountTimer(20.5, 1320215, nil, nil, nil, 3)

--Uncertain timer candidates
--local timerHeadSmashCD				= mod:NewCDCountTimer(20.5, 1319952, nil, nil, nil, 3)

--mod:AddAuraSoundOption(1320648, true, 1324932, 1, 1, "placeholder", 2)--Lustrous Azerite (Digging for Treasure)
--mod:AddAuraSoundOption(1320717, true, 1320578, 1, 1, "placeholder", 2)--Lustrous Strength (Shiny is Miney)
--mod:AddAuraSoundOption(1320578, true, 1320578, 1, 1, "placeholder", 2)--Shiny is Miney
--mod:AddAuraSoundOption(1330726, true, 1324932, 1, 1, "placeholder", 2)--Earthen Scrap (Digging for Treasure)
--mod:AddAuraSoundOption(1335097, true, 1335097, 1, 1, "placeholder", 2)--Unsupervised Tantrum
--mod:AddAuraSoundOption(1335104, true, 1335104, 1, 1, "placeholder", 2)--Stone Quake

--local badStateDetected = false

--[[
---@param self DBMMod
---@param dontSetAlerts boolean?
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		--specWarnStoneStorm:SetAlert(1052, "placeholder", 2, 2)
		--specWarnFracturingWreckingBall:SetAlert(1053, "placeholder", 2, 2)
		--specWarnHeadSmash:SetAlert(1054, "placeholder", 2, 2)
		--specWarnExcavatingTremor:SetAlert(1055, "placeholder", 2, 2)
		--specWarnDiggingForTreasure:SetAlert(1148, "placeholder", 2, 2)
		--specWarnShinyShakedown:SetAlert(1149, "placeholder", 2, 2)
	end
	--local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	--Likely primary timers
	--timerStoneStormCD:SetTimeline(1052, onlyColor)
	--timerFracturingWreckingBallCD:SetTimeline(1053, onlyColor)
	--timerExcavatingTremorCD:SetTimeline(1055, onlyColor)
	--timerDiggingForTreasureCD:SetTimeline(1148, onlyColor)
	--timerShinyShakedownCD:SetTimeline(1149, onlyColor)

	--Uncertain timer candidates
	--timerHeadSmashCD:SetTimeline(1054, onlyColor)
end
--]]
