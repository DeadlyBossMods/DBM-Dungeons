local mod	= DBM:NewMod("HoVTrash", "DBM-Party-Legion", 4)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
--mod:SetModelID(47785)
mod:SetZone(1477)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
--	"SPELL_CAST_START 199805 192563 199726 191508 199210 198892 198934 215433 210875 192158 200901 198595 192288",
--	"SPELL_AURA_APPLIED 215430",
--	"SPELL_AURA_REMOVED 215430",
--	"UNIT_DIED",
	"GOSSIP_SHOW"
)

--TODO wicked dagger (199674)?
--TODO, HIGH chance most nameplate timers are wrong in Legion Remix, if so they'll be disabled in remix with "not self:IsRemix()" checks
--local warnCrackle					= mod:Warning({type = "target", spellId = 199805, color = 1, legacyOption = "announce199805target"})
--local warnCracklingStorm			= mod:Warning({type = "target", spellId = 198892, color = 1, legacyOption = "announce198892target"})
--local warnThunderousBolt			= mod:Warning({type = "cast", spellId = 198595, color = 2, legacyOption = "announce198595cast"})
--local warnCleansingFlame			= mod:Warning({type = "cast", spellId = 192563, color = 3, legacyOption = "announce192563cast"})
--local warnHolyRadiance				= mod:Warning({type = "cast", spellId = 215433, color = 2, legacyOption = "announce215433cast"})
--local warnRuneOfHealing				= mod:Warning({type = "cast", spellId = 198934, color = 2, legacyOption = "announce198934cast"})
--
--local warnBlastofLight			= mod:Warning({type = "dodge", spellId = 191508, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn191508dodge"})
--local warnPenetratingShot		= mod:Warning({type = "dodge", spellId = 199210, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn199210dodge"})
--local warnChargePulse			= mod:Warning({type = "dodge", spellId = 210875, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn210875dodge"})
--local warnSanctify				= mod:Warning({type = "dodge", spellId = 192158, color = 2, special = true, voiceVersion = 5, legacyOption = "SpecWarn192158dodge"})
--local warnEyeofStorm			= mod:Warning({type = "moveto", spellId = 200901, color = 2, special = true, voiceVersion = 2, legacyOption = "SpecWarn200901moveto"})
--local warnCrackleYou				= mod:Warning({type = "you", spellId = 199805, color = 1, special = true, voiceVersion = 2, legacyOption = "SpecWarn199805you"})
--local yellCrackle					= mod:NewShortYell(199805)
--local warnCracklingStormYou		= mod:Warning({type = "you", spellId = 198892, color = 1, special = true, voiceVersion = 2, legacyOption = "SpecWarn198892you"})
--local yellCracklingStorm			= mod:NewShortYell(198892)
--local warnThunderstrike			= mod:Warning({type = "moveaway", spellId = 215430, color = 1, special = true, voiceVersion = 2, legacyOption = "SpecWarn215430moveaway"})
--local yellThunderstrike				= mod:NewShortYell(215430)
--local warnThunderousBoltInterrupt		= mod:Warning({type = "interrupt", spellId = 198595, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn198595interrupt"})
--local warnHolyRadianceInterrupt			= mod:Warning({type = "interrupt", spellId = 215433, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn215433interrupt"})
--local warnRuneOfHealingInterrupt			= mod:Warning({type = "interrupt", spellId = 198934, color = 1, special = true, optionDefault = false, voiceVersion = 2, legacyOption = "SpecWarn198934interrupt"})--Mob can be moved out of it so Holy more important spell to kick
--local warnCleansingFlameInterrupt		= mod:Warning({type = "interrupt", spellId = 192563, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn192563interrupt"})
--local warnUnrulyYell			= mod:Warning({type = "interrupt", spellId = 199726, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn199726interrupt"})
--local warnSearingLight			= mod:Warning({type = "interrupt", spellId = 192288, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, legacyOption = "SpecWarn192288interrupt"})
--
--local timerThunderousBoltCD			= mod:NewCDNPTimer(4.8, 198595, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--6-7
--local timerRuneOfHealingCD			= mod:NewCDNPTimer(17, 198934, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--17-18.2
--local timerHolyRadianceCD			= mod:NewCDNPTimer(18.1, 215433, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--17-18.2
--local timerCleansingFlameCD			= mod:NewCDNPTimer(6.1, 192563, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--6-9
--local timerBlastofLightCD			= mod:NewCDNPTimer(18, 191508, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)--May be lower
--local timerEyeofStormCD				= mod:NewCDNPTimer(25, 200901, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON)
--local timerSanctifyCD				= mod:NewCDNPTimer(25, 192158, nil, nil, nil, 3)--25-30 based on searing light casts since searing light has 6sec ICD lockout

mod:AddGossipOption(true, "Encounter")
--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 generalized, 7 GTFO

--[[
local eyeShortName = DBM:GetSpellName(91320)--Inner Eye

function mod:CrackleTarget(targetname, uId)
	if not targetname then
		warnCrackle:Show(DBM_COMMON_L.UNKNOWN)
		return
	end
	if targetname == UnitName("player") then
		warnCrackleYou:Show()
		warnCrackleYou:Play("targetyou")
		yellCrackle:Yell()
	else
		warnCrackle:Show(targetname)
	end
end

function mod:CracklingStormTarget(targetname, uId)
	if not targetname then
		warnCracklingStorm:Show(DBM_COMMON_L.UNKNOWN)
		return
	end
	if targetname == UnitName("player") then
		warnCracklingStormYou:Show()
		warnCracklingStormYou:Play("targetyou")
		yellCracklingStorm:Yell()
	else
		warnCracklingStorm:Show(targetname)
	end
end

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	if not self:IsValidWarning(args.sourceGUID) then return end
	local spellId = args.spellId
	if spellId == 199805 then
		self:BossTargetScanner(args.sourceGUID, "CrackleTarget", 0.1, 9)
	elseif spellId == 198892 then
		self:BossTargetScanner(args.sourceGUID, "CracklingStormTarget", 0.1, 9)
	elseif spellId == 192563 then
		timerCleansingFlameCD:Start(nil, args.sourceGUID)
		if (warnCleansingFlameInterrupt.option and self.Options[warnCleansingFlameInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnCleansingFlameInterrupt:Show(args.sourceName)
			warnCleansingFlameInterrupt:Play("kickcast")
		elseif self:AntiSpam(2, 5) then
			warnCleansingFlame:Show()
		end
	elseif spellId == 215433 then
		timerHolyRadianceCD:Start(nil, args.sourceGUID)
		if (warnHolyRadianceInterrupt.option and self.Options[warnHolyRadianceInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnHolyRadianceInterrupt:Show(args.sourceName)
			warnHolyRadianceInterrupt:Play("kickcast")
		elseif self:AntiSpam(2, 5) then
			warnHolyRadiance:Show()
		end
	elseif spellId == 198934 then
		timerRuneOfHealingCD:Start(nil, args.sourceGUID)
		if (warnRuneOfHealingInterrupt.option and self.Options[warnRuneOfHealingInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnRuneOfHealingInterrupt:Show(args.sourceName)
			warnRuneOfHealingInterrupt:Play("kickcast")
		elseif self:AntiSpam(2, 5) then
			warnRuneOfHealing:Show()
		end
	elseif spellId == 199726 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnUnrulyYell:Show(args.sourceName)
		warnUnrulyYell:Play("kickcast")
	elseif spellId == 191508 then
		if self:AntiSpam(3, 2) then
			warnBlastofLight:Show()
			warnBlastofLight:Play("shockwave")
		end
		timerBlastofLightCD:Start(nil, args.sourceGUID)
	elseif spellId == 198595 then
		timerThunderousBoltCD:Start(self:IsRemix() and 3.6 or 4.8, args.sourceGUID)
		if (warnThunderousBoltInterrupt.option and self.Options[warnThunderousBoltInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnThunderousBoltInterrupt:Show(args.sourceName)
			warnThunderousBoltInterrupt:Play("kickcast")
		elseif self:AntiSpam(2, 5) then
			warnThunderousBolt:Show()
		end
	elseif spellId == 199210 and self:AntiSpam(3, 2) then
		warnPenetratingShot:Show()
		warnPenetratingShot:Play("shockwave")
	elseif spellId == 210875 and self:AntiSpam(3, 2) then
		warnChargePulse:Show()
		warnChargePulse:Play("watchstep")
	elseif spellId == 192158 then--P1 2 adds
		warnSanctify:Show()
		warnSanctify:Play("watchorb")
		timerSanctifyCD:Start(nil, args.sourceGUID)
	--2/22 01:53:53.948  SPELL_CAST_START,Creature-0-3019-1477-12381-97219-000075B856,"Solsten",0x10a48,0x0,0000000000000000,nil,0x80000000,0x80000000,200901,"Eye of the Storm",0x8
	elseif spellId == 200901 and args:GetSrcCreatureID() == 97219 then
		warnEyeofStorm:Show(eyeShortName)
		warnEyeofStorm:Play("findshelter")
		timerEyeofStormCD:Start(nil, args.sourceGUID)
	elseif spellId == 192288 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnSearingLight:Show(args.sourceName)
			warnSearingLight:Play("kickcast")
		end
		--On fly correct santify which is delayed by the forced ICD of Searing Light casts
		if (timerSanctifyCD:GetRemaining() > 0) and (timerSanctifyCD:GetRemaining() < 6) then
			local elapsed, total = timerSanctifyCD:GetTime()
			local extend = 6 - (total-elapsed)
			DBM:Debug("timerSanctifyCD extended by: "..extend, 2)
			timerSanctifyCD:Update(elapsed, total+extend)
		end
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	if args.spellId == 215430 then
		if args:IsPlayer() then
			warnThunderstrike:Show()
			warnThunderstrike:Play("scatter")
			yellThunderstrike:Yell()
		end
	end
end
--mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	if not self.Options.Enabled then return end
end

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 101637 then--Valarjar Aspirant
		timerBlastofLightCD:Stop(args.destGUID)
	elseif cid == 95834 then--Valajar Mystic
		timerRuneOfHealingCD:Stop(args.destGUID)
		timerHolyRadianceCD:Stop(args.destGUID)
	elseif cid == 97197 then--Valajar Purifier
		timerCleansingFlameCD:Stop(args.destGUID)
	elseif cid ==  95842 then--Valjar Thundercaller
		timerThunderousBoltCD:Stop(args.destGUID)
	elseif cid == 97219 then--Solsten
		timerEyeofStormCD:Stop(args.destGUID)
	elseif cid == 97202 then--Olmyr
		timerSanctifyCD:Stop(args.destGUID)
	end
end
--]]

function mod:GOSSIP_SHOW()
	local gossipOptionID = self:GetGossipID()
	if gossipOptionID then
		if self.Options.AutoGossipEncounter and (gossipOptionID == 44755 or gossipOptionID == 44801 or gossipOptionID == 44802 or gossipOptionID == 44754) then -- Skovald Trash
			self:SelectGossip(gossipOptionID)
		elseif self.Options.AutoGossipEncounter and gossipOptionID == 44910 then -- Odyn
			self:SelectGossip(gossipOptionID, true)
		end
	end
end
