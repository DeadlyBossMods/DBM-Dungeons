local mod	= DBM:NewMod(425, "DBM-Party-Vanilla", DBM:IsPostCata() and 6 or 8, 232)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(13601)
mod:SetEncounterID(427)
mod:SetModelID(7125)
mod:SetZone(349)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 21833"
	)

	--TODO, support his other spells? technicaly they won't be cast if you stack on him
	--TODO, more timer review on goblin Dragon Gun
	local warningGoblinDragonGun		= mod:Warning({type = "spell", spellId = 21833, color = 1, legacyOption = "announce21833spell"})

	local timerGoblinDragonGunCD		= mod:NewCDTimer(20.7, 21833, nil, nil, nil, 3)

	function mod:OnCombatStart(delay)
		timerGoblinDragonGunCD:Start(9.7-delay)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(21833) then
			warningGoblinDragonGun:Show()
			timerGoblinDragonGunCD:Start()
		end
	end
end
