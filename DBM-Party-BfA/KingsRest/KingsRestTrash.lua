local mod	= DBM:NewMod("KingsRestTrash", "DBM-Party-BfA", 3)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetZone(1762)
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

if DBM:IsRestricted() then
	mod:AddAuraSoundOption(269936, true, 269936, 1, 1, "fixateyou", 19, 0)--Fixate
	mod:AddAuraSoundOption(1302028, "Tank", 1302028, 1, 1, "defensive", 2, 0)--Soul Crush
	mod:AddAuraSoundOption(271555, true, 271555, 1, 1, "stunyou", 19, 0)--Entomb
	mod:AddAuraSoundOption(270492, true, 270492, 1, 1, "stunyou", 19, 0)--Hex
	mod:AddAuraSoundOption(267763, "RemoveDisease", 267763, 1, 3, "helpdispel", 2, 0)--Wretched Discharge (applies to everyone, so warning it wasn't kicked important)
	mod:AddAuraSoundOption(269972, "RemoveCurse", 269972, 1, 3, "helpdispel", 2, 0)--Hex Volley (same as above)
	mod:AddAuraSoundOption(270292, true, 270292, 1, 2, "watchfeet", 8, 0)--Purifying Flame
else
	mod:RegisterEvents(
		"SPELL_CAST_START 270003 269973 270923 270889 270901 270084 270872 270293 270284 270492 270482 270514 270507",
		"SPELL_AURA_APPLIED 269976 270927 270920 270865 271640 271561 269936",
		"SPELL_AURA_REMOVED 271640",
		"SPELL_CAST_SUCCESS 270500 270497 270930",
		"CHAT_MSG_RAID_BOSS_EMOTE",
		"UNIT_SPELLCAST_SUCCEEDED"
	)

	--TODO, target scan Deadeye Shot?
	--TODO, target scan Poison Barrage?
	--TODO, verify Wail of Mourning event, not sure if applied or start
	--Regular Warnings
	local warnAxeBarrage				= mod:Warning({type = "cast", spellId = 270084, color = 3, legacyOption = "announce270084cast"})
	local warnAxeShadowWhirl			= mod:Warning({type = "cast", spellId = 270872, color = 2, legacyOption = "announce270872cast"})
	local warnBloodedLeap				= mod:Warning({type = "cast", spellId = 270482, color = 2, legacyOption = "announce270482cast"})
	local warnEntomb					= mod:Warning({type = "target", spellId = 267702, color = 2, noFilter = true, legacyOption = "announce267702target"})
	local warnPoisonBarrage				= mod:Warning({type = "target", spellId = 270507, color = 3, legacyOption = "announce270507target"})
	local warnPoolofDarkness			= mod:Warning({type = "spell", spellId = 272014, color = 2, legacyOption = "announce272014spell"})

	--Special Warnings
	local warnWailofMourning		= mod:Warning({type = "spell", spellId = 271561, color = 2, special = true, optionDefault = "Healer", voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn271561spell"})
	local warnSupressionSlam		= mod:Warning({type = "dodge", spellId = 270003, color = 2, special = true, optionVersion = 2, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn270003dodge2"})
	local warnPurificationStrike	= mod:Warning({type = "dodge", spellId = 270293, color = 1, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn270293dodge"})
	local warnPurificationBeam		= mod:Warning({type = "dodge", spellId = 270284, color = 2, special = true, voiceVersion = 8, voice = "behindmob", legacyOption = "SpecWarn270284dodge"})
	local warnGroundCrush			= mod:Warning({type = "dodge", spellId = 270514, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn270514dodge"})
	local warnDarkShot				= mod:Warning({type = "dodge", spellId = 270930, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn270930dodge"})
	local warnDeathlyChill			= mod:Warning({type = "interrupt", spellId = 269973, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn269973interrupt"})
	local warnShadowBolt			= mod:Warning({type = "interrupt", spellId = 270923, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn270923interrupt"})
	local warnInduceRegeneration	= mod:Warning({type = "interrupt", spellId = 270901, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn270901interrupt"})
	local warnHex					= mod:Warning({type = "interrupt", spellId = 270492, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn270492interrupt"})
	local warnBladestorm			= mod:Warning({type = "run", spellId = 270927, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn270927run"})
	local warnChannelLighting		= mod:Warning({type = "run", spellId = 270889, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn270889run"})
	local warnSeduction				= mod:Warning({type = "dispel", spellId = 270920, color = 1, special = true, optionDefault = "RemoveMagic", optionVersion = 2, voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn270920dispel2"})
	local warnAncestralFury			= mod:Warning({type = "dispel", spellId = 269976, color = 1, special = true, optionDefault = "RemoveEnrage", optionVersion = 2, voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn269976dispel2"})
	local warnHiddenBladeDispel		= mod:Warning({type = "dispel", spellId = 270865, color = 1, special = true, optionDefault = "RemovePoison", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn270865dispel"})
	local warnHuntingLeap			= mod:Warning({type = "you", spellId = 270500, color = 1, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn270500you"})
	local yellHuntingLeap				= mod:NewYell(270500)
	local warnEntombYou				= mod:Warning({type = "you", spellId = 267702, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn267702you"})
	local yellEntomb					= mod:NewYell(267702)
	local warnDarkRevelation		= mod:Warning({type = "moveaway", spellId = 271640, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn271640moveaway"})
	local yellDarkRevelation			= mod:NewYell(271640)
	local yellDarkRevelationFades		= mod:NewShortFadesYell(271640)
	local warnPoisonBarrageMoveAway			= mod:Warning({type = "moveaway", spellId = 270507, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn270507moveaway"})
	local yellPoisonBarrage				= mod:NewYell(270507)
	local yellPoisonBarrageFades		= mod:NewShortFadesYell(270507)
	local warnFixate				= mod:Warning({type = "run", spellId = 269936, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn269936run"})
	local yellFixate					= mod:NewYell(269936, nil, false)
	local warnHiddenBlade			= mod:Warning({type = "moveaway", spellId = 270865, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn270865moveaway"})
	local warnHealingTideTotem		= mod:Warning({type = "switch", spellId = 143474, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "attacktotem", legacyOption = "SpecWarn143474switch"})

	function mod:BarrageTarget(targetname)
		if not targetname then return end
		if targetname == UnitName("player") and self:AntiSpam(4, 8) then
			warnPoisonBarrageMoveAway:Show()
			warnPoisonBarrageMoveAway:Play("runout")
			yellPoisonBarrage:Yell()
			yellPoisonBarrageFades:Countdown(4)
		else
			warnPoisonBarrage:Show(targetname)
		end
	end

	function mod:SPELL_CAST_START(args)
		if not self.Options.Enabled then return end
		local spellId = args.spellId
		if spellId == 270003 and self:AntiSpam(3, 1) then
			warnSupressionSlam:Show()
			warnSupressionSlam:Play("shockwave")
		elseif spellId == 269973 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnDeathlyChill:Show(args.sourceName)
			warnDeathlyChill:Play("kickcast")
		elseif spellId == 270923 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnShadowBolt:Show(args.sourceName)
			warnShadowBolt:Play("kickcast")
		elseif spellId == 270901 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnInduceRegeneration:Show(args.sourceName)
			warnInduceRegeneration:Play("kickcast")
		elseif spellId == 270492 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnHex:Show(args.sourceName)
			warnHex:Play("kickcast")
		elseif spellId == 270889  and self:AntiSpam(3, 6) then
			warnChannelLighting:Show()
			warnChannelLighting:Play("justrun")
		elseif spellId == 270084 and self:AntiSpam(4, 2) then
			warnAxeBarrage:Show()
		elseif spellId == 270872 and self:AntiSpam(4, 3) then
			warnAxeShadowWhirl:Show()
		elseif spellId == 270482 and self:AntiSpam(4, 4) then
			warnBloodedLeap:Show()
		elseif spellId == 270293 and self:AntiSpam(3, 5) then
			warnPurificationStrike:Show()
			warnPurificationStrike:Play("watchstep")
		elseif spellId == 270284 then
			warnPurificationBeam:Show()
			warnPurificationBeam:Play("behindmob")
		elseif spellId == 270514 and self:AntiSpam(3, 5) then
			warnGroundCrush:Show()
			warnGroundCrush:Play("watchstep")
		elseif spellId == 270507 then
			self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "BarrageTarget", 0.1, 8)
		end
	end

	function mod:SPELL_AURA_APPLIED(args)
		if not self.Options.Enabled then return end
		local spellId = args.spellId
		if spellId == 269976 then
			warnAncestralFury:Show(args.destName)
			warnAncestralFury:Play("helpdispel")
		elseif spellId == 270927 and self:AntiSpam(3, 6) then
			warnBladestorm:Show()
			warnBladestorm:Play("justrun")
		elseif spellId == 270920 and self:CheckDispelFilter("magic") then
			warnSeduction:Show(args.destName)
			warnSeduction:Play("helpdispel")
		elseif spellId == 270865 and args:IsDestTypePlayer() and self:AntiSpam(3, args.destName) then
			if args:IsPlayer() then
				warnHiddenBlade:Show()
				warnHiddenBlade:Play("runout")
			elseif self:CheckDispelFilter("poison") then
				warnHiddenBladeDispel:Show(args.destName)
				warnHiddenBladeDispel:Play("helpdispel")
			end
		elseif spellId == 271640 and args:IsPlayer() then
			warnDarkRevelation:Show()
			warnDarkRevelation:Play("runout")
			yellDarkRevelation:Yell()
			yellDarkRevelationFades:Countdown(10)
		elseif spellId == 269936 and args:IsPlayer() and self:AntiSpam(3, 9) then
			warnFixate:Show()
			warnFixate:Play("justrun")
			yellFixate:Yell()
		elseif spellId == 271561 and self:AntiSpam(4, 7) then
			warnWailofMourning:Show()
			warnWailofMourning:Play("aesoon")
		end
	end

	function mod:SPELL_AURA_REMOVED(args)
		if not self.Options.Enabled then return end
		local spellId = args.spellId
		if spellId == 271640 and args:IsPlayer() then
			yellDarkRevelationFades:Cancel()
		end
	end

	function mod:SPELL_CAST_SUCCESS(args)
		if not self.Options.Enabled then return end
		local spellId = args.spellId
		if spellId == 270500 and args:IsPlayer() then
			warnHuntingLeap:Show()
			warnHuntingLeap:Play("runaway")
			yellHuntingLeap:Yell()
		elseif spellId == 270497 then
			warnHealingTideTotem:Show()
			warnHealingTideTotem:Play("attacktotem")
		elseif spellId == 270930 and self:AntiSpam(3, 5) then
			warnDarkShot:Show()
			warnDarkShot:Play("watchstep")
		end
	end

	--Same time as SPELL_CAST_START but has target information
	function mod:CHAT_MSG_RAID_BOSS_EMOTE(msg, _, _, _, targetname)
		if msg:find("spell:267702") then
			if targetname and self:AntiSpam(5, targetname) then
				if targetname == UnitName("player") then
					warnEntombYou:Show()
					warnEntombYou:Play("targetyou")
					yellEntomb:Yell()
				else
					warnEntomb:Show(targetname)
				end
			end
		end
	end

	function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
		if spellId == 272014 then
			self:SendSync("Pool")
		end
	end

	function mod:OnSync(msg)
		if msg == "Pool" and self:AntiSpam(4, 5) then
			warnPoolofDarkness:Show()
		end
	end
end
