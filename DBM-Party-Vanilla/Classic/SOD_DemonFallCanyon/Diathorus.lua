if not DBM:IsSeasonal("SeasonOfDiscovery") then return end
local mod	= DBM:NewMod("Diathorus", "DBM-Party-Vanilla", 21)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetEncounterID(3024)
mod:SetModelID(10691)
mod:SetCreatureID(227019)
mod:SetZone(2784)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 460755",
		"SPELL_AURA_APPLIED 460759"
	)

	local warnGTFO 			= mod:Warning({type = "gtfo", spellId = 460759, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn460759gtfo"})
	local warnVeilOfShadow	= mod:Warning({type = "interrupt", spellId = 460755, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn460755interrupt"})

	-- Shadow Bolts can be kicked, but they are cast a lot, warnings would be very spammy
	-- "Shadow Bolt-460749-npc:227019-000012D5C6 = pull:42.6, 1.7, 2.0, 3.2, 11.3, 7.0, 2.7, 1.6, 1.6, 9.7, 1.6, 4.8, 1.6, 1.6, 1.7",

	-- Wowhead says to not stand in 460764, but I can't see that in my logs as a fire effect? Seems like a normal boss buff?


	function mod:SPELL_CAST_START(args)
		if args:IsSpell(460755) and self:CheckInterruptFilter(args.sourceGUID, nil, true) then
			warnVeilOfShadow:Play("kickcast")
			warnVeilOfShadow:Show(args.sourceName)
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(460759) and args:IsPlayer() and self:AntiSpam(2.5, 1) then
			warnGTFO:Play("watchfeet")
			warnGTFO:Show(args.spellName)
		end
	end
end
