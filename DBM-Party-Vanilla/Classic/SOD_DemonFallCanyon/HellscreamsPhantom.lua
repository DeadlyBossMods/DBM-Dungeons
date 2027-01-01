if not DBM:IsSeasonal("SeasonOfDiscovery") then return end
local mod	= DBM:NewMod("HellscreamsPhantom", "DBM-Party-Vanilla", 21)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetEncounterID(3031)
mod:SetModelID(121966)
mod:SetCreatureID(227028)
mod:SetZone(2784)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_DAMAGE 460249",
		"SPELL_MISSED 460249"
	)

	local warnGTFO = mod:Warning({type = "gtfo", spellId = 460249, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn460249gtfo"})


	local playerGuid = UnitGUID("player")
	function mod:SPELL_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
		if spellId == 460249 and destGUID == playerGuid and self:AntiSpam(4, 1) then -- Spam less often than others, you get hit by this a lot
			warnGTFO:Show(spellName)
			warnGTFO:Play("watchfeet")
		end
	end
	mod.SPELL_MISSED = mod.SPELL_DAMAGE
end
