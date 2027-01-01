local mod	= DBM:NewMod(656, "DBM-Party-MoP", 8, 311)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(59150)
mod:SetEncounterID(1420)
mod:SetZone(1001)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 113690 113691 113364",
	"SPELL_CAST_SUCCESS 113626",
	"SPELL_AURA_APPLIED 113682 113641",
	"SPELL_AURA_REMOVED 113641"
)

--Regular Warnings
local warnQuickenedMind			= mod:Warning({type = "spell", spellId = 113682, color = 2, legacyOption = "announce113682spell"})--This is Magic dispelable, you can't interrupt anything if you don't dispel this.
local warnBookBurner			= mod:Warning({type = "spell", spellId = 113364, color = 2, legacyOption = "announce113364spell"})

--Special Warnings
local warnFireballVolley	= mod:Warning({type = "interrupt", spellId = 113691, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn113691interrupt"})
local warnPyroblast			= mod:Warning({type = "interrupt", spellId = 113690, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn113690interrupt"})
local warnQuickenedMindDispel		= mod:Warning({type = "dispel", spellId = 113682, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "dispelboss", legacyOption = "SpecWarn113682dispel"})
--local warnDragonsBreathDispel		= mod:Warning({type = "dispel", spellId = 113641, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2})
local warnDragonsBreath		= mod:Warning({type = "dodge", spellId = 113641, color = 2, special = true, voiceVersion = 8, voice = "behindboss", legacyOption = "SpecWarn113641dodge"})

local timerPyroblastCD			= mod:NewCDTimer(6, 113690, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
--local timerQuickenedMindCD	= mod:NewCDTimer(30, 113682)--Needs more data. I see both 30 sec and 1 min cds, so I just need larger sample size.
--local timerFireballVolleyCD		= mod:NewCDTimer(30, 113691)--Seems very random, maybe affected by school lockout so kicking pyroblast prevents this?
local timerBookBurnerCD			= mod:NewCDTimer(15.5, 113364, nil, nil, nil, 5)
local timerDragonsBreath		= mod:NewBuffActiveTimer(10, 113641, nil, nil, nil, 6)
local timerDragonsBreathCD		= mod:NewNextTimer(50, 113641, nil, nil, nil, 2)

function mod:OnCombatStart(delay)
	timerPyroblastCD:Start(2.1-delay)
--	timerQuickenedMindCD:Start(9-delay)
--	timerFireballVolleyCD:Start(15.5-delay)
	timerBookBurnerCD:Start(20.5-delay)
	timerDragonsBreathCD:Start(30-delay)
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 113690 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnPyroblast:Show(args.sourceName)
			warnPyroblast:Play("kickcast")
		end
		timerPyroblastCD:Start()
	elseif args.spellId == 113691 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnFireballVolley:Show(args.sourceName)
			warnFireballVolley:Play("kickcast")
		end
--		timerFireballVolleyCD:Start()
	elseif args.spellId == 113364 then
		warnBookBurner:Show()
		timerBookBurnerCD:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 113626 then--Teleport, cast before dragons breath. Provides an earlier warning by almost 1 sec.
		timerPyroblastCD:Cancel()--Will just cast it instantly when dragon breath ends, Cd is irrelevant at this point.
		warnDragonsBreath:Show()
		warnDragonsBreath:Play("behindboss")
		timerDragonsBreathCD:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 113682 and not args:IsDestTypePlayer() then
		warnQuickenedMindDispel:Show(args.destName)
		warnQuickenedMindDispel:Play("dispelboss")
--		timerQuickenedMindCD:Start()
	elseif args.spellId == 113641 then--Actual dragons breath buff, don't want to give a dispel warning too early
--		warnDragonsBreath:Show(args.destName)
		timerDragonsBreath:Start()
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 113641 then
		timerDragonsBreath:Cancel()
	end
end
