local mod	= DBM:NewMod("WolfMasterNandos", "DBM-Party-Vanilla", 14)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(3927)
mod:SetEncounterID(2754)
mod:SetZone(33)
mod:SetModelID(11179)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 7487 7489 7488"
	)

	local warningBleakWorg		= mod:Warning({type = "spell", spellId = 7487, color = 1, legacyOption = "announce7487spell"})
	local warningLupineHorror	= mod:Warning({type = "spell", spellId = 7489, color = 1, legacyOption = "announce7489spell"})
	local warningSlaveringWorg	= mod:Warning({type = "spell", spellId = 7488, color = 1, legacyOption = "announce7488spell"})

	local timerBleakWorgCD		= mod:NewAITimer(180, 7487, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)
	local timerLupineHorrorCD	= mod:NewAITimer(180, 7489, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)
	local timerSlaveringWorgCD	= mod:NewAITimer(180, 7488, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)

	function mod:OnCombatStart(delay)
		timerBleakWorgCD:Start(1-delay)
		timerLupineHorrorCD:Start(1-delay)
		timerSlaveringWorgCD:Start(1-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(7487) then
			warningBleakWorg:Show()
			timerBleakWorgCD:Start()
		elseif args:IsSpell(7489) then
			warningLupineHorror:Show()
			timerLupineHorrorCD:Start()
		elseif args:IsSpell(7488) then
			warningSlaveringWorg:Show()
			timerSlaveringWorgCD:Start()
		end
	end
end
