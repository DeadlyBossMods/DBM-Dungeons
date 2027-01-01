local mod	= DBM:NewMod(2400, "DBM-Party-Shadowlands", 3, 1184)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(164567)
mod:SetEncounterID(2397)
mod:SetHotfixNoticeRev(20240808000000)
--mod:SetMinSyncRevision(20230922000000)
mod:SetZone(2290)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 321006 323059 323137",
	"SPELL_AURA_REMOVED 321006 323059",
	"SPELL_CAST_START 323057 323149 323137 328756 323138",
--	"SPELL_CAST_SUCCESS 323177",
	"SPELL_PERIODIC_DAMAGE 323250",
	"SPELL_PERIODIC_MISSED 323250"
--	"UNIT_SPELLCAST_SUCCEEDED boss1"
)

--TODO, change Embrace darkness to a reflect/stopattack warning if strat becomes to stop damage on boss during it
--TODO, timers still feel like a mess so two are disabled entirely until further data is available
--got to be more I can't see on WCL, need trancsriptor and more pull data
--[[
(ability.id = 323149 or ability.id = 323137 or ability.id = 328756 or ability.id = 323138) and type = "begincast"
 or ability.id = 323177 and type = "cast"
 or ability.id = 321006 or ability.id = 323059
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
 --]]
--Phases
local warnSoulShackle					= mod:Warning({type = "target", spellId = 321005, color = 2, noFilter = true, legacyOption = "announce321005target"})
local warnDromansWrath					= mod:Warning({type = "target", spellId = 323059, color = 0, noFilter = true, legacyOption = "announce323059target"})

--Boss
local warnSpiritBolt				= mod:Warning({type = "interrupt", spellId = 323057, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn323057interrupt"})
local warnEmbraceDarkness			= mod:Warning({type = "spell", spellId = 323149, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn323149spell"})
local warnRepulsiveVisage			= mod:Warning({type = "spell", spellId = 328756, color = 2, special = true, voiceVersion = 2, voice = "fearsoon", legacyOption = "SpecWarn328756spell"})
--Droman Oulfarran
local warnBewilderingPollen			= mod:Warning({type = "dodgecount", spellId = 323137, color = 1, special = true, optionDefault = "Tank", voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn323137dodgecount"})
local warnBewilderingPollenDispel	= mod:Warning({type = "dispel", spellId = 323137, color = 1, special = true, optionDefault = false, optionVersion = 2, voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn323137dispel2"})--Off by default
local warnTearsoftheForrest			= mod:Warning({type = "dodge", spellId = 323177, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn323177dodge"})
local warnGTFO						= mod:Warning({type = "gtfo", spellId = 323250, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn323250gtfo"})

--Phases
--local timerEmbraceDarknessCD			= mod:NewCDTimer(66.7, 323149, nil, nil, nil, 2, nil, DBM_COMMON_L.HEALER_ICON)
--local timerRepulsiveVisageCD			= mod:NewCDTimer(15.8, 328756, nil, nil, nil, 2, nil, DBM_COMMON_L.MAGIC_ICON)
--Droman Oulfarran
local timerBewilderingPollenCD			= mod:NewCDCountTimer(14.5, 323137, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)--14.5-25, unsure if spellqueue causes the variation or just inconsistent energy rates
local timerTearsoftheForestCD			= mod:NewVarCountTimer("v20.3-25", 323177, nil, nil, nil, 3)--20.3-25, unsure if spellqueue causes the variation or just inconsistent energy rates
local timerDromansWrath					= mod:NewBuffActiveTimer(15, 323059, nil, nil, nil, 6)

mod.vb.pollenCount = 0
mod.vb.tearsCount = 0

function mod:OnCombatStart(delay)
	self.vb.pollenCount = 0
	self.vb.tearsCount = 0
	--First soul shackle doesn't always appears in combat log on engage after ENCOUNTER_START
	if self:AntiSpam(3, 1) then
		timerBewilderingPollenCD:Start(7.3, 1)
		--Recheck force compliance/tears on live
		timerTearsoftheForestCD:Start(12, 1)--12-20
	end
--	timerEmbraceDarknessCD:Start(35-delay)--35-41
--	timerRepulsiveVisageCD:Start(44.7-delay)--44.7-46?
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 323057 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnSpiritBolt:Show(args.sourceName)
			warnSpiritBolt:Play("kickcast")
		end
	elseif spellId == 323149 then
		warnEmbraceDarkness:Show()
		warnEmbraceDarkness:Play("aesoon")
	elseif spellId == 323137 then
		self.vb.pollenCount = self.vb.pollenCount + 1
		warnBewilderingPollen:Show(self.vb.pollenCount)
		warnBewilderingPollen:Play("frontal")
		timerBewilderingPollenCD:Start(nil, self.vb.pollenCount+1)
	elseif spellId == 328756 then
		warnRepulsiveVisage:Show()
		warnRepulsiveVisage:Play("fearsoon")
		--timerRepulsiveVisageCD:Start()
	elseif spellId == 323138 then--Forced Compliance
		self.vb.tearsCount = self.vb.tearsCount + 1
		warnTearsoftheForrest:Schedule(1, self.vb.tearsCount)
		warnTearsoftheForrest:ScheduleVoice(1, "watchstep")
		timerTearsoftheForestCD:Start(nil, self.vb.tearsCount+1)
	end
end

--[[
function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 323177 then--Tears of forrest actual cast

	end
end
--]]

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 321006 then
		warnSoulShackle:Show(args.destName)
		--Droman
		if self:AntiSpam(3, 1) then
			timerBewilderingPollenCD:Start(7.3, self.vb.pollenCount+1)
			timerTearsoftheForestCD:Start("v12.6-17", self.vb.tearsCount+1)
			--timerEmbraceDarknessCD(35.1)--35.1-39.9
			if self:IsMythic() then
				--timerRepulsiveVisageCD:Start(55.8)
			end
		end
	elseif spellId == 323059 then
		warnDromansWrath:Show(args.destName)
		timerDromansWrath:Start(15)
		--Boss
		--timerEmbraceDarknessCD:Stop()
		--timerRepulsiveVisageCD:Stop()
		--Droman
		timerBewilderingPollenCD:Stop()
		timerTearsoftheForestCD:Stop()
	elseif spellId == 323137 and self:CheckDispelFilter("magic") then
		warnBewilderingPollenDispel:CombinedShow(0.3, args.destName)
		warnBewilderingPollenDispel:ScheduleVoice(0.3, "helpdispel")
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 321006 then
		timerBewilderingPollenCD:Stop()
		timerTearsoftheForestCD:Stop()
	elseif spellId == 323059 then
		timerDromansWrath:Stop()
		--Boss (if they reset)
		--Probably not right
		--timerEmbraceDarknessCD:Start(35.7)--35-40
		--timerRepulsiveVisageCD:Start(32.3)--32-37
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if spellId == 323250 and destGUID == UnitGUID("player") and self:AntiSpam(3, 2) then
		warnGTFO:Show(spellName)
		warnGTFO:Play("watchfeet")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE

--[[
function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 257453  then

	end
end
--]]
