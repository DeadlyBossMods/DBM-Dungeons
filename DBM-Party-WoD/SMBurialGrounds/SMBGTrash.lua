if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("SMBGTrash", "DBM-Party-WoD", 6)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)
mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 152818 152964 153395 398150 153268 398206 156718 394512 164907",
	"SPELL_CAST_SUCCESS 394512",
	"SPELL_AURA_APPLIED 152819",
--	"SPELL_AURA_APPLIED_DOSE 339528",
--	"SPELL_AURA_REMOVED 339525",
	"UNIT_DIED"
)

--[[
(ability.id = 152818 or ability.id = 152964 or ability.id = 153395 or ability.id = 398150 or ability.id = 153268 or ability.id = 398206 or ability.id = 156718 or ability.id = 394512 or ability.id = 164907) and type = "begincast"
--]]
local warnVoidSlash							= mod:Warning({type = "cast", spellId = 164907, color = 3, optionDefault = "Tank|Healer", legacyOption = "announce164907cast"})
local warnDomination						= mod:Warning({type = "cast", spellId = 398150, color = 3, legacyOption = "announce398150cast"})
local warnExhume							= mod:Warning({type = "cast", spellId = 153268, color = 1, legacyOption = "announce153268cast"})
local warnVoidPulse							= mod:Warning({type = "spell", spellId = 152964, color = 2, legacyOption = "announce152964spell"})
local warnBodySlam							= mod:Warning({type = "cast", spellId = 153395, color = 3, legacyOption = "announce153395cast"})

--local yellConcentrateAnima				= mod:NewYell(339525)
--local yellConcentrateAnimaFades			= mod:NewShortFadesYell(339525)
local warnShadowWordFrailty				= mod:Warning({type = "you", spellId = 152819, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn152819you"})
local warnShadowWordFrailtyDispel		= mod:Warning({type = "dispel", spellId = 152819, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn152819dispel"})
local warnShadowMend					= mod:Warning({type = "interrupt", spellId = 152818, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn152818interrupt"})
local warnDeathblast					= mod:Warning({type = "interrupt", spellId = 398206, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn398206interrupt"})
local warnNecroticBurst					= mod:Warning({type = "interrupt", spellId = 156718, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn156718interrupt"})
local warnVoidEruptions					= mod:Warning({type = "dodge", spellId = 394512, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn394512dodge"})
local warnBodySlamDodge						= mod:Warning({type = "dodge", spellId = 153395, color = 2, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn153395dodge"})

local timerShadowMendCD						= mod:NewCDNPTimer(8.5, 152818, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerVoidSlashCD						= mod:NewCDNPTimer(10.9, 164907, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerVoidEruptionsCD					= mod:NewCDNPTimer(19.4, 394512, nil, nil, nil, 3, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerNecroticBurstCD					= mod:NewCDNPTimer(19.4, 156718, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerBodySlamCD						= mod:NewCDNPTimer(14.5, 153395, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)

--local playerName = UnitName("player")

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 152818 then
		timerShadowMendCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnShadowMend:Show(args.sourceName)
			warnShadowMend:Play("kickcast")
		end
	elseif spellId == 398206 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnDeathblast:Show(args.sourceName)
		warnDeathblast:Play("kickcast")
	elseif spellId == 156718 then
		timerNecroticBurstCD:Start(nil, args.sourceGUID)
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnNecroticBurst:Show(args.sourceName)
			warnNecroticBurst:Play("kickcast")
		end
	elseif spellId == 152964 and self:AntiSpam(3, 4) then
		warnVoidPulse:Show()
	elseif spellId == 153395 then
		timerBodySlamCD:Start(nil, args.sourceGUID)--NO clean cancel, cause mob doesn't die, it leaves
		if self:AntiSpam(5, 4) then
			if (warnBodySlamDodge.option and self.Options[warnBodySlamDodge.option]) then
				warnBodySlamDodge:Show()
				warnBodySlamDodge:Play("shockwave")
			else
				warnBodySlam:Show()
			end
		end
	elseif spellId == 398150 and self:AntiSpam(5, 5) then
		warnDomination:Show()
	elseif spellId == 153268 and self:AntiSpam(5, 6) then
		warnExhume:Show()
	elseif spellId == 394512 then
		timerVoidEruptionsCD:Start(nil, args.sourceGUID)
	elseif spellId == 164907 then
		timerVoidSlashCD:Start(nil, args.sourceGUID)
		if self:AntiSpam(3, 5) then
			warnVoidSlash:Show()
		end
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 394512 and self:AntiSpam(3, 2) then
		warnVoidEruptions:Show()
		warnVoidEruptions:Play("watchstep")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 152819 then
		if args:IsPlayer() then
			warnShadowWordFrailty:Show()
			warnShadowWordFrailty:Play("targetyou")
		elseif self:CheckDispelFilter("magic") then
			warnShadowWordFrailtyDispel:Show(args.destName)
			warnShadowWordFrailtyDispel:Play("helpdispel")
		end
	end
end
--mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

--[[
function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 339525 and args:IsPlayer() then

	end
end
--]]

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 75713 then--Shadowmoon Bone-Mender
		timerShadowMendCD:Stop(args.destGUID)
	elseif cid == 75652 then--Void Spawn
		timerVoidEruptionsCD:Stop(args.destGUID)
	elseif cid == 76104 then--Corpse Spider
		timerNecroticBurstCD:Stop(args.destGUID)
	elseif cid == 76518 then--Ritual Bones
		timerVoidSlashCD:Stop(args.destGUID)
	end
end
