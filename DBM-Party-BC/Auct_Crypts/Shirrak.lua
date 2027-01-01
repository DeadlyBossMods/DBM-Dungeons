local mod	= DBM:NewMod(523, "DBM-Party-BC", 7, 247)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(18371)
mod:SetEncounterID(1890)
mod:SetZone(558)

if not mod:IsRetail() then
	mod:SetModelID(18916)
end

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"CHAT_MSG_RAID_BOSS_EMOTE"
)

--Regular Warnings
local warnFocusFire		= mod:Warning({type = "target", spellId = 32300, color = 2, legacyOption = "announce32300target"})

--Special Warnings
local warnFocusFireDodge	= mod:Warning({type = "dodge", spellId = 32300, color = 1, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn32300dodge"})

function mod:CHAT_MSG_RAID_BOSS_EMOTE(_, _, _, _, target)
	local targetname = DBM:GetUnitFullName(target) or target
	if targetname == UnitName("player") then
		warnFocusFireDodge:Show()
		warnFocusFireDodge:Play("watchstep")
	else
		warnFocusFire:Show(target)
	end
end
