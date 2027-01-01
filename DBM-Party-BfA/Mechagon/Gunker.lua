local mod	= DBM:NewMod(2358, "DBM-Party-BfA", 11, 1178)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(150222)
mod:SetEncounterID(2292)
mod:SetZone(2097)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 297834 297835",
	"SPELL_CAST_SUCCESS 297985",
	"SPELL_AURA_APPLIED 298259 297913"
--	"SPELL_AURA_REMOVED 298259"
)

--[[
(ability.id = 297834 or ability.id = 297835) and type = "begincast"
 or (ability.id = 297821 or ability.id = 297985) and type = "cast"
--]]
--Regular Warnings
local warnGooped					= mod:Warning({type = "target", spellId = 298259, color = 1, noFilter = true, legacyOption = "announce298259target"})
local warnSplatter					= mod:Warning({type = "count", spellId = 297985, color = 1, legacyOption = "announce297985count"})

--Special Warnings
local warnToxicWave				= mod:Warning({type = "count", spellId = 297834, color = 2, special = true, voiceVersion = 2, voice = "specialsoon", legacyOption = "SpecWarn297834count"})
local warnGoopedYou				= mod:Warning({type = "you", spellId = 298259, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn298259you"})
local warnGoopedDispel			= mod:Warning({type = "dispel", spellId = 298259, color = 1, special = true, optionDefault = "RemoveDisease", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn298259dispel"})
local warnToxicGoopDispel		= mod:Warning({type = "dispel", spellId = 297913, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn297913dispel"})
local warnCoalesce				= mod:Warning({type = "dodgecount", spellId = 297835, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn297835dodgecount"})

local timerToxicWaveCD				= mod:NewCDCountTimer(49.8, 297834, nil, nil, nil, 2)
local timerSplatterCD				= mod:NewCDCountTimer(24.2, 297985, nil, nil, nil, 3)
local timerCoalesceCD				= mod:NewCDCountTimer(49.8, 297835, nil, nil, nil, 3)

mod.vb.toxicCount = 0
mod.vb.splatCount = 0
mod.vb.coalesceCount = 0

function mod:OnCombatStart(delay)
	self.vb.toxicCount = 0
	self.vb.splatCount = 0
	self.vb.coalesceCount = 0
	timerSplatterCD:Start(8.7-delay, 1)
	timerCoalesceCD:Start(20.6-delay, 1)
	timerToxicWaveCD:Start(44.8-delay, 1)
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 297834 then
		self.vb.toxicCount = self.vb.toxicCount + 1
		warnToxicWave:Show(self.vb.toxicCount)
		warnToxicWave:Play("specialsoon")--watchwave (if dodgable)
		timerToxicWaveCD:Start(nil, self.vb.toxicCount+1)
	elseif spellId == 297835 then
		self.vb.coalesceCount = self.vb.coalesceCount + 1
		warnCoalesce:Show(self.vb.coalesceCount)
		warnCoalesce:Play("watchstep")
		timerCoalesceCD:Start(nil, self.vb.coalesceCount+1)
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 297985 then
		self.vb.splatCount = self.vb.splatCount + 1
		warnSplatter:Show(self.vb.splatCount)
		timerSplatterCD:Start(nil, self.vb.splatCount+1)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 298259 then
		if args:IsPlayer() then
			warnGoopedYou:Show()
			warnGoopedYou:Play("targetyou")
		elseif (warnGoopedDispel.option and self.Options[warnGoopedDispel.option]) and self:CheckDispelFilter("disease") then
			warnGoopedDispel:Show(args.destName)
			warnGoopedDispel:Play("helpdispel")
		else
			warnGooped:CombinedShow(1, args.destName)
		end
	elseif spellId == 297913 then
		if args:IsPlayer() then
			warnGoopedYou:Show()
			warnGoopedYou:Play("targetyou")
		elseif (warnToxicGoopDispel.option and self.Options[warnToxicGoopDispel.option]) and self:CheckDispelFilter("disease") then
			warnToxicGoopDispel:Show(args.destName)
			warnToxicGoopDispel:Play("helpdispel")
		end
	end
end
