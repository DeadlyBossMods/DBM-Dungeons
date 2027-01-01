local mod	= DBM:NewMod(748, "DBM-Party-Vanilla", DBM:IsPostCata() and 13 or 18, 239)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(7023)
mod:SetEncounterID(1887)
mod:SetModelID(5285)
mod:SetZone(70)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 10072",
		"SPELL_AURA_APPLIED 9941"
	)

	local warningReflection				= mod:Warning({type = "target", spellId = 9941, color = 1, noFilter = true, legacyOption = "announce9941target"})
	local warningSplinteredObsidian		= mod:Warning({type = "spell", spellId = 10072, color = 1, legacyOption = "announce10072spell"})

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(10072) and self:AntiSpam(3, 1) then
			warningSplinteredObsidian:Show()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(9941) and self:AntiSpam(3, args.destName) then
			warningReflection:Show(args.destName)
		end
	end
end
