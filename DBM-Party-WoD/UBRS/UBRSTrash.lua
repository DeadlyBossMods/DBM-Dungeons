if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("UBRSTrash", "DBM-Party-WoD", 8)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_AURA_APPLIED 155586 155498",
	"SPELL_CAST_START 155505 169088 169151 155572 155586 155588 154039 155037",
	"UNIT_DIED",
	"UNIT_SPELLCAST_SUCCEEDED"
)

--Regular Warnings
local warnDebilitatingRay				= mod:Warning({type = "cast", spellId = 155505, color = 3, legacyOption = "announce155505cast"})
local warnEarthPounder					= mod:Warning({type = "spell", spellId = 154749, color = 3, optionDefault = "Melee", legacyOption = "announce154749spell"})

--Special Warnings
local warnRejuvSerumDispel			= mod:Warning({type = "dispel", spellId = 155498, color = 1, special = true, optionDefault = "MagicDispeller", optionVersion = 2, voiceVersion = 2, voice = "dispelboss", legacyOption = "SpecWarn155498dispel2"})
local warnDebilitatingRayInterrupt			= mod:Warning({type = "interrupt", spellId = 155505, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn155505interrupt2"})
local warnSummonBlackIronDread		= mod:Warning({type = "interrupt", spellId = 169088, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn169088interrupt2"})
local warnSummonBlackIronVet		= mod:Warning({type = "interrupt", spellId = 169151, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn169151interrupt2"})
local warnVeilofShadow				= mod:Warning({type = "interrupt", spellId = 155586, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn155586interrupt2"})--Challenge mode only(little spammy for mage, "kickcast")
local warnVeilofShadowDispel		= mod:Warning({type = "dispel", spellId = 155586, color = 1, special = true, optionDefault = "RemoveCurse", optionVersion = 2, voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn155586dispel2"})
local warnShadowBoltVolley			= mod:Warning({type = "interrupt", spellId = 155588, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn155588interrupt2"})
local warnSmash						= mod:Warning({type = "dodge", spellId = 155572, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn155572dodge"})
local warnFranticMauling			= mod:Warning({type = "dodge", spellId = 154039, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn154039dodge"})
local warnEruption					= mod:Warning({type = "dodge", spellId = 155037, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn155037dodge"})

local timerSmashCD						= mod:NewCDNPTimer(13, 155572, nil, nil, nil, 3)
local timerEruptionCD					= mod:NewCDNPTimer(10, 155037, nil, false, nil, 3)--10-15 sec variation. May be distracting or spammy since two of them

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled or self:IsDifficulty("normal5") or self:IsTrivial() then return end
	local spellId = args.spellId
	if spellId == 155586 and self:CheckDispelFilter("curse") then
		warnVeilofShadowDispel:Show(args.destName)
		warnVeilofShadowDispel:Play("helpdispel")
	elseif spellId == 155498 and not args:IsDestTypePlayer() then
		warnRejuvSerumDispel:Show(args.destName)
		warnRejuvSerumDispel:Play("dispelboss")
	end
end

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled or self:IsDifficulty("normal5") or self:IsTrivial() then return end
	local spellId = args.spellId
	if spellId == 155505 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnDebilitatingRayInterrupt:Show(args.sourceName)
			warnDebilitatingRayInterrupt:Play("kickcast")
		else
			warnDebilitatingRay:Show()
		end
	elseif spellId == 169088 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnSummonBlackIronDread:Show(args.sourceName)
		warnSummonBlackIronDread:Play("kickcast")
	elseif spellId == 169151 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnSummonBlackIronVet:Show(args.sourceName)
		warnSummonBlackIronVet:Play("kickcast")
	elseif spellId == 155586 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnVeilofShadow:Show(args.sourceName)
		warnVeilofShadow:Play("kickcast")
	elseif spellId == 155588 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnShadowBoltVolley:Show(args.sourceName)
		warnShadowBoltVolley:Play("kickcast")
	elseif spellId == 155572 then
		if self:AntiSpam(2, 1) then
			warnSmash:Show()
			warnSmash:Play("shockwave")
		end
		timerSmashCD:Start(nil, args.sourceGUID)
	elseif spellId == 154039 and self:AntiSpam(2, 2) then
		warnFranticMauling:Show()
		warnFranticMauling:Play("shockwave")
	elseif spellId == 155037 then
		warnEruption:Show()
		warnEruption:Play("shockwave")
		timerEruptionCD:Start(nil, args.sourceGUID)
	end
end

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 77033 then
		timerSmashCD:Cancel(args.destGUID)
	elseif cid == 82556 then
		timerEruptionCD:Cancel(args.destGUID)
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 154749 and self:AntiSpam(2, 3) then
		warnEarthPounder:Show()
	end
end
