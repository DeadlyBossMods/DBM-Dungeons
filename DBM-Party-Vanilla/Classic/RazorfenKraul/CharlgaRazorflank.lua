local mod	= DBM:NewMod("CharlgaRazorflank", "DBM-Party-Vanilla", 11)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(4421)
mod:SetEncounterID(2778)
mod:SetModelID(4642)
mod:SetZone(47)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 8292",
		"SPELL_CAST_SUCCESS 8358",
		"SPELL_AURA_APPLIED 8361"
	)

	--Regular Warnings
	local warningPurity				= mod:Warning({type = "target", spellId = 8361, color = 1, noFilter = true, legacyOption = "announce8361target"})
	local warningManaSpike			= mod:Warning({type = "spell", spellId = 8358, color = 1, legacyOption = "announce8358spell"})

	--Special Warnings
	local warnChainBolt			= mod:Warning({type = "interrupt", spellId = 8292, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn8292interrupt"})--Spammy if CheckInterruptFilter is disabled or isn't working

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(8292) and args:IsSrcTypeHostile() then
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnChainBolt:Show(args.sourceName)
				warnChainBolt:Play("kickcast")
			end
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(8358) then
			warningManaSpike:Show()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(8361) then
			warningPurity:Show(args.destName)
		end
	end
end
