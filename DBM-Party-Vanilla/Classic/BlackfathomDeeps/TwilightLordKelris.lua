local mod	= DBM:NewMod("TwilightLordKelris", "DBM-Party-Vanilla", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(4832)
mod:SetEncounterID(2766, 2911)--2911 is Forever
mod:SetModelID(4939)
mod:SetZone(48)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 8399",
		"SPELL_AURA_APPLIED 8399"
	)

	--TODO, maybe interrupt warning for mind blast
	local warningSleep			= mod:Warning({type = "target", spellId = 8399, color = 1, noFilter = true, legacyOption = "announce8399target"})

	local timerSleepCD			= mod:NewAITimer(180, 8399, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)

	function mod:OnCombatStart(delay)
		timerSleepCD:Start(1-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(8399) and args:IsSrcTypeHostile() then
			timerSleepCD:Start()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(8399) and args:IsDestTypePlayer() then
			warningSleep:Show(args.destName)
		end
	end
end
