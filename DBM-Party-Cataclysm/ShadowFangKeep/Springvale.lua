local mod	= DBM:NewMod(98, "DBM-Party-Cataclysm", 6, 64)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(4278)
mod:SetEncounterID(1071)
mod:SetZone(33)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 93693 93852",
	"SPELL_CAST_START 93844",
	"SPELL_CAST_SUCCESS 93685 93687",
	"SPELL_DAMAGE 93691",
	"CHAT_MSG_MONSTER_YELL"
)

--Regular Warnings
local warnDesecration		= mod:Warning({type = "spell", spellId = 93687, color = 2, legacyOption = "announce93687spell"})
local warnMaleficStrike		= mod:Warning({type = "spell", spellId = 93685, color = 1, optionDefault = false, legacyOption = "announce93685spell"})
local warnShield			= mod:Warning({type = "spell", spellId = 93693, color = 3, legacyOption = "announce93693spell"})
local warnWordShame			= mod:Warning({type = "target", spellId = 93852, color = 2, legacyOption = "announce93852target"})

--Special Warnings
local warnDesecrationMove	= mod:Warning({type = "move", spellId = 93691, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn93691move"})
local warnEmpowerment	= mod:Warning({type = "interrupt", spellId = 93844, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn93844interrupt"})

local timerAdds				= mod:NewTimer(40, "TimerAdds", "136116", nil, nil, 1)
local timerMaleficStrike	= mod:NewNextTimer(6, 93685, nil, false, nil, 5, nil, DBM_COMMON_L.TANK_ICON)

function mod:OnCombatStart(delay)
	timerAdds:Start(-delay)
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 93693 then
		warnShield:Show()
	elseif args.spellId == 93852 then
		warnWordShame:Show(args.destName)
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 93844 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnEmpowerment:Show(args.sourceName)
		warnEmpowerment:Play("kickcast")
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 93685 then
		warnMaleficStrike:Show()
		timerMaleficStrike:Start()
	elseif args.spellId == 93687 then
		warnDesecration:Show()
	end
end

function mod:SPELL_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
	if spellId == 93691 and destGUID == UnitGUID("player") and self:AntiSpam(4) then
		warnDesecrationMove:Show()
		warnDesecrationMove:Play("watchfeet")
	end
end

function mod:CHAT_MSG_MONSTER_YELL(msg)
	if msg == L.YellAdds or msg:find(L.YellAdds) then
		timerAdds:Start()--unknown time for 2nd+ set, pugs don't take this long anymore. Assumed the same but don't know for sure.
	end
end
