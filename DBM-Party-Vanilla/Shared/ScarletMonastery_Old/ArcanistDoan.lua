local mod	= DBM:NewMod("ArcanistDoan", "DBM-Party-Vanilla", DBM:IsPostCata() and 17 or 12)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(6487)
mod:SetEncounterID(447)
mod:SetModelID(5266)
mod:SetZone(189)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 9435 8988",
		"SPELL_CAST_SUCCESS 9433",
		"SPELL_AURA_APPLIED 13323"
	)

	--Regular Warnings
	local warningPolymorph				= mod:Warning({type = "target", spellId = 13323, color = 1, noFilter = true, legacyOption = "announce13323target"})
	local warningSilence				= mod:Warning({type = "cast", spellId = 8988, color = 1, legacyOption = "announce8988cast"})
	local warningArcaneExplosion		= mod:Warning({type = "spell", spellId = 9433, color = 1, optionDefault = false, optionVersion = 2, legacyOption = "announce9433spell2"})--Can be spammy if cast multiple times in succession

	--Special Warnings
	local warnDetonation			= mod:Warning({type = "run", spellId = 9435, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn9435run"})

	--local timerDetonationCD			= mod:NewCDTimer(180, 9435, nil, nil, nil, 2)
	local timerSilenceCD				= mod:NewVarTimer("v15.5-19", 8988, nil, nil, nil, 3, nil, DBM_COMMON_L.MAGIC_ICON)--15-19

	function mod:OnCombatStart(delay)
		--timerDetonationCD:Start(17.5-delay)--17.5-24
		timerSilenceCD:Start(string.format("v%s-%s", 9.9-delay, 16-delay))--9.9-16
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(9435) then
			warnDetonation:Show()
			warnDetonation:Play("justrun")
			--timerDetonationCD:Start()
		elseif args:IsSpell(8988) and args:IsSrcTypeHostile() then
			warningSilence:Show()
			timerSilenceCD:Start()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(9433) and args:IsSrcTypeHostile()  then
			warningArcaneExplosion:Show()
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if args:IsSpell(13323) and args:IsDestTypePlayer() then
			warningPolymorph:Show(args.destName)
		end
	end
end
