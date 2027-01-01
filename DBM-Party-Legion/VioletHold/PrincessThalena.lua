local mod	= DBM:NewMod(1702, "DBM-Party-Legion", 9, 777)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(102431)
mod:SetEncounterID(1855)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 202779 202792 202804",
	"SPELL_AURA_REMOVED 202792",
	"SPELL_CAST_START 203381"
)

--TODO: Maybe GTFO for blood puddles
--TODO, voice warnings for the feeding. maybe some were made for original lana fight in wrath? Doubt it, VEM came in cata/mists
--Regular Warnings
local warnEssenceoftheBloodQueen	= mod:Warning({type = "target", spellId = 202779, color = 1, legacyOption = "announce202779target"})
local warnBloodthirst				= mod:Warning({type = "target", spellId = 202792, color = 2, legacyOption = "announce202792target"})
local warnMindControlled			= mod:Warning({type = "target", spellId = 202804, color = 3, legacyOption = "announce202804target"})
local warnCallBlood					= mod:Warning({type = "spell", spellId = 203381, color = 1, legacyOption = "announce203381spell"})

--Special Warnings
local warnEssenceoftheBloodQueenYou= mod:Warning({type = "you", spellId = 202779, color = 1, special = true, legacyOption = "SpecWarn202779you"})
local warnBloodthirstYou			= mod:Warning({type = "you", spellId = 202792, color = 3, special = true, voiceVersion = 12, voice = "bitenow", legacyOption = "SpecWarn202792you"})
local yellBloodThirst				= mod:NewShortFadesYell(202792)

local timerHunger					= mod:NewBuffFadesTimer(20, 202792, nil, nil, nil, 5, nil, DBM_COMMON_L.DEADLY_ICON)
local timerBloodCallCD				= mod:NewNextTimer(30, 203381, nil, nil, nil, 1, nil, DBM_COMMON_L.HEROIC_ICON)

function mod:OnCombatStart(delay)
	if not self:IsNormal() then
		timerBloodCallCD:Start(-delay)
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 203381 then
		warnCallBlood:Show()
		timerBloodCallCD:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 202779 then
		if args:IsPlayer() then
			warnEssenceoftheBloodQueenYou:Show()
		else
			warnEssenceoftheBloodQueen:Show(args.destName)
		end
	elseif spellId == 202792 then
		if args:IsPlayer() then
			warnBloodthirstYou:Show()
			warnBloodthirstYou:Play("bitenow")
			timerHunger:Start()
			yellBloodThirst:Schedule(9, 1)
			yellBloodThirst:Schedule(8, 2)
			yellBloodThirst:Schedule(7, 3)
			yellBloodThirst:Schedule(5, 5)
		else
			warnBloodthirst:Show(args.destName)
		end
	elseif spellId == 202804 then
		warnMindControlled:Show(args.destName)
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 202792 and args:IsPlayer() then
		timerHunger:Cancel()
		yellBloodThirst:Cancel()
	end
end

--[[
function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
	if spellId == 153616 and destGUID == UnitGUID("player") and self:AntiSpam(2, 1) then

	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE

function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 153500 then

	end
end
--]]
