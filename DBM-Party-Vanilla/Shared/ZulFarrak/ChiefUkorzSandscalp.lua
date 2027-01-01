local mod	= DBM:NewMod(489, "DBM-Party-Vanilla", DBM:IsPostCata() and 15 or 20, 241)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(7267)--7797/ruuzlu
mod:SetEncounterID(600)
mod:SetModelID(6439)
mod:SetZone(209)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 8269"
	)

	--TODO, Add cleave timer?
	local warningEnrage			= mod:Warning({type = "target", spellId = 8269, color = 1, noFilter = true, legacyOption = "announce8269target"})

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(8269) and args:IsDestTypePlayer() then
			warningEnrage:Show(args.destName)
		end
	end
end
