local mod	= DBM:NewMod("Tutenkash", "DBM-Party-Vanilla", 10)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(7355)
mod:SetEncounterID(2780)
mod:SetModelID(7845)
mod:SetZone(129)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 12255 12252",
		"SPELL_AURA_APPLIED 12255"
	)

	local warningCurseofTut				= mod:Warning({type = "target", spellId = 12255, color = 1, optionDefault = "RemoveCurse", noFilter = true, legacyOption = "announce12255target"})
	local warningWebSpray				= mod:Warning({type = "spell", spellId = 12252, color = 1, legacyOption = "announce12252spell"})

	local timerCurseofTutCD				= mod:NewAITimer(180, 12255, nil, nil, nil, 3, nil, DBM_COMMON_L.CURSE_ICON)
	local timerWebSprayCD				= mod:NewAITimer(180, 12252, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)

	function mod:OnCombatStart(delay)
		timerCurseofTutCD:Start(1-delay)
		timerWebSprayCD:Start(1-delay)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(12255) then
			timerCurseofTutCD:Start()
		elseif args:IsSpell(12252) then
			warningWebSpray:Show()
			timerWebSprayCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(12255) and self:CheckDispelFilter("curse") then
			warningCurseofTut:Show(args.destName)
		end
	end
end
