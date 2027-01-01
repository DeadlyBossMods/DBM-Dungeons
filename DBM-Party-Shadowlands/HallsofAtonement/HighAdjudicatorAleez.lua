local mod	= DBM:NewMod(2411, "DBM-Party-Shadowlands", 4, 1185)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(165410)
mod:SetEncounterID(2403)
mod:SetHotfixNoticeRev(20250808000000)
--mod:SetMinSyncRevision(20211203000000)
mod:SetZone(2287)

mod:RegisterCombat("combat")

--Note, Anima Bolt skipped since it's just a spammed interrupt and we do not have access to antispam interrupt tech with secret api
--TODO, test event ID 506 for fixate (323650) to see if it's personal only or everyone
--Custom Sounds on cast/cooldown expiring
mod:AddCustomAlertSoundOption(323597, true, 2)
mod:AddCustomAlertSoundOption(329340, true, 2)
--Custom timer colors, countdowns, and disables
mod:AddCustomTimerOptions(323538, true, 4, 0)
mod:AddCustomTimerOptions(323597, true, 1, 0)
mod:AddCustomTimerOptions(1236513, true, 3, 0)
mod:AddCustomTimerOptions(329340, true, 3, 0)
--Custom Aura Sounds
mod:AddAuraSoundOption(1236513, true, 1236513, 1, 2, "watchfeet", 8)

function mod:OnLimitedCombatStart()
	self:EnableAlertOptions(323597, 503, "ghostsoon", 2)
	self:EnableAlertOptions(329340, 505, "watchstep", 2)

	self:EnableTimelineOptions(323538, 502)
	self:EnableTimelineOptions(323597, 503)
	self:EnableTimelineOptions(1236513, 504)
	self:EnableTimelineOptions(329340, 505)

end

--[[
mod:RegisterEventsInCombat(
	"SPELL_CAST_START 329340 323538",--323552
	"SPELL_CAST_SUCCESS 1236512",
	"SPELL_SUMMON 323597",
	"SPELL_AURA_APPLIED 323650 1236513",
	"SPELL_AURA_REMOVED 323650"
)
--]]

--[[
(ability.id = 323552 or ability.id = 329340) and type = "begincast"
 or ability.id = 1236512 and type = "cast"
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
 or ability.id = 323597
 or ability.id = 323538 and type = "begincast"
--]]
--[[
local warnFixate					= mod:Warning({type = "target", spellId = 323650, color = 3, noFilter = true, legacyOption = "announce323650target"})
--local warnUnstableAnima			= mod:Warning({type = "target", spellId = 1236512, color = 2, optionDefault = "RemoveMagic", noFilter = true})

local warnFixateYou				= mod:Warning({type = "you", spellId = 323650, color = 3, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn323650you"})
local yellFixate					= mod:NewShortYell(323650, nil, false)
local warnUnstableAnimaMoveAway			= mod:Warning({type = "moveaway", spellId = 1236512, color = 2, special = true, voiceVersion = 2, voice = "scatter", legacyOption = "SpecWarn1236512moveaway"})
local yellUnstableAnima				= mod:NewShortYell(1236512)
local warnAnimaBolt				= mod:Warning({type = "interrupt", spellId = 323538, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn323538interrupt"})
--local warnVolleyofPower		= mod:Warning({type = "interrupt", spellId = 323552, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn323552interrupt"})--Disabled in 11.2
local warnAnimaFountain			= mod:Warning({type = "dodgecount", spellId = 329340, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn329340dodgecount"})

--local timerVolleyofPowerCD		= mod:NewCDTimer(10.9, 323552, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--12-20
local timerSpectralProcessionCD		= mod:NewCDCountTimer(20.4, 323597, nil, nil, nil, 1)
local timerAnimaFountainCD			= mod:NewCDCountTimer(23, 329340, nil, nil, nil, 3)
local timerUnstableAnimaCD			= mod:NewCDCountTimer(15.7, 1236512, nil, nil, nil, 3)

mod:AddNamePlateOption("NPAuraOnFixate", 323650, true)

--local vesselName = DBM:GetSpellName(323848)
mod.vb.spectralCount = 0
mod.vb.animaFountainCount = 0
mod.vb.unstableAnimaCount = 0

function mod:OnCombatStart(delay)
	self.vb.spectralCount = 0
	self.vb.animaFountainCount = 0
	self.vb.unstableAnimaCount = 0
	timerUnstableAnimaCD:Start(10.6-delay, 1)
	timerSpectralProcessionCD:Start(15.6-delay, 1)
	timerAnimaFountainCD:Start(20.3-delay, 1)
	if self.Options.NPAuraOnFixate then
		DBM:FireEvent("BossMod_EnableHostileNameplates")
	end
end

function mod:OnCombatEnd()
	if self.Options.NPAuraOnFixate then
		DBM.Nameplate:Hide(true, nil, nil, nil, true, true)
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 329340 then
		self.vb.animaFountainCount = self.vb.animaFountainCount + 1
		warnAnimaFountain:Show(self.vb.animaFountainCount)
		warnAnimaFountain:Play("watchstep")
		timerAnimaFountainCD:Start(nil, self.vb.animaFountainCount+1)
	elseif spellId == 323538 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnAnimaBolt:Show(args.sourceName)
			warnAnimaBolt:Play("kickcast")
		end
--	elseif spellId == 323552 then
--		timerVolleyofPowerCD:Start()
--		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
--			warnVolleyofPower:Show(args.sourceName)
--			warnVolleyofPower:Play("kickcast")
--		end
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 1236512 then
		self.vb.unstableAnimaCount = self.vb.unstableAnimaCount + 1
		timerUnstableAnimaCD:Start(nil, self.vb.unstableAnimaCount+1)
	end
end

function mod:SPELL_SUMMON(args)
	local spellId = args.spellId
	if spellId == 323597 then
		self.vb.spectralCount = self.vb.spectralCount + 1
		timerSpectralProcessionCD:Start(nil, self.vb.spectralCount+1)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 323650 then
		warnFixate:CombinedShow(1, args.destName)
		if args:IsPlayer() then
			if self:AntiSpam(3, 2) then
				warnFixateYou:Show()
				warnFixateYou:Play("targetyou")
				yellFixate:Yell()
			end
			if self.Options.NPAuraOnFixate then
				DBM.Nameplate:Show(true, args.sourceGUID, spellId)
			end
		end
	elseif spellId == 1236513 then
		--warnUnstableAnima:CombinedShow(0.5, args.destName)
		if args:IsPlayer() then
			warnUnstableAnimaMoveAway:Show()
			warnUnstableAnimaMoveAway:Play("scatter")
			yellUnstableAnima:Yell()
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 323650 then
		if self.Options.NPAuraOnFixate then
			DBM.Nameplate:Hide(true, args.sourceGUID, spellId)
		end
	end
end
--]]
