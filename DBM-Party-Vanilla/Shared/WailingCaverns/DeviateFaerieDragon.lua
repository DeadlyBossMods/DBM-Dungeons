local mod	= DBM:NewMod("DeviateFaerie", "DBM-Party-Vanilla", DBM:IsPostCata() and 14 or 19)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(5912)
mod:SetZone(43)
mod:SetModelID(1267)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 8040",
		"SPELL_AURA_APPLIED 8040"
	)

	--Regular Warnings
	local warningDruidSlumber			= mod:Warning({type = "target", spellId = 8040, color = 1, noFilter = true, legacyOption = "announce8040target"})

	--Special Warnings
	local warnDruidsSlumber			= mod:Warning({type = "interrupt", spellId = 8040, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn8040interrupt"})

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(8040) and args:IsSrcTypeHostile() then
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnDruidsSlumber:Show(args.sourceName)
				warnDruidsSlumber:Play("kickcast")
			end
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(8040) and args:IsDestTypePlayer() then
			warningDruidSlumber:Show(args.destName)
		end
	end
end
