local mod	= DBM:NewMod("OverlordRamtusk", "DBM-Party-Vanilla", 11)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(4420)
mod:SetEncounterID(2776)
mod:SetModelID(4652)
mod:SetZone(47)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 8259"
	)

	local warningWhirlingBarrage		= mod:Warning({type = "cast", spellId = 8259, color = 1, legacyOption = "announce8259cast"})

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(8259) and self:AntiSpam(3, 1) then
			warningWhirlingBarrage:Show()
		end
	end
end
