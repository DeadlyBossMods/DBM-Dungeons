local mod	= DBM:NewMod(431, "DBM-Party-Vanilla", DBM:IsPostCata() and 6 or 8, 232)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsForever() then
	mod:EnableGenericTrash()
end
mod:SetCreatureID(12201)
mod:SetEncounterID(429)
mod:SetModelID(12292)
mod:SetZone(349)

mod:RegisterCombat("combat")

if DBM:IsRestricted() then
	--do stuff
	--mod:AddAuraSoundOption(372820, true, 372820, 1, 2, "watchfeet", 8, 0)
else

	mod:RegisterEventsInCombat(
		"SPELL_CAST_START 21832",
		"SPELL_CAST_SUCCESS 21869 21909"
	--	"SPELL_AURA_APPLIED 12747"
	)

	--TODO, fear spread diff ID from initial target? if so, announce initial target
	--TODO, target scan Boulder?
	--TODO, more data that maybe gaze and dust field ona shared special timer?
	--local warningRepulsiveGazeTarget	= mod:Warning({type = "target", spellId = 21869, color = 1, noFilter = true, legacyOption = "announce21869target"})
	--Regular Warnings
	local warningRepulsiveGaze			= mod:Warning({type = "spell", spellId = 21869, color = 1, legacyOption = "announce21869spell"})
	local warningBoulder				= mod:Warning({type = "spell", spellId = 21832, color = 1, legacyOption = "announce21832spell"})
	local warningDustField				= mod:Warning({type = "spell", spellId = 21909, color = 1, legacyOption = "announce21909spell"})

	--Special Warnings
	local warnDustField				= mod:Warning({type = "run", spellId = 21909, color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn21909run"})

	local timerRespulsiveGazeCD			= mod:NewVarTimer("v26.8-51", 21869, nil, nil, nil, 3)--26.8-51
	local timerDustFieldCD				= mod:NewVarTimer("v21.9-44", 21909, nil, nil, nil, 2)--21.9-44

	function mod:OnCombatStart(delay)
		timerRespulsiveGazeCD:Start(7-delay)
		timerDustFieldCD:Start(8-delay)
	end

	function mod:SPELL_CAST_START(args)
		if args:IsSpell(21832) and args:GetSrcCreatureID() == 12201 then
			warningBoulder:Show()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if args:IsSpell(21869) then
			warningRepulsiveGaze:Show()
			timerRespulsiveGazeCD:Start()
		elseif args:IsSpell(21909) then
			if (warnDustField.option and self.Options[warnDustField.option]) and not self:IsTrivial(self:IsRetail() and 70 or 60) then--Mob will scale up to level 60 on retail, so it needs to trivial it at 70, not 60 like classic
				warnDustField:Show()
				warnDustField:Play("justrun")
			else
				warningDustField:Show()
			end
			timerDustFieldCD:Start()
		end
	end

	--[[
	function mod:SPELL_AURA_APPLIED(args)
		if args.spellId == 21869 then
			warningRepulsiveGazeTarget:Show(args.destName)
		end
	end
	--]]
end
