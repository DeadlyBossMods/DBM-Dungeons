if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("VortexPinnacleTrash", "DBM-Party-Cataclysm", 8)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)
mod:SetZone(657)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 88061 88010 88201 88194 87762 87761 87779 411012 411000 410870 410999 411002 411001 413385",
	"SPELL_CAST_SUCCESS 88055 87759 87923 411004 410998",
	"SPELL_AURA_APPLIED 88171 88186 88010 410870 87726",
--	"SPELL_AURA_APPLIED_DOSE",
	"SPELL_AURA_REMOVED 87726",
	"UNIT_DIED"
)

--[[

--]]
--TODO, verify cyclone can actually be interrupted
--TODO, empyrean assassin stack alerts? https://www.wowhead.com/spell=88182/lethargic-poison
--TODO can chilling Blast be side stepped?
--TODO, timer for Air Nova-87933 ?
--TODO, maybe wind blast timer off by default? a lot of those mobs can be up at once
--TODO, hurricane no longer exists in 10.1?
--TODO, "Rushing Wind-410873-npc:45477-0001271105 = pull:144.6, 17.0", -- [70] ?
--TODO, spell interrupt for https://www.wowhead.com/ptr/spell=410760/wind-bolt ?
--NOTE: if 10.1 values differ from 10.0 values for timers, retain both for classic cataclysm
--[[
(ability.id = 88061 or ability.id = 88010 or ability.id = 88201 or ability.id = 88194 or ability.id = 87762 or ability.id = 87761 or ability.id = 87779 or ability.id = 411012 or ability.id = 411000 or ability.id = 410870 or ability.id = 410999 or ability.id = 411002 or ability.id = 411001 or ability.id = 413385) and type = "begincast"
 or (ability.id = 88055 or ability.id = 87759 or ability.id = 87923 or ability.id = 411004 or ability.id = 410998) and type = "cast"
--]]
--Regular Warnings
local warnCyclone								= mod:Warning({type = "target", spellId = 88010, color = 3, noFilter = true, legacyOption = "announce88010target"})
local warnGaleStrike							= mod:Warning({type = "cast", spellId = 88061, color = 2, optionDefault = "Tank|Healer|MagicDispeller", legacyOption = "announce88061cast"})
local warnIcyBuffet								= mod:Warning({type = "cast", spellId = 88194, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce88194cast"})
local warnRally									= mod:Warning({type = "cast", spellId = 87761, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce87761cast"})
local warnHealingWell							= mod:Warning({type = "cast", spellId = 88201, color = 1, legacyOption = "announce88201cast"})
local warnWindblast								= mod:Warning({type = "spell", spellId = 87923, color = 1, optionDefault = "RemoveMagic|Tank", legacyOption = "announce87923spell"})
local warnLightningLash							= mod:Warning({type = "target", spellId = 87762, color = 2, legacyOption = "announce87762target"})

--Special Warnings
local warnStormSurge						= mod:Warning({type = "run", spellId = 88055, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn88055run"})--Mob is immune to displacements and interrupts, this is an 8 yard range run out

local warnLightningLashMoveTo						= mod:Warning({type = "moveto", spellId = 87762, color = 1, special = true, voiceVersion = 2, voice = "findshelter", legacyOption = "SpecWarn87762moveto"})
local warnCycloneInterrupt							= mod:Warning({type = "interrupt", spellId = 88010, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn88010interrupt"})
local warnGreaterHeal						= mod:Warning({type = "interrupt", spellId = 87779, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn87779interrupt"})
local warnVaporForm							= mod:Warning({type = "dispel", spellId = 88186, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn88186dispel"})
local warnGTFO								= mod:Warning({type = "gtfo", spellId = 88171, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn88171gtfo"})

local timerCycloneCD							= mod:NewCDNPTimer(19.4, 88010, nil, nil, nil, 3)--19.4-21
local timerStormSurgeCD							= mod:NewCDNPTimer(16.1, 88055, nil, nil, nil, 2)
local timerGaleStrikeCD							= mod:NewCDNPTimer(17, 88061, nil, "Tank|Healer|MagicDispeller", nil, 5, nil, DBM_COMMON_L.MAGIC_ICON)--Retail 10.0 value
local timerRallyCD								= mod:NewCDNPTimer(26.7, 87761, nil, nil, nil, 5)
local timerShockwaveCD							= mod:NewCDNPTimer(20.2, 87759, nil, "Tank|Healer", nil, 3)
local timerIcyBuffetCD							= mod:NewCDNPTimer(22.6, 88194, nil, "Tank|Healer", nil, 3)
local timerWindBlastCD							= mod:NewCDNPTimer(10.1, 87923, nil, "Tank|MagicDispeller", nil, 5, nil, DBM_COMMON_L.MAGIC_ICON)--Retail 10.0 value

local timerLightningLashCD						= mod:NewCDNPTimer(19, 87762, nil, nil, nil, 3)

local timerGreaterHealCD						= mod:NewCDNPTimer(14.1, 87779, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--Post retial May 30th 2023 hotfix, in cataclysm this will still be like 3 second CD

local warnCloudGuard, warnPressurizedBlast, warnBombCyclone, warnWindFlurry, warnLethalCurrent, warnOverloadGroundingField
local warnTurbulence, warnChillingBreath, warnOverloadGroundingFieldRun
local timerCloudGuardCD, timerPressurizedBlastCD, timerBombCycloneCD, timerTurbulenceCD, timerWindFlurryCD, timerOverloadGroundingFieldCD
if mod:IsRetail() then
	--Regular Warnings
	warnCloudGuard								= mod:Warning({type = "cast", spellId = 411000, color = 1, legacyOption = "announce411000cast"})
	warnPressurizedBlast						= mod:Warning({type = "cast", spellId = 410999, color = 3, legacyOption = "announce410999cast"})
	warnBombCyclone								= mod:Warning({type = "spell", spellId = 411005, color = 2, legacyOption = "announce411005spell"})
	warnWindFlurry								= mod:Warning({type = "spell", spellId = 410998, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce410998spell"})
	warnLethalCurrent							= mod:Warning({type = "cast", spellId = 411001, color = 3, legacyOption = "announce411001cast"})
	warnOverloadGroundingField					= mod:Warning({type = "cast", spellId = 413385, color = 3, legacyOption = "announce413385cast"})

	--Special Warnings
	warnTurbulence							= mod:Warning({type = "spell", spellId = 411002, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn411002spell"})
	warnChillingBreath						= mod:Warning({type = "dodge", spellId = 411012, color = 2, special = true, voiceVersion = 2, voice = "breathsoon", legacyOption = "SpecWarn411012dodge"})
	warnOverloadGroundingFieldRun				= mod:Warning({type = "run", spellId = 413385, color = 4, special = true, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn413385run"})

	timerCloudGuardCD							= mod:NewCDNPTimer(19.1, 411000, nil, nil, nil, 5)
	timerPressurizedBlastCD						= mod:NewCDNPTimer(21.8, 410999, nil, nil, nil, 2)
	timerBombCycloneCD							= mod:NewCDNPTimer(15.7, 411005, nil, nil, nil, 3)--15.9-17.1
	timerTurbulenceCD							= mod:NewCDNPTimer(32.8, 411002, nil, nil, nil, 2)
	timerWindFlurryCD							= mod:NewCDNPTimer(10.1, 410998, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	timerOverloadGroundingFieldCD				= mod:NewCDNPTimer(20.5, 413385, nil, nil, nil, 3)
end

--local playerName = UnitName("player")

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 GTFO

local groundingName = DBM:GetSpellName(87726)
local playerGrounded = false

function mod:LitTarget(targetname)
	if not targetname then return end
	if targetname == UnitName("player") then
		warnLightningLashMoveTo:Show(groundingName)
		warnLightningLashMoveTo:Play("findshelter")
	else
		warnLightningLash:Show(targetname)
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if not self:IsValidWarning(args.sourceGUID) then return end
	if spellId == 88061 then
		timerGaleStrikeCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnGaleStrike:Show()
		end
	elseif spellId == 88010 or spellId == 410870 then--Pre 10.1, post 10.1
		timerCycloneCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnCycloneInterrupt:Show(args.sourceName)
			warnCycloneInterrupt:Play("kickcast")
		end
	elseif spellId == 87762 then
		timerLightningLashCD:Start(nil, args.sourceGUID)
		self:ScheduleMethod(0.2, "BossTargetScanner", args.sourceGUID, "LitTarget", 0.1, 8)
	elseif spellId == 87779 then
		timerGreaterHealCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnGreaterHeal:Show(args.sourceName)
			warnGreaterHeal:Play("kickcast")
		end
	elseif spellId == 88201 then--No throttle on purpose. this particular spell always needs awareness
		warnHealingWell:Show()
	elseif spellId == 88194 then
		timerIcyBuffetCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnIcyBuffet:Show()
		end
	elseif spellId == 87761 then
		timerRallyCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnRally:Show()
		end
	elseif spellId == 411012 and self:AntiSpam(2, 2) then
		warnChillingBreath:Show()
		warnChillingBreath:Play("breathsoon")
	elseif spellId == 411000 then
		timerCloudGuardCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 6) then
			warnCloudGuard:Show()
		end
	elseif spellId == 410999 then
		timerPressurizedBlastCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 6) then
			warnPressurizedBlast:Show()
		end
	elseif spellId == 411002 then
		timerTurbulenceCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 4) then
			warnTurbulence:Show()
			warnTurbulence:Play("aesoon")
		end
--		warnTurbulence:ScheduleVoice("pushbackincoming")
	elseif spellId == 411002 and self:AntiSpam(3, 6) then
		warnLethalCurrent:Show()
	elseif spellId == 413385 then
		timerOverloadGroundingFieldCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 1) then
			if playerGrounded then
				warnOverloadGroundingFieldRun:Show()
				warnOverloadGroundingFieldRun:Play("justrun")
			else
				warnOverloadGroundingField:Show()
			end
		end
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 88055 then
		timerStormSurgeCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 1) then
			warnStormSurge:Show()
			warnStormSurge:Play("justrun")
		end
	elseif spellId == 87759 then
		timerShockwaveCD:Start(nil, args.sourceGUID)
	elseif spellId == 87923 then
		timerWindBlastCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnWindblast:Show()
		end
	elseif spellId == 411004 then
		timerBombCycloneCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 6) then
			warnBombCyclone:Show()
		end
	elseif spellId == 410998 then
		timerWindFlurryCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnWindFlurry:Show()
		end
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 88010 or spellId == 410870 then
		warnCyclone:Show(args.destName)
	elseif spellId == 88171 and args:IsPlayer() and self:AntiSpam(2, 7) then
		warnGTFO:Show(args.spellName)
		warnGTFO:Play("watchfeet")
	elseif spellId == 88186 and self:AntiSpam(4, 5) then
		warnVaporForm:Show(args.destName)
		warnVaporForm:Play("helpdispel")
	elseif spellId == 87726 and args:IsPlayer() then
		playerGrounded = true
	end
end
--mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 87726 and args:IsPlayer() then
		playerGrounded = false
	end
end

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 45928 then--Executor of the Caliph
		timerRallyCD:Stop(args.destGUID)
		timerShockwaveCD:Stop(args.destGUID)
	elseif cid == 45915 then--Armored Mistral
		timerGaleStrikeCD:Stop(args.destGUID)--Old
		timerStormSurgeCD:Stop(args.destGUID)--Old
		if self:IsRetail() then
			timerCloudGuardCD:Stop(args.destGUID)--New
			timerPressurizedBlastCD:Stop(args.destGUID)--New
		end
	elseif cid == 45919 then--Young Storm Dragon
		timerIcyBuffetCD:Stop(args.destGUID)
	elseif cid == 45912 then--Wild Vortex
		timerCycloneCD:Stop(args.destGUID)
	elseif cid == 45477 then--Gust Soldier
		timerWindBlastCD:Stop(args.destGUID)
		if self:IsRetail() then
			timerWindFlurryCD:Stop(args.destGUID)
		end
	elseif cid == 45917 and self:IsRetail() then--Cloud Prince
		timerBombCycloneCD:Stop(args.destGUID)
		timerTurbulenceCD:Stop(args.destGUID)
	elseif cid == 45930 then--Minster of Air
		timerLightningLashCD:Stop(args.destGUID)
		if self:IsRetail() then
			timerOverloadGroundingFieldCD:Stop(args.destGUID)
		end
	elseif cid == 45935 then--Temple Adept
		timerGreaterHealCD:Stop(args.destGUID)
	end
end

--[[
function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if spellId == 340324 and destGUID == UnitGUID("player") and self:AntiSpam(2, 4) then
		warnGTFO:Show(spellName)
		warnGTFO:Play("watchfeet")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE
--]]
