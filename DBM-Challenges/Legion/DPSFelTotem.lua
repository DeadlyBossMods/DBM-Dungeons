local mod	= DBM:NewMod("ArtifactFelTotem", "DBM-Challenges", 3)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,timewalker"

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(117230, 117484)--Tugar, Jormog
mod:SetEncounterID(3599)
mod:SetBossHPInfoToHighest()
mod.soloChallenge = true

mod:RegisterCombat("combat")
mod:SetReCombatTime(20, 5)--Basically killing of recombat restriction. mage tower lets you spam retry, we want the mod to let you

if DBM:IsRestricted() then
	--Regular Warnings
	--local warnFelShock			= mod:Warning({type = "spell", spellId = 242730, color = 1, optionDefault = false})
	--local warnRupture				= mod:Warning({type = "spell", spellId = 241664, color = 1})
	--local warnScale				= mod:Warning({type = "stack", spellId = 238471, color = 1})

	--Special Warnings
	--local warnSonicScream		= mod:Warning({type = "stopcast", spellId = 241687, color = 1, special = true, voiceVersion = 2, voice = "stopcast"})
	--local warnEarthquake		= mod:Warning({type = "spell", spellId = 237950, color = 2, special = true, voiceVersion = 2, voice = "aesoon"})
	--local warnCharge			= mod:Warning({type = "you", spellId = 100, color = 1, special = true, voiceVersion = 2, voice = "chargemove"})
	--local warnFelSurge		= mod:Warning({type = "spell", spellId = 242496, color = 1, special = true, voiceVersion = 2, voice = "stunsoon"})
	--local warnFelBurst		= mod:Warning({type = "spell", spellId = 242733, color = 1, special = true, voiceVersion = 2, voice = "crowdcontrol"})

	--local timerEarthquakeCD		= mod:NewCDCountTimer(0, 237950, nil, nil, nil, 2)
	--local timerFelSurgeCD			= mod:NewCDCountTimer(0, 242496, nil, nil, nil, 3)
	--local timerFelRuptureCD		= mod:NewCDCountTimer(0, 241664, nil, nil, nil, 3)
	--local timerFelBurstCD			= mod:NewCDCountTimer(0, 242733, nil, nil, nil, 3)
	local badStateDetected = false
	local function setFallback(self, dontSetAlerts)
		if not dontSetAlerts then
			--warnSonicScream:SetAlert(0, "stopcast", 2)
			--warnEarthquake:SetAlert(0, "aesoon", 2)
			--warnCharge:SetAlert(0, "chargemove", 2)
			--warnFelSurge:SetAlert(0, "stunsoon", 2)
			--warnFelBurst:SetAlert(0, "crowdcontrol", 2)
		end
		local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
		--timerEarthquakeCD:SetTimeline(0, onlyColor)
		--timerFelSurgeCD:SetTimeline(0, onlyColor)
		--timerFelRuptureCD:SetTimeline(0, onlyColor)
		--timerFelBurstCD:SetTimeline(0, onlyColor)
	end

	function mod:OnLimitedCombatStart()
		self:TLCountReset()
		badStateDetected = true
		if DBM.Options.HardcodedTimer and not badStateDetected then
			self:IgnoreBlizzardAPI()
			self:RegisterShortTermEvents("ENCOUNTER_TIMELINE_EVENT_ADDED", "ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED")
			setFallback(self, true)
		else
			setFallback(self)
		end
	end

	function mod:OnCombatEnd()
		self:TLCountReset()
		self:UnregisterShortTermEvents()
	end

	function mod:ENCOUNTER_TIMELINE_EVENT_ADDED(eventInfo)
		--Timeline routing will be added after event durations are verified.
	end

	function mod:ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED(eventID)
		--Timeline completion handling will be added with the event routing.
	end
else
	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 241687 242496 242733",
		"SPELL_AURA_REMOVED 238471",
		"SPELL_AURA_REMOVED_DOSE 238471",
		"SPELL_CAST_SUCCESS 242730 237950",
		"UNIT_DIED",
		"UNIT_SPELLCAST_SUCCEEDED boss1 boss2 boss3 boss4 boss5",--need all 5?
		"CHAT_MSG_MONSTER_EMOTE"
	)
	--Notes:
	--TODO, all. mapids, mob iDs, win event to stop timers (currently only death event stops them)
	--Damage (Fel Totem Fall)
	--  ["241687-Sonic Scream"] = "pull:33.8, 48.6, 17.0, 41.3, 15.7, 45.1, 17.0, 43.7, 19.2",
	--  ["242733-Fel Burst"] = "pull:30.2, 23.1, 21.9, 20.7, 19.4, 18.2, 18.2, 23.1, 15.8, 15.8, 14.6, 13.4, 13.4, 12.2, 12.1, 10.9, 12.1, 13.4, 10.9"

	--Regular Warnings
	local warnFelShock			= mod:Warning({type = "spell", spellId = 242730, color = 1, optionDefault = false, legacyOption = "announce242730spell"})
	local warnRupture			= mod:Warning({type = "spell", spellId = 241664, color = 1, legacyOption = "announce241664spell"})
	local warnScale				= mod:Warning({type = "stack", spellId = 238471, color = 1, legacyOption = "announce238471stack"})

	--Special Warnings
	local warnSonicScream	= mod:Warning({type = "stopcast", spellId = 241687, color = 1, special = true, voiceVersion = 2, voice = "stopcast", legacyOption = "SpecWarn241687cast"})
	local warnEarthquake	= mod:Warning({type = "spell", spellId = 237950, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn237950spell"})
	local warnCharge		= mod:Warning({type = "you", spellId = 100, color = 1, special = true, voiceVersion = 2, voice = "chargemove", legacyOption = "SpecWarn100you"})--Not real spell ID, but closest match
	local warnFelSurge		= mod:Warning({type = "spell", spellId = 242496, color = 1, special = true, voiceVersion = 2, voice = "stunsoon", legacyOption = "SpecWarn242496spell"})
	local warnFelBurst		= mod:Warning({type = "spell", spellId = 242733, color = 1, special = true, voiceVersion = 2, voice = "crowdcontrol", legacyOption = "SpecWarn242733spell"})

	local timerEarthquakeCD		= mod:NewNextTimer(60, 237950, nil, nil, nil, 2)
	local timerFelSurgeCD		= mod:NewCDTimer(25, 242496, nil, nil, nil, 3)--25-33
	local timerFelRuptureCD		= mod:NewCDTimer(10.9, 241664, nil, nil, nil, 3)--10.9-13.4
	local timerFelBurstCD		= mod:NewCDCountTimer(10.9, 242733, nil, nil, nil, 3)--HIGHLY variable

	--[[
	["242733-Fel Burst"] = "pull:40.2, 23.1, 21.8, 20.7, 21.9, 18.2, 17.7, 19.2, 15.4, 15.8, 14.6, 23.1, 13.3, 12.1, 12.1, 24.3, 10.9, 12.1, 12.1, 19.4",
	["242733-Fel Burst"] = "pull:19.0, 23.1, 21.9, 20.6, 20.7, 19.5, 18.2, 24.3, 15.8, 15.8, 14.6, 17.0, 13.4, 12.1",
	["242733-Fel Burst"] = "pull:31.6, 23.0, 21.9, 21.8, 21.8, 18.2, 18.2, 24.3, 15.8, 17.0, 14.6, 15.8, 13.3, 12.1",
	["242733-Fel Burst"] = "pull:19.5, 23.1, 21.9, 20.7, 19.4, 18.2, 18.2, 29.2, 15.8, 17.0, 26.7, 14.6, 13.3",
	["242733-Fel Burst"] = "pull:22.4, 23.1, 21.9, 20.6, 21.9, 18.2, 19.4, 25.5, 15.8, 17.0, 29.2, 13.4, 14.6, 12.2, 22.3, 11.7, 10.9, 12.1, 24.3",
	["242733-Fel Burst"] = "pull:25.5, 23.1, 21.9, 21.9, 20.7, 18.2, 18.2, 25.5, 15.8, 15.8, 14.6, 15.8, 13.4",
	["242733-Fel Burst"] = "pull:21.4, 23.1, 21.8, 21.8, 20.6, 18.2, 18.2, 24.3, 15.8, 15.8, 14.0, 17.5, 13.3, 12.2, 12.2, 23.1, 13.4, 10.0, 13.1, 26.7, 10.9, 13.3",
	["242733-Fel Burst"] = "pull:30.2, 23.1, 21.9, 20.7, 19.4, 18.2, 18.2, 23.1, 15.8, 15.8, 14.6, 13.4, 13.4, 12.2, 12.1, 10.9, 12.1, 13.4, 10.9",
	--]]
	local felBurstTimers = {21.4, 23.1, 21.8, 20.6, 19.4, 18.2, 17.7, 19.2, 15.4, 15.8, 14.0, 13.4, 13.3, 12.2, 12.2, 11.7, 10.9, 10.0, 10.9, 19.4, 10.9, 13.3}
	local felburstCount = 0

	function mod:OnCombatStart(delay)
		felburstCount = 0
		timerFelRuptureCD:Start(7.5)
		timerEarthquakeCD:Start(20.5)
		timerFelSurgeCD:Start(62)--Correct place to do it?
	end

	function mod:SPELL_CAST_START(args)
		local spellId = args.spellId
		if spellId == 241687 then
			warnSonicScream:Show()
			warnSonicScream:Play("stopcast")
		elseif spellId == 242496 then--Fel Surge
			warnFelSurge:Show()
			warnFelSurge:Play("stunsoon")
			timerFelSurgeCD:Start()
		elseif spellId == 242733 then--Fel Burst (DPS)
			felburstCount = felburstCount + 1
			warnFelBurst:Show()
			warnFelBurst:Play("crowdcontrol")--CC based interrupts
			local timer = felBurstTimers[felburstCount+1]
			if timer and timer > 0 then
				timerFelBurstCD:Start(timer, felburstCount+1)
			end
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		local spellId = args.spellId
		if spellId == 237950 then
			warnEarthquake:Show()
			warnEarthquake:Play("aesoon")
			timerEarthquakeCD:Start()
		elseif spellId == 242730 then
			warnFelShock:Show()
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		local spellId = args.spellId
		if spellId == 238471 then
			local amount = args.amount or 0
			warnScale:Show(args.destName, amount)
		end
	end
	mod.SPELL_AURA_REMOVED_DOSE = mod.SPELL_AURA_REMOVED

	function mod:UNIT_DIED(args)
		if args.destGUID == UnitGUID("player") then--Solo scenario, a player death is a wipe
			DBM:EndCombat(self, true)
		end
		local cid = self:GetCIDFromGUID(args.destGUID)
		if cid == 117230 then--Tugar Bloodtotem (DPS Fel Totem Fall)
			timerEarthquakeCD:Stop()
			timerFelSurgeCD:Stop()
			timerFelRuptureCD:Stop()
		end
	end

	function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
		if spellId == 241664 then--Rupture
			warnRupture:Show()
			timerFelRuptureCD:Start()
		end
	end

	--"<53.75 21:03:46> [CHAT_MSG_MONSTER_EMOTE] |TInterface\\Icons\\spell_shaman_earthquake:20|t%s readies itself to charge!#Jormog the Behemoth###Kylistà##0#0##0#12#nil#0#false#false#false#false", -- [133]
	function mod:CHAT_MSG_MONSTER_EMOTE(msg)
		if msg:find("Interface\\Icons\\spell_shaman_earthquake") then
			warnCharge:Show()
			warnCharge:Play("chargemove")
		end
	end
end
