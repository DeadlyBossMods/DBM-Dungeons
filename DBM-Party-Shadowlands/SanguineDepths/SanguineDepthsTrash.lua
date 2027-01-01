local mod	= DBM:NewMod("SanguineDepthsTrash", "DBM-Party-Shadowlands", 8)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetZone(2284)
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

if DBM:IsRestricted() then
	--mod:AddAuraSoundOption(269936, true, 269936, 1, 1, "fixateyou", 19, 0)
else
	mod:RegisterEvents(
		"SPELL_CAST_START 320991 321038 324103 326827 328170 326836",
		"SPELL_CAST_SUCCESS 324086 334558",
		"SPELL_AURA_APPLIED 334673 321038 324089 326836",
		"SPELL_AURA_REMOVED 326827"
	)

	--https://www.wowhead.com/guides/sanguine-depths-shadowlands-dungeon-strategy-guide
	--TODO, verify echoing thrust actually targets only tank, and that it can be side stepped
	--TODO, more trash warnings? this is all that was in guide
	--General
	local warnZralisEssence						= mod:Warning({type = "target", spellId = 324089, color = 0, noFilter = true, legacyOption = "announce324089target"})
	local warnShiningRadiance					= mod:Warning({type = "target", spellId = 324086, color = 0, noFilter = true, legacyOption = "announce324086target"})
	local warnDreadBindings						= mod:Warning({type = "fades", spellId = 326827, color = 0, legacyOption = "announce326827fades"})

	--General
	--local warnGTFO						= mod:Warning({type = "gtfo", spellId = 257274, color = 1, special = true, voiceVersion = 8})
	--Notable Kryxis Trash
	local warnSanctifiedMists				= mod:Warning({type = "move", spellId = 334673, color = 1, special = true, optionDefault = "Tank", voiceVersion = 10, voice = "mobout", legacyOption = "SpecWarn334673move"})
	local warnEchoingThrust					= mod:Warning({type = "dodge", spellId = 320991, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn320991dodge"})
	--Notable Grand Proctor Berylli
	local warnCurseofSuppression			= mod:Warning({type = "interrupt", spellId = 326836, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn326836interrupt"})
	local warnCurseofSuppressionDispel		= mod:Warning({type = "dispel", spellId = 326836, color = 1, special = true, optionDefault = "RemoveCurse", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn326836dispel"})
	local warnWrackSoul						= mod:Warning({type = "interrupt", spellId = 321038, color = 1, special = true, optionDefault = false, optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn321038interrupt2"})
	local warnWrackSoulDispel				= mod:Warning({type = "dispel", spellId = 321038, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn321038dispel"})
	--Notable General Kaal Trash
	local warnGloomSquall					= mod:Warning({type = "moveto", spellId = 324103, color = 3, special = true, voiceVersion = 2, voice = "findshelter", legacyOption = "SpecWarn324103moveto"})--Boss version, trash version is 322903
	local yellShiningRadiance					= mod:NewYell(324086, nil, nil, nil, "YELL")
	--Unknown, user request
	local warnDreadBindingsRun					= mod:Warning({type = "run", spellId = 326827, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn326827run"})
	local warnCraggyFracture				= mod:Warning({type = "dodge", spellId = 328170, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn328170dodge"})
	local warnVolatileTrap					= mod:Warning({type = "dodge", spellId = 334558, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn334558dodge"})

	--local timerShiningRadiance					= mod:NewCDTimer(35, 324086, nil, nil, nil, 5)

	local shelter = DBM:GetSpellName(324086)

	--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc

	function mod:SPELL_CAST_START(args)
		if not self.Options.Enabled then return end
		local spellId = args.spellId
		if spellId == 320991 and self:AntiSpam(3, 2) then
			warnEchoingThrust:Show()
			warnEchoingThrust:Play("shockwave")
		elseif spellId == 326836 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnCurseofSuppression:Show(args.sourceName)
			warnCurseofSuppression:Play("kickcast")
		elseif spellId == 321038 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnWrackSoul:Show(args.sourceName)
			warnWrackSoul:Play("kickcast")
		elseif spellId == 324103 then
			warnGloomSquall:Show(shelter)
			warnGloomSquall:Play("findshelter")
		elseif spellId == 326827 then
			warnDreadBindingsRun:Show()
			warnDreadBindingsRun:Play("justrun")
		elseif spellId == 328170 and self:AntiSpam(3, 2) then
			warnCraggyFracture:Show()
			warnCraggyFracture:Play("watchstep")
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if not self.Options.Enabled then return end
		local spellId = args.spellId
		if spellId == 324086 then
			warnShiningRadiance:Show(args.sourceName)
	--		timerShiningRadiance:Start()
			if args:IsPlayerSource() then
				yellShiningRadiance:Yell()
			end
		elseif spellId == 334558 and self:AntiSpam(3, 2) then
			--Using success because it can be interrupted, so we don't want to warn to dodge it unless it's NOT interupted
			warnVolatileTrap:Show()
			warnVolatileTrap:Play("watchstep")
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if not self.Options.Enabled then return end
		local spellId = args.spellId
		if spellId == 334673 and args:IsDestTypeHostile() and self:AntiSpam(3, 5) then
			warnSanctifiedMists:Show()
			warnSanctifiedMists:Play("mobout")
		elseif spellId == 326836 and args:IsDestTypePlayer() and self:CheckDispelFilter("curse") and self:AntiSpam(3, 5) then
			warnCurseofSuppressionDispel:Show(args.destName)
			warnCurseofSuppressionDispel:Play("helpdispel")
		elseif spellId == 321038 and args:IsDestTypePlayer() and self:CheckDispelFilter("magic") and self:AntiSpam(3, 5) then
			warnWrackSoulDispel:Show(args.destName)
			warnWrackSoulDispel:Play("helpdispel")
		elseif spellId == 324089 then
			warnZralisEssence:Show(args.destName)
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if not self.Options.Enabled then return end
		local spellId = args.spellId
		if spellId == 326827 and args:IsPlayer() then
			warnDreadBindings:Show()
		end
	end
end
