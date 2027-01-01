local mod	= DBM:NewMod(1695, "DBM-Party-Legion", 10, 707)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(96015)
mod:SetEncounterID(1850)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 201488 200898",
	"SPELL_CAST_SUCCESS 200905 206303",
	"SPELL_AURA_APPLIED 212564",
	"UNIT_SPELLCAST_SUCCEEDED boss1"
)

--TODO, voice file "face eye" or "face orb" (212564)
--Regular Warnings
local warnTeleport				= mod:Warning({type = "spell", spellId = 200898, color = 1, legacyOption = "announce200898spell"})

--Special Warnings
local warnSapSoul			= mod:Warning({type = "interrupt", spellId = 200905, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn200905interrupt"})
local warnSapSoulHard		= mod:Warning({type = "stopcast", spellId = 200905, color = 1, special = true, voiceVersion = 2, voice = "stopcast", legacyOption = "SpecWarn200905cast"})
local warnFear				= mod:Warning({type = "spell", spellId = 201488, color = 2, special = true, voiceVersion = 2, voice = "fearsoon", legacyOption = "SpecWarn201488spell"})
local warnStare				= mod:Warning({type = "you", spellId = 212564, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn212564you"})--Disable by default if spammy

local timerSapSoulCD			= mod:NewCDTimer(21.5, 200905, nil, nil, nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON, nil, 1, 4)
local timerTormOrbCD			= mod:NewNextTimer(15, 212567, nil, nil, nil, 1)

function mod:OnCombatStart(delay)
	timerSapSoulCD:Start(10.9-delay)--10-13
	if not self:IsNormal() then
		timerTormOrbCD:Start(20-delay)
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 201488 then
		warnFear:Show()
		warnFear:Play("fearsoon")
	elseif spellId == 200898 then
		warnTeleport:Show()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if args.spellId == 200905 or spellId == 206303 then
		if self:IsHard() then--Mythic and mythic + only
			warnSapSoulHard:Show()
			warnSapSoulHard:Play("stopcast")
			timerSapSoulCD:Start(15.4)
		else--Everything else
			warnSapSoul:Show(args.sourceName)
			warnSapSoul:Play("kickcast")
			timerSapSoulCD:Start()
		end
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 212564 and args:IsPlayer() and self:AntiSpam(4, 1) then
		warnStare:Show()
		warnStare:Play("targetyou")
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 214970 then--Summon Tormenting Orb
		timerTormOrbCD:Start()
	end
end
