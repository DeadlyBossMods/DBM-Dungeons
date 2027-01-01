local mod	= DBM:NewMod(428, "DBM-Party-Vanilla", DBM:IsPostCata() and 6 or 8, 232)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(12225)
mod:SetEncounterID(425)
mod:SetModelID(12350)
mod:SetZone(349)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 21807",
		"SPELL_CAST_SUCCESS 21968",
		"SPELL_AURA_APPLIED 12747"
	)

	--TODO, Add https://www.wowhead.com/spell=21793/twisted-tranquility using right event?
	--Regular Warnings
	local warningEntanglingRoots		= mod:Warning({type = "target", spellId = 12747, color = 1, noFilter = true, legacyOption = "announce12747target"})
	local warningCorruptForces			= mod:Warning({type = "spell", spellId = 21968, color = 1, optionDefault = false, legacyOption = "announce21968spell"})

	--Special Warnings
	local warnWrath					= mod:Warning({type = "interrupt", spellId = 21807, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn21807interrupt"})

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(21807) then
			if self:CheckInterruptFilter(args.sourceGUID, false, true) then
				warnWrath:Show(args.sourceName)
				warnWrath:Play("kickcast")
			end
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(21968) then
			warningCorruptForces:Show()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(12747) and args:IsDestTypePlayer() then
			warningEntanglingRoots:Show(args.destName)
		end
	end
end
