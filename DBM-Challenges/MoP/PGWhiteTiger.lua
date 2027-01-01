local mod	= DBM:NewMod("d640", "DBM-Challenges", 4, nil, function(t)
	return string.match(t, "[^:]+:%s?(.*)")
end)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod.noStatistics = true

--mod:RegisterCombat("scenario", 1148)

mod:RegisterEvents(
	"SCENARIO_UPDATE"
)

--Tank
----Adds spawning
local warnRipperTank		= mod:Warning({type = "spell", spellId = 144084, color = 1, optionDefault = false, legacyOption = "announce144084spell"})--145408 is healer version of mob
local warnFlamecallerTank	= mod:Warning({type = "spell", spellId = 144091, color = 1, legacyOption = "announce144091spell"})--145401 is healer version of mob
local warnWindGuard			= mod:Warning({type = "spell", spellId = 144087, color = 2, legacyOption = "announce144087spell"})
local warnConquerorTank		= mod:Warning({type = "spell", spellId = 144088, color = 2, legacyOption = "announce144088spell"})--145409 is healer version of mob
----Other Stuff
local warnPyroBlast			= mod:Warning({type = "cast", spellId = 147601, color = 2, castTime = 3, legacyOption = "announce147601cast"})--Tooltip says 2 but it actually has 3 sec cast
local warnEnrage			= mod:Warning({type = "target", spellId = 144404, color = 2, legacyOption = "announce144404target"})
--Damager
local warnAmberGlobule		= mod:Warning({type = "spell", spellId = 142189, color = 3, voiceVersion = 2, voice = "watchorb"})
local warnHealIllusion		= mod:Warning({type = "cast", spellId = 142238, color = 3, legacyOption = "announce142238cast"})
--Healer
local warnStinger			= mod:Warning({type = "spell", spellId = 145198, color = 2, legacyOption = "announce145198spell"})
local warnSonicBlast		= mod:Warning({type = "spell", spellId = 145200, color = 2, legacyOption = "announce145200spell"})
local warnAquaBomb			= mod:Warning({type = "target", spellId = 145206, color = 2, voiceVersion = 2, voice = "targetchange"})
local warnBurrow			= mod:Warning({type = "target", spellId = 145260, color = 1, legacyOption = "announce145260target"})

--Tank
local warnPyroBlastInterrupt		= mod:Warning({type = "interrupt", spellId = 147601, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn147601interrupt"})
local warnInvokeLava	= mod:Warning({type = "spell", spellId = 144374, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn144374spell"})
local warnInvokeLavaSIS	= mod:Warning({type = "move", spellId = 144383, color = 1, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn144383move"})
local warnWindBlast		= mod:Warning({type = "spell", spellId = 144106, color = 2, special = true, voiceVersion = 2, voice = "carefly", legacyOption = "SpecWarn144106spell"})
local warnAmbusher		= mod:Warning({type = "switch", spellId = 144086, color = 1, special = true, voiceVersion = 2, voice = "targetchange", legacyOption = "SpecWarn144086switch"})
local warnPowerfulSlam	= mod:Warning({type = "move", spellId = 144401, color = 1, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn144401move"})
--Damager
local warnHealIllusionInterrupt	= mod:Warning({type = "interrupt", spellId = 142238, color = 1, special = true, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn142238interrupt"})
local warnBanshee		= mod:Warning({type = "switch", spellId = 142838, color = 1, special = true, voiceVersion = 2, voice = "targetchange", legacyOption = "SpecWarn142838switch"})
--Healer
local warnStingerSwitch		= mod:Warning({type = "switch", spellId = 145198, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "targetchange", legacyOption = "SpecWarn145198switch"})
local warnSonicBlastInterrupt	= mod:Warning({type = "interrupt", spellId = 145200, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn145200interrupt"})--have to be pretty damn fast to interrupt this, off by default and for the very skilled mainly

--Tank
local timerWindBlastCD		= mod:NewCDNPTimer(17.7, 144106, nil, nil, nil, 5)
local timerPowerfulSlamCD	= mod:NewCDNPTimer(14.5, 144401, nil, nil, nil, 3)--15-17sec variation.
--Damager
local timerAmberGlobCD		= mod:NewCDNPTimer(8.5, 142189, nil, nil, nil, 5)--Now off by default do to spam
local timerHealIllusionCD	= mod:NewCDNPTimer(17, 142238, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
--Healer
local timerAquaBombCD		= mod:NewCDNPTimer(12, 145206, nil, false, nil, 5)--12-22 second variation? off by default do to this
--local timerSonicBlastCD		= mod:NewCDNPTimer(6, 145200, nil, nil, nil, 2)--3-11sec variation?

local started = false

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 147601 then
		if (warnPyroBlastInterrupt.option and self.Options[warnPyroBlastInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnPyroBlastInterrupt:Show(args.sourceName)
			warnPyroBlastInterrupt:Play("kickcast")
		elseif self:AntiSpam(1.5, 1) then
			warnPyroBlast:Show()
		end
	elseif spellId == 144374 and self:AntiSpam(1.5, 2) then
		warnInvokeLava:Show()
		warnInvokeLava:Play("watchstep")
	elseif spellId == 144106 then
		if self:AntiSpam(1.5, 3) then
			warnWindBlast:Show()
			warnWindBlast:Play("carefly")
		end
		timerWindBlastCD:Start(nil, args.sourceGUID)
	elseif spellId == 144401 then
		if self:AntiSpam(1.5, 4) then
			warnPowerfulSlam:Show()
			warnPowerfulSlam:Play("shockwave")
		end
		timerPowerfulSlamCD:Start(nil, args.sourceGUID)
	elseif spellId == 142189 then
		if warnAmberGlobule:IsSpecial() or self:AntiSpam(1.5, 5) then
			warnAmberGlobule:Show()
			warnAmberGlobule:Play("watchorb")
		end
		timerAmberGlobCD:Start(args.sourceGUID)
	elseif spellId == 142238 then
		timerHealIllusionCD:Start(nil, args.sourceGUID)
		if (warnHealIllusionInterrupt.option and self.Options[warnHealIllusionInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnHealIllusionInterrupt:Show(args.sourceName)
			warnHealIllusionInterrupt:Play("kickcast")
		elseif self:AntiSpam(1.5, 6) then
			warnHealIllusion:Show()
		end
	elseif spellId == 145200 then
		if (warnSonicBlastInterrupt.option and self.Options[warnSonicBlastInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnSonicBlastInterrupt:Show(args.sourceName)
			warnSonicBlastInterrupt:Play("kickcast")
		elseif self:AntiSpam(1.5, 7) then
			warnSonicBlast:Show()
		end
--		timerSonicBlastCD:Start(nil, args.sourceGUID)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 144383 and args:IsPlayer() and self:AntiSpam(1.5, 1) then
		warnInvokeLavaSIS:Show()
		warnInvokeLavaSIS:Play("runaway")
	elseif spellId == 144404 then
		warnEnrage:Show(args.destName)
	elseif spellId == 145206 then
		warnAquaBomb:CombinedShow(0.5, args.destName)
		warnAquaBomb:ScheduleVoice(0.5, "targetchange")
		timerAquaBombCD:Start(nil, args.sourceGUID)
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

--[[
--new Damager adds (at this time not worth adding that i can see. They don't spawn mid round like tank ones, they all spawn at wave start)
"<41.9 18:54:22> [CLEU] SPELL_CAST_SUCCESS#false#0xF131159C00001436#Large Illusionary Amber-Weaver#2632#0##nil#-2147483648#-2147483648#142835#Illusionary Amber-Weaver#1", -- [273]
"<41.9 18:54:22> [CLEU] SPELL_CAST_SUCCESS#false#0xF13116F600001437#Large Illusionary Banana-Tosser#2632#0##nil#-2147483648#-2147483648#142839#Illusionary Banana-Tosser#1", -- [274]
"<76.9 18:54:57> [CLEU] SPELL_CAST_SUCCESS#false#0xF13115A400001499#Small Illusionary Mystic#2632#0##nil#-2147483648#-2147483648#142833#Illusionary Mystic#1", -- [569]
--New Healer Adds
"<48.7 18:00:50> [CLEU] SPELL_CAST_SUCCESS#false#0xF1311A90000005B9#Small Illusionary Ripper#2632#0##nil#-2147483648#-2147483648#145408#Illusionary Ripper#1", -- [1183]
"<3.6 18:00:05> [CLEU] SPELL_CAST_SUCCESS#false#0xF1311A960000057D#Small Illusionary Hive-Singer#2632#0##nil#-2147483648#-2147483648#145198#Illusionary Hive-Singer#1", -- [96]
"<3.6 18:00:05> [CLEU] SPELL_CAST_SUCCESS#false#0xF1311A980000057E#Small Illusionary Aqualyte#2632#0##nil#-2147483648#-2147483648#145204#Illusionary Aqualyte#1", -- [97]
"<48.7 18:00:50> [CLEU] SPELL_CAST_SUCCESS#false#0xF1311AC2000005B8#Unknown#2632#0##nil#-2147483648#-2147483648#145258#Illusionary Tunneler#1", -- [1182]
"<208.5 18:03:30> [CLEU] SPELL_CAST_SUCCESS#false#0xF1311A9400000647#Unknown#2632#0##nil#-2147483648#-2147483648#145409#Illusionary Conqueror#1", -- [5867]
"<328.4 18:05:29> [CLEU] SPELL_CAST_SUCCESS#false#0xF1311A93000006C8#Large Illusionary Flamecaller#2632#0##nil#-2147483648#-2147483648#145401#Illusionary Flamecaller#1", -- [9132]
--]]
function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 144084 and self:AntiSpam(2, 4) then
		warnRipperTank:Show()
	elseif spellId == 144088 and self:AntiSpam(2, 8) then
		warnConquerorTank:Show()
	elseif spellId == 144086 and self:AntiSpam(2, 9) then
		warnAmbusher:Show()
		warnAmbusher:Play("targetchange")
	elseif spellId == 144087 and self:AntiSpam(2, 10) then
		warnWindGuard:Show()
	elseif spellId == 145260 and self:AntiSpam(2, 11) then
		warnBurrow:Show(args.destName)
	elseif spellId == 142838 and self:AntiSpam(2, 12) then
		warnBanshee:Show()
		warnBanshee:Play("targetchange")
	elseif spellId == 144091 and self:AntiSpam(2, 13) then
		warnFlamecallerTank:Show()
	elseif spellId == 145198 and self:AntiSpam(2, 14) then
		if (warnStingerSwitch.option and self.Options[warnStingerSwitch.option]) then
			warnStingerSwitch:Show()
			warnStingerSwitch:Play("targetchange")
		else
			warnStinger:Show()
		end
	end
end

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 71076 or cid == 71069 then--Illusionary Mystic
		timerHealIllusionCD:Cancel(args.destGUID)
	elseif cid == 71077 or cid == 71068 then--Illusionary Amber-Weave
		timerAmberGlobCD:Cancel(args.destGUID)
	elseif cid == 71834 or cid == 71833 then--Illusionary Wind-Guard
		timerWindBlastCD:Cancel(args.destGUID)
	elseif cid == 71842 or cid == 71841 then--Illusionary Conqueror (Tank version of mob)
		timerPowerfulSlamCD:Cancel(args.destGUID)
	elseif cid == 72344 or cid == 72346 then--Illusionary Aqualyte
		timerAquaBombCD:Cancel(args.destGUID)
	elseif cid == 72342 or cid == 72343 then--Illusionary Hive-Singer
--		timerSonicBlastCD:Cancel(args.destGUID)
	end
end

function mod:SCENARIO_UPDATE()
	local diffID = C_Scenario.GetProvingGroundsInfo()--, currWave, maxWave, duration
	if diffID > 0 then
		if not started then
			started = true
			self:RegisterShortTermEvents(
				"SPELL_CAST_START 147601 144374 144106 144401 142189 142238 145200",
				"SPELL_AURA_APPLIED 144383 144404 145206",
				"SPELL_AURA_APPLIED_DOSE 144383",
				"SPELL_CAST_SUCCESS 144084 144091 144088 144086 144087 145260 142838 145198",
				"UNIT_DIED",
				"CHAT_MSG_WHISPER",
				"CHAT_MSG_BN_WHISPER"
			)
		end
	elseif started then
		started = false
		self:UnregisterShortTermEvents()
	end
end

do
	local mode = {
		[1] = L.Bronze,
		[2] = L.Silver,
		[3] = L.Gold,
		[4] = L.Endless,
	}
	function mod:CHAT_MSG_WHISPER(msg, name, _, _, _, status)
		if not self:IsRestricted() and DBM.Options.AutoRespond and started then
			if status ~= "GM" then--Filter GMs
				name = Ambiguate(name, "none")
				local diffID, currWave = C_Scenario.GetProvingGroundsInfo()--, maxWave, duration
				local message = L.ReplyWhisper:format(UnitName("player"), mode[diffID], currWave)
				if msg == "status" then
					SendChatMessage(message, "WHISPER", nil, name)
				elseif self:AntiSpam(20, name) then--If not "status" then auto respond only once per 20 seconds per person.
					SendChatMessage(message, "WHISPER", nil, name)
				end
			end
		end
	end
	function mod:CHAT_MSG_BN_WHISPER(_, ...)
		if not self:IsRestricted() and DBM.Options.AutoRespond and started then
			local presenceId = select(12, ...)
			local diffID, currWave = C_Scenario.GetProvingGroundsInfo()--, maxWave, duration
			local message = L.ReplyWhisper:format(UnitName("player"), mode[diffID], currWave)
			BNSendWhisper(presenceId, message)
		end
	end
end
