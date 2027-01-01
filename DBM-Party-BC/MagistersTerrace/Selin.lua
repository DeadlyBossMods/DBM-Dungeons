local mod = DBM:NewMod(530, "DBM-Party-BC", 16, 249)
local L = mod:GetLocalizedStrings()

if mod:IsRetail() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(24723)
mod:SetEncounterID(1897)
mod:SetZone(585)

--if not mod:IsRetail() then
--	mod:SetModelID(22731)--Unknown, two bosses have same ID
--end

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 44320"
)

local warnChannel		= mod:Warning({type = "text", text = "warningFelCrystal", color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "targetchange"})--(-5081, "targetchange")

local timerChannelCD		= mod:NewTimer(47, "timerFelCrystal", 44320, nil, nil, 1)--(-5081)

function mod:OnCombatStart(delay)
	timerChannelCD:Start(12.8-delay)
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 44320 then--Mana Rage, triggers right before CHAT_MSG_RAID_BOSS_EMOTE
		warnChannel:Show()
		warnChannel:Play("targetchange")
		timerChannelCD:Start()
	end
end
