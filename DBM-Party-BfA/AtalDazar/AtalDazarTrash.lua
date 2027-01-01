if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("AtalDazarTrash", "DBM-Party-BfA", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)
mod:SetZone(1763)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 255824 253562 255041 253544 253517 256849 252781 256138 253239 254959 252923 256882 255567 256846 252687",
	"SPELL_CAST_SUCCESS 253583 253721",
	"SPELL_AURA_APPLIED 260666 255824 256849 252781 252687 255814",
	"SPELL_AURA_APPLIED_DOSE 255814",
	"UNIT_DIED"
)

--TODO, target scan Merciless Assault?
--TODO, Reanimation Totem?
--TODO, deadly aim target scan?
--TODO, RP timers
--[[
(ability.id = 255824 or ability.id = 253562 or ability.id = 255041 or ability.id = 253544 or ability.id = 253517 or ability.id = 256849 or ability.id = 252781 or ability.id = 256138 or ability.id = 253239 or ability.id = 254959 or ability.id = 252923 or ability.id = 256882 or ability.id = 255567 or ability.id = 256846 or ability.id = 252687) and type = "begincast"
 or (ability.id = 253583 or ability.id = 253721) and type = "cast"
--]]
--Regular Warnings
local warnBulwarkofJuju				= mod:Warning({type = "spell", spellId = 253721, color = 1, legacyOption = "announce253721spell"})--Add Crowd Control audio
local warnFerventStrike				= mod:Warning({type = "cast", spellId = 256138, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce256138cast"})
local warnMercilessAssault			= mod:Warning({type = "cast", spellId = 253239, color = 2, legacyOption = "announce253239cast"})
local warnDeadlyAim					= mod:Warning({type = "cast", spellId = 256846, color = 2, legacyOption = "announce256846cast"})
local warnSoulburn					= mod:Warning({type = "cast", spellId = 254959, color = 2, optionDefault = false, legacyOption = "announce254959cast"})--Mentioned in guide but not emphasized
local warnTerrifyingScreech			= mod:Warning({type = "cast", spellId = 255041, color = 3, legacyOption = "announce255041cast"})
local warnBwonsamdisMantle			= mod:Warning({type = "cast", spellId = 253544, color = 3, legacyOption = "announce253544cast"})
local warnMendingWord				= mod:Warning({type = "cast", spellId = 253517, color = 3, legacyOption = "announce253517cast"})
local warnUnstableHex				= mod:Warning({type = "cast", spellId = 252781, color = 3, legacyOption = "announce252781cast"})
local warnRendingMaul				= mod:Warning({type = "stack", spellId = 255814, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce255814stack"})
--local warnFrenziedCharge			= mod:Warning({type = "target", spellId = 255567, color = 3, noFilter = true})

--Special Warnings
local warnWildThrash			= mod:Warning({type = "spell", spellId = 256882, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn256882spell"})
local warnVenomfangStrike		= mod:Warning({type = "defensive", spellId = 252687, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn252687defensive"})
local warnUnstableHexSelf		= mod:Warning({type = "moveaway", spellId = 252781, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn252781moveaway"})
local yellUnstableHex				= mod:NewYell(252781)
local warnFrenziedChargeDodge		= mod:Warning({type = "dodge", spellId = 255567, color = 2, special = true, voiceVersion = 2, voice = "chargemove", legacyOption = "SpecWarn255567dodge"})
local yellFrenziedCharge			= mod:NewYell(255567)
local warnFanaticsRage			= mod:Warning({type = "interrupt", spellId = 255824, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn255824interrupt"})
local warnWildFire				= mod:Warning({type = "interrupt", spellId = 253562, color = 1, special = true, optionDefault = false, optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn253562interrupt2"})
local warnFieryEnchant			= mod:Warning({type = "interrupt", spellId = 253583, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn253583interrupt"})
local warnTerrifyingScreechInterrupt		= mod:Warning({type = "interrupt", spellId = 255041, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn255041interrupt"})
local warnBwonsamdisMantleInterrupt		= mod:Warning({type = "interrupt", spellId = 253544, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn253544interrupt"})
local warnMendingWordInterrupt			= mod:Warning({type = "interrupt", spellId = 253517, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn253517interrupt"})
local warnDinoMight				= mod:Warning({type = "interrupt", spellId = 256849, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn256849interrupt"})
local warnUnstableHexInterrupt			= mod:Warning({type = "interrupt", spellId = 252781, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn252781interrupt"})
local warnVenomBlast			= mod:Warning({type = "interrupt", spellId = 252923, color = 1, special = true, optionDefault = false, optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn252923interrupt2"})
local warnTransfusion			= mod:Warning({type = "moveto", spellId = 260666, color = 3, special = true, voiceVersion = 2, voice = "takedamage", legacyOption = "SpecWarn260666moveto"})
local warnFanaticsRageDispel	= mod:Warning({type = "dispel", spellId = 255824, color = 1, special = true, optionDefault = "RemoveEnrage", optionVersion = 2, voiceVersion = 2, voice = "enrage", legacyOption = "SpecWarn255824dispel2"})
local warnDinoMightDispel		= mod:Warning({type = "dispel", spellId = 256849, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn256849dispel"})
local warnVenomfangStrikeDispel	= mod:Warning({type = "dispel", spellId = 252687, color = 1, special = true, optionDefault = "RemovePoison", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn252687dispel"})

local timerFieryEnchantCD			= mod:NewCDNPTimer(15.3, 253583, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--More Data needed
local timerMendingWardCD			= mod:NewCDNPTimer(13.3, 253517, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerFerventStrikeCD			= mod:NewCDNPTimer(12.1, 256138, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)--17-19
local timerFanaticsRageCD			= mod:NewCDNPTimer(20.2, 255824, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerMercilessAssaultCD		= mod:NewCDNPTimer(9.8, 253239, nil, nil, nil, 3)
local timerBwonsamdisMantleCD		= mod:NewCDNPTimer(20.5, 253544, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerSoulburnCD				= mod:NewCDNPTimer(13.3, 254959, nil, nil, nil, 3)
local timerTerrifyingScreechCD		= mod:NewCDNPTimer(18.2, 255041, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--Could be 17, watch for debug
local timerVenomfangStrikeCD		= mod:NewCDNPTimer(15.3, 252687, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerBulwarkofJujuCD			= mod:NewCDNPTimer(22.2, 253721, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerHexCD					= mod:NewCDNPTimer(18.1, 252781, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerFrenziedChargeCD			= mod:NewCDNPTimer(13.3, 255567, nil, nil, nil, 3)--13.3-18.2
local timerWildThrashCD				= mod:NewCDNPTimer(13.3, 256882, nil, nil, nil, 3)--13.3-18.2
local timerDinoMightCD				= mod:NewCDNPTimer(14.5, 256849, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--More data needed
local timerDeadeyeAimCD				= mod:NewCDNPTimer(10.9, 256846, nil, nil, nil, 3)--10.9-20

local taintedBlood = DBM:GetSpellName(255558)

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 off interrupt, 8 gtfo

function mod:ChargeTarget(targetname)
	if not targetname then return end
--	warnFrenziedCharge:Show(targetname)
	if targetname == UnitName("player") then
		yellFrenziedCharge:Yell()
	end
end

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	if not self:IsValidWarning(args.sourceGUID) then return end
	local spellId = args.spellId
	if spellId == 255824 then
		timerFanaticsRageCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnFanaticsRage:Show(args.sourceName)
			warnFanaticsRage:Play("kickcast")
		end
	elseif spellId == 253562 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnWildFire:Show(args.sourceName)
			warnWildFire:Play("kickcast")
		end
	elseif spellId == 255041 then
		timerTerrifyingScreechCD:Start(nil, args.sourceGUID)
		if (warnTerrifyingScreechInterrupt.option and self.Options[warnTerrifyingScreechInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnTerrifyingScreechInterrupt:Show(args.sourceName)
			warnTerrifyingScreechInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnTerrifyingScreech:Show()
		end
	elseif spellId == 253544 then
		timerBwonsamdisMantleCD:Start(nil, args.sourceGUID)
		if (warnBwonsamdisMantleInterrupt.option and self.Options[warnBwonsamdisMantleInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnBwonsamdisMantleInterrupt:Show(args.sourceName)
			warnBwonsamdisMantleInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnBwonsamdisMantle:Show()
		end
	elseif spellId == 253517 then
		timerMendingWardCD:Start(nil, args.sourceGUID)
		if (warnMendingWordInterrupt.option and self.Options[warnMendingWordInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnMendingWordInterrupt:Show(args.sourceName)
			warnMendingWordInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnMendingWord:Show()
		end
	elseif spellId == 256849 then
		timerDinoMightCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnDinoMight:Show(args.sourceName)
			warnDinoMight:Play("kickcast")
		end
	elseif spellId == 252781 then
		timerHexCD:Start(nil, args.sourceGUID)
		if (warnUnstableHexInterrupt.option and self.Options[warnUnstableHexInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnUnstableHexInterrupt:Show(args.sourceName)
			warnUnstableHexInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnUnstableHex:Show()
		end
	elseif spellId == 252923 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnVenomBlast:Show(args.sourceName)
			warnVenomBlast:Play("kickcast")
		end
	elseif spellId == 256138 then
		timerFerventStrikeCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnFerventStrike:Show()
		end
	elseif spellId == 253239 then
		timerMercilessAssaultCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 6) then
			warnMercilessAssault:Show()
		end
	elseif spellId == 254959 then
		timerSoulburnCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 6) then
			warnSoulburn:Show()
		end
	elseif spellId == 256882 then
		timerWildThrashCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 4) then
			warnWildThrash:Show()
			warnWildThrash:Play("aesoon")
		end
	elseif spellId == 255567 then
		timerFrenziedChargeCD:Start(nil, args.sourceGUID)
		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "ChargeTarget", 0.1, 6)
		warnFrenziedChargeDodge:Show()
		warnFrenziedChargeDodge:Play("chargemove")
	elseif spellId == 256846 then
		timerDeadeyeAimCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 6) then
			warnDeadlyAim:Show()
		end
	elseif spellId == 252687 then
		timerVenomfangStrikeCD:Start(nil, args.sourceGUID)
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 253583 then
		timerFieryEnchantCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnFieryEnchant:Show(args.sourceName)
			warnFieryEnchant:Play("kickcast")
		end
	elseif spellId == 253721 then
		timerBulwarkofJujuCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 1) then
			warnBulwarkofJuju:Show()
		end
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 260666 and args:IsPlayer() then
		warnTransfusion:Show(taintedBlood)
		warnTransfusion:Play("takedamage")
	elseif spellId == 255824 and self:AntiSpam(4, 3) then
		warnFanaticsRageDispel:Show(args.destName)
		warnFanaticsRageDispel:Play("enrage")
	elseif spellId == 256849 and not args:IsDestTypePlayer() and self:AntiSpam(4, 3) then
		warnDinoMightDispel:Show(args.destName)
		warnDinoMightDispel:Play("helpdispel")
	elseif spellId == 252781 and args:IsPlayer() then
		warnUnstableHexSelf:Show()
		warnUnstableHexSelf:Play("runout")
		yellUnstableHex:Yell()
	elseif spellId == 252687 and args:IsDestTypePlayer() then
		if args:IsPlayer() then
			warnVenomfangStrike:Show()
			warnVenomfangStrike:Play("defensive")
		elseif self:CheckDispelFilter("poison") then
			warnVenomfangStrikeDispel:Show(args.destName)
			warnVenomfangStrikeDispel:Play("helpdispel")
		end
	elseif spellId == 255814 then
		local amount = args.amount or 1
		if self:AntiSpam(3, 5) then
			warnRendingMaul:Show(args.destName, amount)
		end
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 127799 then--Dazar'ai Honor Guard
		timerFerventStrikeCD:Stop(args.destGUID)
	elseif cid == 122971 then--dazarai-juggernaut
		timerMercilessAssaultCD:Stop(args.destGUID)
		timerFanaticsRageCD:Stop(args.destGUID)
	elseif cid == 122973 then--dazarai-confessor
		timerMendingWardCD:Stop(args.destGUID)
		timerBwonsamdisMantleCD:Stop(args.destGUID)
	elseif cid == 122972 then--dazarai-augur
		timerFieryEnchantCD:Stop(args.destGUID)
	elseif cid == 122984 then--dazarai-colossus
		timerSoulburnCD:Stop(args.destGUID)
	elseif cid == 127879 then--shieldbearer-of-zul
		timerBulwarkofJujuCD:Stop(args.destGUID)
	elseif cid == 122969 then--zanchuli-witch-doctor
		timerHexCD:Stop(args.destGUID)
	elseif cid == 128434 then--feasting-skyscreamer
		timerTerrifyingScreechCD:Stop(args.destGUID)
	elseif cid == 129552 then--monzumi
		timerWildThrashCD:Stop(args.destGUID)
	elseif cid == 128455 then--tlonja
		timerFrenziedChargeCD:Stop(args.destGUID)
	elseif cid == 129553 then--dinomancer-kisho
		timerDinoMightCD:Stop(args.destGUID)
		timerDeadeyeAimCD:Stop(args.destGUID)
	elseif cid == 122970 then--Shadowblade Stalker
		timerVenomfangStrikeCD:Stop(args.destGUID)
	end
end
