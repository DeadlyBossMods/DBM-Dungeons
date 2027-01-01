local mod	= DBM:NewMod("EdwinVanCleef", "DBM-Party-Vanilla", DBM:IsRetail() and 18 or 5)
local L		= mod:GetLocalizedStrings()

if mod:IsRetail() then
	mod.statTypes = "timewalker"
else
	mod.statTypes = "normal"
end

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(639)
mod:SetEncounterID(2972, 2747)--Retail Encounter ID (2747 is Forever)
mod:SetModelID(2029)
mod:SetZone(36)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 5200",
		"SPELL_AURA_APPLIED 3391"
	)

	local warningThrash					= mod:Warning({type = "spell", spellId = 3391, color = 2, legacyOption = "announce3391spell"})
	local warningAllies					= mod:Warning({type = "spell", spellId = 5200, color = 2, legacyOption = "announce5200spell"})

	local timerTrashD					= mod:NewAITimer(180, 3391, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)

	function mod:OnCombatStart(delay)
		timerTrashD:Start(1-delay)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(5200) and self:AntiSpam(3, 1) then
			warningAllies:Show()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(3391) and args:IsDestTypeHostile() then
			warningThrash:Show()
			timerTrashD:Start()
		end
	end
end
