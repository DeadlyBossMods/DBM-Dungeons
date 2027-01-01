local mod	= DBM:NewMod("SneedsShredder", "DBM-Party-Vanilla", DBM:IsRetail() and 18 or 5)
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
mod:SetCreatureID(642, 643)--Shredder, Sneed
mod:SetEncounterID(2968, 2742)--Retail Encounter ID (2742 is Forever)
mod:SetModelID(1269)
mod:SetZone(36)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_SUCCESS 7399 6713 5141",
		"SPELL_AURA_APPLIED 7399 6713"
	)

	local warningFear			= mod:Warning({type = "target", spellId = 7399, color = 1, noFilter = true, legacyOption = "announce7399target"})
	local warningDisarm			= mod:Warning({type = "target", spellId = 6713, color = 1, noFilter = true, legacyOption = "announce6713target"})
	local warningEjectSneed		= mod:Warning({type = "spell", spellId = 5141, color = 1, legacyOption = "announce5141spell"})

	local timerFearCD			= mod:NewAITimer(180, 7399, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)
	local timerDisarmCD			= mod:NewAITimer(180, 6713, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)

	function mod:OnCombatStart(delay)
		timerFearCD:Start(1-delay)
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(7399) and args:IsSrcTypeHostile() then
			timerFearCD:Start()
		elseif args:IsSpell(6713) and args:IsSrcTypeHostile() then
			timerDisarmCD:Start()
		elseif args:IsSpell(5141) then
			warningEjectSneed:Show()
			timerFearCD:Stop()
			timerDisarmCD:Start(1)
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(7399) and args:IsDestTypePlayer() then
			warningFear:Show(args.destName)
		elseif args:IsSpell(6713) and args:IsDestTypePlayer() then
			warningDisarm:Show(args.destName)
		end
	end
end
