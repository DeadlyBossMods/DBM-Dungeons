local mod	= DBM:NewMod("SethralissTrash", "DBM-Party-BfA", 6)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetZone(1877)
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

if DBM:IsRestricted() then
	mod:AddAuraSoundOption(1291468, "Tank", 1291468, 1, 1, "defensive", 2, 0)--Sunder Slam
	mod:AddAuraSoundOption(1291399, "RemoveBleed", 1291399, 1, 3, "bleedyou", 19, 0)--Serrated Charge
	mod:AddAuraSoundOption(1303486, false, 1303486, 1, 3, "aesoon", 2, 0)--Caustic Stomp
	mod:AddAuraSoundOption(1296052, "RemoveMagic", 1296052, 1, 1, "helpdispel", 2, 0)--Imbued Conduction (stuns if not dispelled)
	mod:AddAuraSoundOption(1293307, true, 1293307, 1, 3, "stunyou", 19, 0)--Addle Mind
	mod:AddAuraSoundOption(1293133, nil, 1293133, 1, 2, "watchfeet", 8, 0)--Lingering Storm
else
	mod:RegisterEvents(
		"SPELL_CAST_START 265968 272657 264574 258908 272655 261635 273995 272700 268061",
		"SPELL_AURA_APPLIED 273563 272659 267027 272699 268013 268008",
		"SPELL_CAST_SUCCESS 268705",
		"UNIT_SPELLCAST_SUCCEEDED"
	)

	--TODO, GTFO for Lightning in a Bottle?
	--TODO, get right event for 265912 (Accumulate Charge. Can't find a START event)
	local warnBladeFlurry				= mod:Warning({type = "spell", spellId = 258908, color = 2, legacyOption = "announce258908spell"})
	local warnPyrrhicBlast				= mod:Warning({type = "cast", spellId = 273995, color = 3, legacyOption = "announce273995cast"})

	--local yellArrowBarrage			= mod:NewYell(200343)
	local warnDustCloud				= mod:Warning({type = "move", spellId = 268705, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "moveboss", legacyOption = "SpecWarn268705move"})
	local warnNoxiousBreath			= mod:Warning({type = "dodge", spellId = 272657, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn272657dodge"})
	local warnPowerShot				= mod:Warning({type = "dodge", spellId = 264574, color = 1, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn264574dodge"})
	local warnScouringSand			= mod:Warning({type = "dodge", spellId = 272655, color = 2, special = true, voiceVersion = 8, voice = "behindmob", legacyOption = "SpecWarn272655dodge"})
	local warnCallLightning			= mod:Warning({type = "dodge", spellId = 272823, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn272823dodge"})
	local warnHealingSurge			= mod:Warning({type = "interrupt", spellId = 265968, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn265968interrupt"})
	local warnStoneshieldPotion		= mod:Warning({type = "interrupt", spellId = 261635, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn261635interrupt"})
	local warnGreaterHealingPotion	= mod:Warning({type = "interrupt", spellId = 272700, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn272700interrupt"})
	local warnChainLightning		= mod:Warning({type = "interrupt", spellId = 268061, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn268061interrupt"})
	--local warnAccumulateCharge		= mod:Warning({type = "interrupt", spellId = 265912, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2})
	local warnNeurotoxinDispel		= mod:Warning({type = "dispel", spellId = 273563, color = 1, special = true, optionDefault = "RemovePoison", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn273563dispel"})
	local warnCytotoxin				= mod:Warning({type = "dispel", spellId = 267027, color = 1, special = true, optionDefault = "RemovePoison", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn267027dispel"})
	local warnVenomousSpit			= mod:Warning({type = "dispel", spellId = 272699, color = 1, special = true, optionDefault = "RemovePoison", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn272699dispel"})
	local warnElectrifiedScales		= mod:Warning({type = "dispel", spellId = 272659, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn272659dispel"})
	local warnFlameShock			= mod:Warning({type = "dispel", spellId = 268013, color = 1, special = true, optionDefault = "RemoveMagic", optionVersion = 2, voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn268013dispel2"})
	local warnSnakeCharm			= mod:Warning({type = "dispel", spellId = 268008, color = 1, special = true, optionDefault = "RemoveMagic", optionVersion = 2, voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn268008dispel2"})
	local warnNeurotoxin			= mod:Warning({type = "you", spellId = 273563, color = 1, special = true, voiceVersion = 2, voice = "stopmove", legacyOption = "SpecWarn273563you"})

	function mod:SPELL_CAST_START(args)
		if not self.Options.Enabled then return end
		local spellId = args.spellId
		if spellId == 265968 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnHealingSurge:Show(args.sourceName)
			warnHealingSurge:Play("kickcast")
		elseif spellId == 272657 and self:AntiSpam(2.5, 1) then
			warnNoxiousBreath:Show()
			warnNoxiousBreath:Play("shockwave")
		elseif spellId == 264574 and self:AntiSpam(2.5, 1) then
			warnPowerShot:Show()
			warnPowerShot:Play("shockwave")
		elseif spellId == 272655 and self:AntiSpam(2.5, 1) then
			warnScouringSand:Show()
			warnScouringSand:Play("behindmob")
		elseif spellId == 258908 and self:AntiSpam(3, 2) then
			warnBladeFlurry:Show()
		elseif spellId == 273995 and self:AntiSpam(3, 6) then
			warnPyrrhicBlast:Show()
		elseif spellId == 261635 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnStoneshieldPotion:Show(args.sourceName)
			warnStoneshieldPotion:Play("kickcast")
		elseif spellId == 272700 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnGreaterHealingPotion:Show(args.sourceName)
			warnGreaterHealingPotion:Play("kickcast")
		elseif spellId == 268061 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnChainLightning:Show(args.sourceName)
			warnChainLightning:Play("kickcast")
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if not self.Options.Enabled then return end
		local spellId = args.spellId
		if spellId == 273563 and args:IsDestTypePlayer() then
			if (warnNeurotoxinDispel.option and self.Options[warnNeurotoxinDispel.option]) and self:CheckDispelFilter("poison") then
				warnNeurotoxinDispel:Show(args.destName)
				warnNeurotoxinDispel:Play("helpdispel")
			elseif args:IsPlayer() then
				warnNeurotoxin:Show()
				warnNeurotoxin:Play("stopmove")
			end
		elseif spellId == 272659 and not args:IsDestTypePlayer() and self:AntiSpam(3, 3) then
			warnElectrifiedScales:Show(args.destName)
			warnElectrifiedScales:Play("helpdispel")
		elseif spellId == 267027 and args:IsDestTypePlayer() and self:CheckDispelFilter("poison") and self:AntiSpam(3, 4) then
			warnCytotoxin:Show(args.destName)
			warnCytotoxin:Play("helpdispel")
		elseif spellId == 272699 and args:IsDestTypePlayer() and self:CheckDispelFilter("poison") and self:AntiSpam(3, 4) then
			warnVenomousSpit:Show(args.destName)
			warnVenomousSpit:Play("helpdispel")
		elseif spellId == 268013 and args:IsDestTypePlayer() and self:CheckDispelFilter("magic") and self:AntiSpam(3, 8) then
			warnFlameShock:Show(args.destName)
			warnFlameShock:Play("helpdispel")
		elseif spellId == 268008 and args:IsDestTypePlayer() and self:CheckDispelFilter("magic") and self:AntiSpam(3, 8) then
			warnSnakeCharm:Show(args.destName)
			warnSnakeCharm:Play("helpdispel")
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if not self.Options.Enabled then return end
		local spellId = args.spellId
		if spellId == 268705 and self:AntiSpam(3, 5) then
			warnDustCloud:Show()
			warnDustCloud:Play("moveboss")
		end
	end

	--Events not in combat log
	function mod:UNIT_SPELLCAST_SUCCEEDED(_, _, spellId)
		if spellId == 272823 then
			--local guid = UnitGUID(uId)
			--if self:IsValidWarning(guid, uId) then
				self:SendSync("CallLightning")
			--end
		end
	end

	function mod:OnSync(msg)
		if msg == "CallLightning" and self:AntiSpam(4, 7) then
			warnCallLightning:Show()
			warnCallLightning:Play("watchstep")
		end
	end
end
