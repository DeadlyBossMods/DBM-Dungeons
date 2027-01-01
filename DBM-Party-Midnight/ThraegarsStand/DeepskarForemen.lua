local mod = DBM:NewMod(2913, "DBM-Party-Midnight", 10, 1329)

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = DBM:GetTOC() >= 120200
mod:SetEncounterID(3553)
mod:SetZone(3062)

mod:RegisterCombat("combat")

--local warnStoneStorm				= mod:Warning({type = "count", spellId = 1319664, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local warnFracturingWreckingBall	= mod:Warning({type = "count", spellId = 1310995, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local warnHeadSmash				= mod:Warning({type = "count", spellId = 1319952, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local warnExcavatingTremor		= mod:Warning({type = "count", spellId = 1319991, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local warnDiggingForTreasure		= mod:Warning({type = "count", spellId = 1324932, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})
--local warnShinyShakedown			= mod:Warning({type = "count", spellId = 1320215, color = 2, special = true, voiceVersion = 2, voice = "placeholder"})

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
		--warnStoneStorm:SetAlert(1052, "placeholder", 2, 2)
		--warnFracturingWreckingBall:SetAlert(1053, "placeholder", 2, 2)
		--warnHeadSmash:SetAlert(1054, "placeholder", 2, 2)
		--warnExcavatingTremor:SetAlert(1055, "placeholder", 2, 2)
		--warnDiggingForTreasure:SetAlert(1148, "placeholder", 2, 2)
		--warnShinyShakedown:SetAlert(1149, "placeholder", 2, 2)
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
