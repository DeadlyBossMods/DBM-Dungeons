local mod	= DBM:NewMod(2098, "DBM-Party-BfA", 9, 1002)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(127484)
mod:SetEncounterID(2102)
mod:SetZone(1771)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 257777 257827 260067",
	"SPELL_AURA_REMOVED 257827",
	"SPELL_CAST_START 257791 257793 257785",
	"SPELL_CAST_SUCCESS 257777"
)

--Regular Warnings
local warnSmokePowder				= mod:Warning({type = "spell", spellId = 257793, color = 1, legacyOption = "announce257793spell"})
local warnMotivatingCry				= mod:Warning({type = "target", spellId = 257827, color = 1, noFilter = true, legacyOption = "announce257827target"})
local warnViciousMauling			= mod:Warning({type = "target", spellId = 260067, color = 3, noFilter = true, legacyOption = "announce260067target"})
local warnPhase2					= mod:Warning({type = "stage", spellId = 2, color = 1, legacyOption = "announce2stage"})

--Special Warnings
local warnCripShiv				= mod:Warning({type = "dispel", spellId = 257777, color = 1, special = true, optionDefault = "RemovePoison", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn257777dispel"})
local warnHowlingFear			= mod:Warning({type = "interrupt", spellId = 257791, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn257791interrupt"})
local warnFlashingDagger		= mod:Warning({type = "moveto", spellId = 257785, color = 3, special = true, voiceVersion = 2, voice = "findshelter", legacyOption = "SpecWarn257785moveto"})

local timerCripShivCD				= mod:NewCDTimer(16.1, 257777, nil, "Healer|RemovePoison", nil, 5, nil, DBM_COMMON_L.HEALER_ICON..DBM_COMMON_L.POISON_ICON)
local timerHowlingFearCD			= mod:NewCDTimer(13.4, 257791, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerFlashingDaggerCD			= mod:NewCDTimer(31.6, 257785, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON)

function mod:OnCombatStart(delay)
	timerCripShivCD:Start(7.2-delay)--SUCCESS
	timerHowlingFearCD:Start(8.5-delay)
	timerFlashingDaggerCD:Start(12.1-delay)
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 257777 and self:CheckDispelFilter("poison") then
		warnCripShiv:Show(args.destName)
		warnCripShiv:Play("helpdispel")
	elseif spellId == 257827 then
		warnMotivatingCry:Show(args.destName)
	elseif spellId == 260067 then
		warnViciousMauling:Show(args.destName)
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 257827 then
		warnPhase2:Show()
		--Timers are identical to pull timers
		timerCripShivCD:Start(7.2)
		timerHowlingFearCD:Start(8.5)
		timerFlashingDaggerCD:Start(12.2)
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 257791 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnHowlingFear:Show(args.sourceName)
			warnHowlingFear:Play("kickcast")
		end
		timerHowlingFearCD:Start()
	elseif spellId == 257793 then
		warnSmokePowder:Show()
		timerHowlingFearCD:Stop()
		timerCripShivCD:Stop()
		timerFlashingDaggerCD:Stop()
	elseif spellId == 257785 then
		warnFlashingDagger:Show(DBM_COMMON_L.BREAK_LOS)
		warnFlashingDagger:Play("findshelter")
		timerFlashingDaggerCD:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 257777 then
		timerCripShivCD:Start()
	end
end
