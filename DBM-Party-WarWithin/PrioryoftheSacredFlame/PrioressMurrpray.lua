local mod	= DBM:NewMod(2573, "DBM-Party-WarWithin", 2, 1267)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(207940)
mod:SetEncounterID(2848)
mod:SetHotfixNoticeRev(20240608000000)
--mod:SetMinSyncRevision(20211203000000)
mod:SetZone(2649)
--mod.respawnTime = 29
mod.sendMainBossGUID = true

mod:RegisterCombat("combat")

--NOTE: Holy Smite not worth adding with it's short cooldown. Spammy
--Custom Sounds on cast/cooldown expiring
mod:AddCustomAlertSoundOption(444608, true, 2)
mod:AddCustomAlertSoundOption(428169, true, 2)
mod:AddCustomAlertSoundOption(451605, true, 2)
mod:AddCustomAlertSoundOption(444546, true, 2)
--Custom timer colors, countdowns, and disables
mod:AddCustomTimerOptions(444608, true, 2, 0)
mod:AddCustomTimerOptions(428169, true, 2, 0)
mod:AddCustomTimerOptions(451605, true, 3, 0)
mod:AddCustomTimerOptions(444546, true, 3, 0)
--Custom Aura Sounds
--Could not find a private aura for Purifying Light
mod:AddAuraSoundOption(425556, true, 425556, 1, 2, "watchfeet", 8)--GTFO

function mod:OnLimitedCombatStart()
	self:EnableAlertOptions(444608, 534, "aesoon", 2)
	self:EnableAlertOptions(428169, 535, "turnaway", 2)
	self:EnableAlertOptions(451605, 536, "watchstep", 2)
	self:EnableAlertOptions(444546, 537, "watchstep", 2)--Generic but we can't get actual beam target

	self:EnableTimelineOptions(444608, 534)
	self:EnableTimelineOptions(428169, 535)
	self:EnableTimelineOptions(451605, 536)
	self:EnableTimelineOptions(444546, 537)

end

--[[
mod:RegisterEventsInCombat(
	"SPELL_CAST_START 444546 423539 451605 423536 444609 444608 428169",
	"SPELL_CAST_SUCCESS 423588",
	"SPELL_AURA_APPLIED 423588",
	"SPELL_AURA_REMOVED 423588",
	"SPELL_PERIODIC_DAMAGE 425556",
	"SPELL_PERIODIC_MISSED 425556",
	"RAID_BOSS_WHISPER"
)
--]]

--[[
(ability.id = 444546 or ability.id = 423539 or ability.id = 451605 or ability.id = 423536 or ability.id = 444609 or ability.id = 444608) and type = "begincast"
 or ability.id = 423588 and (type = "cast" or type = "applybuff" or type = "removebuff")
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
--]]
--[[
local warnBarrierofLight					= mod:Warning({type = "count", spellId = 423588, color = 2, legacyOption = "announce423588count"})
local warnPurifyingLight					= mod:Warning({type = "count", spellId = 444546, color = 1, legacyOption = "announce444546count"})--Precast
local warnPurifyingLightTargets				= mod:Warning({type = "target", spellId = 444546, color = 1, noFilter = true, legacyOption = "announce444546target"})--target like 6 seconds later

local warnEmbracetheLight				= mod:Warning({type = "interruptcount", spellId = 423664, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn423664interruptcount"})
local warnPurifyingLightYou				= mod:Warning({type = "you", spellId = 444546, color = 1, special = true, voiceVersion = 2, voice = "laserrun", legacyOption = "SpecWarn444546you"})
local yellPurifyingLight					= mod:NewYell(444546)
local warnInnerFire						= mod:Warning({type = "count", spellId = 423539, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn423539count"})
local warnHolyFlame						= mod:Warning({type = "dodgecount", spellId = 451606, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn451606dodgecount"})--451605 has no tooltip, debuff ID used for option key
local warnHolySmite						= mod:Warning({type = "interruptcount", spellId = 423536, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn423536interruptcount"})--Very short cooldown
local warnBlindingLight					= mod:Warning({type = "lookaway", spellId = 428169, color = 2, special = true, voiceVersion = 2, difficulty = 4, voice = "turnaway", legacyOption = "SpecWarn428169lookaway"})
local warnGTFO							= mod:Warning({type = "gtfo", spellId = 425556, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn425556gtfo"})

local timerPurifyingLightCD					= mod:NewVarCountTimer("v28.2-35.2", 444546, nil, nil, nil, 3)
local timerInnerFireCD						= mod:NewVarCountTimer("v21.8-25.5", 423539, nil, nil, nil, 2)
local timerHolyFlameCD						= mod:NewVarCountTimer("v12.1-21.8", 451606, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)
local timerBlindingLightCD					= mod:NewVarCountTimer("v24.3-36.4", 428169, nil, nil, nil, 2, nil, DBM_COMMON_L.MYTHIC_ICON)
local timerBlindingLight					= mod:NewCastTimer(4, 428169, nil, nil, nil, 7, nil, nil, nil, 1, 3)

mod:AddInfoFrameOption(423588)

mod.vb.barrierCount = 0
mod.vb.purifyingCount = 0
mod.vb.innerCount = 0
mod.vb.holyFlameCount = 0
mod.vb.holySmiteCount = 0
mod.vb.blindingCount = 0

function mod:OnCombatStart(delay)
	self:SetStage(1)
	self.vb.barrierCount = 0
	self.vb.purifyingCount = 0
	self.vb.innerCount = 0
	self.vb.holyFlameCount = 0
	self.vb.holySmiteCount = 0
	self.vb.blindingCount = 0
	timerHolyFlameCD:Start(7-delay, 1)--7-8.1 (but can also sometimes not get cast at all for 45 seconds
	timerPurifyingLightCD:Start(10-delay, 1)--10.5
	timerInnerFireCD:Start("v15.5-19.4", 1)--15.5-19
	if self:IsMythic() then
		timerBlindingLightCD:Start(13.6-delay, 1)
	end
end

function mod:OnCombatEnd()
	if self.Options.InfoFrame then
		DBM.InfoFrame:Hide()
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 444546 then
		self.vb.purifyingCount = self.vb.purifyingCount + 1
		warnPurifyingLight:Show(self.vb.purifyingCount)
		timerPurifyingLightCD:Start(nil, self.vb.purifyingCount+1)
	elseif spellId == 423539 or spellId == 444608 then
		self.vb.innerCount = self.vb.innerCount + 1
		warnInnerFire:Show(self.vb.innerCount)
		warnInnerFire:Play("aesoon")
		timerInnerFireCD:Start(nil, self.vb.innerCount+1)
	elseif spellId == 451605 then
		--8.1, 13.3, 9.7, 13.4, 9.7, 53.4, 9.7, 13.3, 9.7",
		self.vb.holyFlameCount = self.vb.holyFlameCount + 1
		warnHolyFlame:Show(self.vb.holyFlameCount)
		warnHolyFlame:Play("watchstep")
		--More data needed to make sure pattern doesn't break due to spell lockouts on kicking Holy smite, or different timings on Inner Light interrupt
--		if self.vb.holyFlameCount % 2 == 0 then
			timerHolyFlameCD:Start(9.7, self.vb.holyFlameCount+1)
--		else
--			timerHolyFlameCD:Start(13.3, self.vb.holyFlameCount+1)
--		end
	elseif spellId == 423536 then
		self.vb.holySmiteCount = self.vb.holySmiteCount + 1
		if self:CheckInterruptFilter(args.sourceGUID, nil, true) then
			warnHolySmite:Show(args.sourceName, self.vb.holySmiteCount)
			warnHolySmite:Play("kickcast")
		end
	elseif spellId == 444609 then--Stoke the flame (cast after interrupting Inner Light
--		self.vb.holyFlameCount = 0
		self:SetStage(2)
		timerHolyFlameCD:Start("v12.1-27.1", self.vb.holyFlameCount+1)
		--Inner and purify can swap positions
		--Whichever is 15.8-18.2 the other is 20.6
		timerInnerFireCD:Start("v15.8-21.9", self.vb.innerCount+1)
		timerPurifyingLightCD:Start("v15.8-21", self.vb.purifyingCount+1)
		if self:IsMythic() then
			timerBlindingLightCD:Start("v21.9-24.6", self.vb.blindingCount+1)
		end
	elseif spellId == 428169 then
		self.vb.blindingCount = self.vb.blindingCount + 1
		warnBlindingLight:Show(args.sourceName)
		warnBlindingLight:Play("turnaway")
		timerBlindingLightCD:Start(nil, self.vb.blindingCount+1)
		timerBlindingLight:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 423588 then
		self.vb.barrierCount = self.vb.barrierCount + 1
		warnBarrierofLight:Show(self.vb.barrierCount)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 423588 then
		timerPurifyingLightCD:Stop()
		timerInnerFireCD:Stop()
		timerHolyFlameCD:Stop()
		timerBlindingLightCD:Stop()
		timerBlindingLight:Stop()
		if self.Options.InfoFrame then
			DBM.InfoFrame:SetHeader(args.spellName)
			DBM.InfoFrame:Show(2, "enemyabsorb", nil, args.amount, "boss1")
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 423588 then
		warnEmbracetheLight:Show(args.destName, self.vb.barrierCount)
		warnEmbracetheLight:Play("kickcast")
		if self.Options.InfoFrame then
			DBM.InfoFrame:Hide()
		end
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if spellId == 425556 and destGUID == UnitGUID("player") and self:AntiSpam(3, 2) then
		warnGTFO:Show(spellName)
		warnGTFO:Play("watchfeet")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE

function mod:RAID_BOSS_WHISPER(msg)
	if msg:find("425556") then
		warnPurifyingLightYou:Show()
		warnPurifyingLightYou:Play("laserrun")
		yellPurifyingLight:Yell()
	end
end

function mod:OnTranscriptorSync(msg, targetName)
	if msg:find("425556") and targetName then
		targetName = Ambiguate(targetName, "none")
		if self:AntiSpam(4, targetName) then
			if UnitName("player") == targetName then return end--Player already got warned
			warnPurifyingLightTargets:Show(targetName)
		end
	end
end
--]]
