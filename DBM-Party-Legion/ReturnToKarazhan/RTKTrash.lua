if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("RTKTrash", "DBM-Party-Legion", 11)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 228255 228239 227917 227925 228625 228606 229714 227966",
	"SPELL_AURA_APPLIED 228331 229716 228610 229074",--229706
	"SPELL_AURA_APPLIED_DOSE 229074",
	"SPELL_AURA_REFRESH 229074",
	"SPELL_AURA_REMOVED 229489",
--	"SPELL_DAMAGE 204762",
--	"SPELL_MISSED 204762",
--	"UNIT_DIED"
	"CHAT_MSG_MONSTER_EMOTE"
)

--Regular Warnings
local warnVolatileCharge			= mod:Warning({type = "spell", spellId = 227925, color = 1, legacyOption = "announce227925spell"})

--Special Warnings
local warnSoulLeech				= mod:Warning({type = "interrupt", spellId = 228255, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn228255interrupt"})
local warnTerrifyingWail		= mod:Warning({type = "interrupt", spellId = 228239, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn228239interrupt"})
local warnPoetrySlam			= mod:Warning({type = "interrupt", spellId = 227917, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn227917interrupt"})
local warnBansheeWail			= mod:Warning({type = "interrupt", spellId = 228625, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn228625interrupt"})
local warnHealingTouch			= mod:Warning({type = "interrupt", spellId = 228606, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn228606interrupt"})
local warnConsumeMagic			= mod:Warning({type = "interrupt", spellId = 229714, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn229714interrupt"})
local warnFinalCurtain			= mod:Warning({type = "dodge", spellId = 227925, color = 1, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn227925dodge"})
local warnVolatileChargeMoveAway		= mod:Warning({type = "moveaway", spellId = 228331, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn228331moveaway"})
local yellVolatileCharge			= mod:NewYell(228331)
local warnBurningBrand			= mod:Warning({type = "moveaway", spellId = 228610, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn228610moveaway"})
local yellBurningBrand				= mod:NewYell(228610)
--local warnLeechLife				= mod:Warning({type = "dispel", spellId = 228606, color = 1, special = true, optionDefault = "RemoveMagic", optionVersion = 2, voiceVersion = 2, legacyOption = "SpecWarn228606dispel2"})
local warnCurseofDoom			= mod:Warning({type = "dispel", spellId = 229716, color = 1, special = true, optionDefault = "RemoveMagic", optionVersion = 2, voiceVersion = 2, voice = "dispelnow", legacyOption = "SpecWarn229716dispel2"})
local warnRoyalty				= mod:Warning({type = "switch", spellId = 229489, color = 1, special = true, voiceVersion = 2, voice = "targetchange", legacyOption = "SpecWarn229489switch"})
local warnFlashlight			= mod:Warning({type = "lookaway", spellId = 227966, color = 1, special = true, voiceVersion = 2, voice = "turnaway", legacyOption = "SpecWarn227966lookaway"})

local timerAchieve					= mod:NewBuffActiveTimer(480, 229074)

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 gtfo

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 228255 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnSoulLeech:Show(args.sourceName)
		warnSoulLeech:Play("kickcast")
	elseif spellId == 228239 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnTerrifyingWail:Show(args.sourceName)
		warnTerrifyingWail:Play("kickcast")
	elseif spellId == 227917 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnPoetrySlam:Show(args.sourceName)
		warnPoetrySlam:Play("kickcast")
	elseif spellId == 228625 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnBansheeWail:Show(args.sourceName)
		warnBansheeWail:Play("kickcast")
	elseif spellId == 228606 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnHealingTouch:Show(args.sourceName)
		warnHealingTouch:Play("kickcast")
	elseif spellId == 229714 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnConsumeMagic:Show(args.destName)
		warnConsumeMagic:Play("kickcast")
	elseif spellId == 227925 and self:AntiSpam(3, 6) then
		warnFinalCurtain:Show()
		warnFinalCurtain:Play("runout")
	elseif spellId == 227966 and self:AntiSpam(3, 2) then
		warnFlashlight:Show(args.sourceName)
		warnFlashlight:Play("turnaway")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 228331 then
		warnVolatileCharge:CombinedShow(0.3, args.destName)
		if args:IsPlayer() then
			warnVolatileChargeMoveAway:Show()
			warnVolatileChargeMoveAway:Play("runout")
			yellVolatileCharge:Yell()
		end
	elseif spellId == 228610 then
		if args:IsPlayer() then
			warnBurningBrand:Show()
			warnBurningBrand:Play("runout")
			yellBurningBrand:Yell()
		end
--	elseif spellId == 229706 then
--		warnLeechLife:Show(args.destName)
--		warnLeechLife:Play("dispelnow")
	elseif spellId == 229716 then
		warnCurseofDoom:Show(args.destName)
		warnCurseofDoom:Play("dispelnow")
	elseif spellId == 229074 and self:AntiSpam(3, 8) then
		local uId = DBM:GetRaidUnitId(args.destName, true)
		local _, _, _, _, _, expires = DBM:UnitBuff(uId, args.spellName)
		if expires then
			local debuffTime = expires - GetTime()
			timerAchieve:Stop()
			timerAchieve:Start(debuffTime)
		end
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED
mod.SPELL_AURA_REFRESH = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 229489 then
		warnRoyalty:Show()
		warnRoyalty:Play("targetchange")
	end
end

--Assumed event. don't know if it's actually CHAT_MSG_MONSTER_EMOTE
function mod:CHAT_MSG_MONSTER_EMOTE(msg)
	if msg == L.speedRun then
		self:SendSync("KaraSpeed")
	end
end

function mod:OnSync(msg)
	if msg == "KaraSpeed" then
		timerAchieve:Start()
	end
end
