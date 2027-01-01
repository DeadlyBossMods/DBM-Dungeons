local mod	= DBM:NewMod(655, "DBM-Party-MoP", 4, 303)
local L		= mod:GetLocalizedStrings()

if DBM:IsRetail() then
	mod.statTypes = "normal,heroic,challenge,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(56906)
mod:SetEncounterID(1397)
mod:SetUsedIcons(8)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 107268",
	"SPELL_AURA_REMOVED 107268"
)


--Regular Warnings
local warnSabotage				= mod:Warning({type = "target", spellId = 107268, color = 3, legacyOption = "announce107268target"})
--local warnThrowExplosive		= mod:Warning({type = "spell", spellId = 102569, color = 2})--Doesn't show in chat/combat log, need transcriptor log
--local warnWorldinFlame		= mod:Warning({type = "spell", spellId = 101591, color = 3})--^, triggered at 66% and 33% boss health.

--Special Warnings
local warnSabotageYou			= mod:Warning({type = "you", spellId = 107268, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn107268you"})

local timerSabotage				= mod:NewTargetTimer(5, 107268, nil, nil, nil, 5)
local timerSabotageCD			= mod:NewNextTimer(12, 107268, nil, nil, nil, 3)
--local timerThrowExplosiveCD	= mod:NewNextTimer(22, 102569)

mod:AddSetIconOption("IconOnSabotage", 107268, true, 0, {8})

function mod:OnCombatStart(delay)
--	timerSabotageCD:Start(-delay)--Unknown, tank pulled before log got started, will need a fresh log.
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 107268 then
		timerSabotage:Start(args.destName)
		timerSabotageCD:Start()
		if self.Options.IconOnSabotage then
			self:SetIcon(args.destName, 8)
		end
		if args:IsPlayer() then
			warnSabotageYou:Show()
			warnSabotageYou:Play("targetyou")
		else
			warnSabotage:Show(args.destName)
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 107268 then
		timerSabotage:Cancel(args.destName)
		if self.Options.IconOnSabotage then
			self:SetIcon(args.destName, 0)
		end
	end
end
