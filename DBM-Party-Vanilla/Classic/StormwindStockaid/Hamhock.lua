local mod	= DBM:NewMod("Hamhock", "DBM-Party-Vanilla", 15)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(1717)
mod:SetEncounterID(2758)
mod:SetZone(34)
mod:SetModelID(3250)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 6742"
	)

	--TODO, add timer for chain lightning if it's not spam cast
	local warningBloodlust				= mod:Warning({type = "target", spellId = 6742, color = 1, noFilter = true, legacyOption = "announce6742target"})


	function mod:OnCombatStart(delay)
	end


	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(6742) and args:IsDestTypeHostile() then
			warningBloodlust:Show(args.destName)
		end
	end
end
