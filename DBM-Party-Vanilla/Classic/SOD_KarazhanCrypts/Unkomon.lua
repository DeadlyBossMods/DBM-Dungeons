if not DBM:IsSeasonal("SeasonOfDiscovery") then return end
local mod	= DBM:NewMod("Unkomon", "DBM-Party-Vanilla", 22)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetEncounterID(3152)
mod:SetModelID(126627)
--mod:SetCreatureID()
mod:SetZone(2875)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 1221576",
		"SPELL_AURA_APPLIED_DOSE 1221576",
		"SPELL_CAST_SUCCESS 1221577",
		"SPELL_CAST_START 1220515"
	)

	-- Shadow Bolt Volley
	-- Seems rather random
	-- "Shadow Bolt Volley-1220515-npc:238678-00001BE675 = pull:14.1, 14.6, 27.5, 16.2, 13.0, 11.3",

	-- Doom
	-- Decursable DoT, timer seems too random
	-- "Doom-1221577-npc:238678-00001BE675 = pull:20.6, 30.7, 37.2",

	-- Demonic Frenzy
	-- Frenzy that can stack! Triggers rather often, so only triggering special warning every 2 stacks
	-- Allegedly can't be dispelled by tranq shot despite the buff flags saying so?
	-- "Demonic Frenzy-1221576-npc:238678-00001BE675 = pull:14.1, 6.5, 6.4, 8.1, 16.2, 9.7, 16.2, 11.4, 6.5, 8.1",

	--Regular Warnings
	local warnFrenzy	= mod:Warning({type = "stack", spellId = 1221576, color = 1, optionDefault = "Tank|Healer|RemoveEnrage", legacyOption = "announce1221576stack"})
	local warnDoom		= mod:Warning({type = "text", text = "WarnDoom", color = 0, icon = 1221577, optionDefault = "RemoveCurse|Healer"})

	--Special Warnings
	local warnInterrupt = mod:Warning({type = "interrupt", spellId = 1220515, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn1220515interrupt"})

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(1221576) then
			local amount = args.amount or 1
			warnFrenzy:Show(args.destName, amount)
		end
	end
	mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(1221577) then
			warnDoom:Show()
		end
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(1220515) and self:CheckInterruptFilter(args.sourceGUID, true, false) then
			warnInterrupt:Show(args.sourceName)
			warnInterrupt:Play("kickcast")
		end
	end
end
