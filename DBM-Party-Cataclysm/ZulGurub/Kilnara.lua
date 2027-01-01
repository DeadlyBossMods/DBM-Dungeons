local mod	= DBM:NewMod(181, "DBM-Party-Cataclysm", 11, 76)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(52059)
mod:SetEncounterID(1180)
mod:SetZone(859)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 96435 96423 96592 97380",
	"SPELL_AURA_REMOVED 96423",
	"SPELL_INTERRUPT",
	"SPELL_CAST_SUCCESS 96457"
)

--Regular Warnings
local warnLash			= mod:Warning({type = "target", spellId = 96423, color = 2, optionDefault = "Healer", optionVersion = 2, noFilter = true, legacyOption = "announce96423target2"})
local warnWaveAgony		= mod:Warning({type = "spell", spellId = 96457, color = 2, legacyOption = "announce96457spell"})
local warnRavage		= mod:Warning({type = "target", spellId = 96592, color = 2, noFilter = true, legacyOption = "announce96592target"})
local warnPhase2		= mod:Warning({type = "stage", spellId = 2, color = 1, legacyOption = "announce2stage"})

--Special Warnings
local warnTears		= mod:Warning({type = "interrupt", spellId = 96435, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn96435interrupt2"})

local timerTears		= mod:NewCastTimer(6, 96435, nil, nil, nil, 2)
local timerLash			= mod:NewTargetTimer(10, 96423, nil, "Healer", 2, 5, nil, DBM_COMMON_L.HEALER_ICON..DBM_COMMON_L.MAGIC_ICON)
local timerWaveAgony	= mod:NewCDTimer(32, 96457, nil, nil, nil, 3)
local timerRavage		= mod:NewTargetTimer(10, 96592, nil, false, nil, 5, nil, DBM_COMMON_L.HEALER_ICON)

function mod:OnCombatStart(delay)
	self:SetStage(1)
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 96435 then	-- Tears of Blood, CD 27-37 secs
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnTears:Show(args.sourceName)
			warnTears:Play("kickcast")
		end
		timerTears:Start()
	elseif args.spellId == 96423 then
		warnLash:Show(args.destName)
		timerLash:Start(args.destName)
	elseif args.spellId == 96592 then
		warnRavage:Show(args.destName)
		timerRavage:Start(args.destName)
	elseif args.spellId == 97380 and self:GetStage(2, 1) then
		self:SetStage(2)
		warnPhase2:Show()
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 96423 then
		timerLash:Cancel(args.destName)
	end
end

function mod:SPELL_INTERRUPT(args)
	if type(args.extraSpellId) == "number" and args.extraSpellId == 96435 then
		timerTears:Cancel()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 96457 then
		warnWaveAgony:Show()
		timerWaveAgony:Start()
	end
end
