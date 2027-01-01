if not DBM:IsSeasonal("SeasonOfDiscovery") then return end
local mod	= DBM:NewMod("Zilbagob", "DBM-Party-Vanilla", 21)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetEncounterID(3029)
mod:SetModelID(121881)
mod:SetCreatureID(226922)
mod:SetZone(2784)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_AURA_APPLIED 462272"
	)

	local warnGTFO = mod:Warning({type = "gtfo", spellId = 462272, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn462272gtfo"})

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(462272) and args:IsPlayer() and self:AntiSpam(2.5, 1) then
			warnGTFO:Play("watchfeet")
			warnGTFO:Show(args.spellName)
		end
	end
end
