local mod	= DBM:NewMod(2423, "DBM-Party-Shadowlands", 2, 1183)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(164266)
mod:SetEncounterID(2385)
mod:SetZone(2289)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 325552 332313",
	"SPELL_CAST_SUCCESS 325245",
	"SPELL_AURA_APPLIED 325552 333353 336258",
	"SPELL_AURA_REMOVED 333353 336258"
--	"SPELL_PERIODIC_DAMAGE",
--	"SPELL_PERIODIC_MISSED",
--	"UNIT_SPELLCAST_SUCCEEDED boss1"
)

--TODO, pre warn ambush target?
--Track https://shadowlands.wowhead.com/spell=325545/shadowsilk-bulwark or warn dispel?
--[[
(ability.id = 325457 or ability.id = 325552 or ability.id = 332313) and type = "begincast"
 or (ability.id = 325245) and type = "cast"
--]]
--TODO, shadowclone removed and replaced with adds?
--Regular Warnings
local warnAmbush					= mod:Warning({type = "target", spellId = 325245, color = 3, noFilter = true, legacyOption = "announce325245target"})
local warnSolitaryPrey				= mod:Warning({type = "you", spellId = 336258, color = 3, voiceVersion = 2, voice = "targetyou"})

--Special Warnings
local warnAmbushYou				= mod:Warning({type = "you", spellId = 325245, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn325245you"})
local yellAmbush					= mod:NewYell(325245)
local yellAmbushFades				= mod:NewShortFadesYell(325245)
local warnCytotoxicSlash		= mod:Warning({type = "dispel", spellId = 325552, color = 1, special = true, optionDefault = "RemovePoison", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn325552dispel"})
local warnCytotoxicSlashTank	= mod:Warning({type = "defensive", spellId = 325552, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn325552defensive"})
--local warnGTFO				= mod:Warning({type = "gtfo", spellId = 257274, color = 1, special = true, voiceVersion = 8, legacyOption = "SpecWarn257274gtfo"})

--local timerShadowcloneCD			= mod:NewCDTimer(13, 325457, nil, nil, nil, 6)
local timerBroodAssassinsCD			= mod:NewCDTimer(35.2, 332313, nil, nil, nil, 1)
local timerAmbushCD					= mod:NewCDTimer(19.4, 325245, nil, nil, nil, 3)--19.4-23
local timerSolitaryPrey				= mod:NewBuffFadesTimer(6, 336258, nil, nil, nil, 5)
local timerCytotoxicSlashCD			= mod:NewCDTimer(20.6, 325552, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)--20-23


function mod:OnCombatStart(delay)
	timerAmbushCD:Start(6.1-delay)--9.1?
	timerCytotoxicSlashCD:Start(3.1-delay)--START
	timerBroodAssassinsCD:Start(15.2-delay)
end


function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 325552 then
		timerCytotoxicSlashCD:Start()
	elseif spellId == 332313 then
		timerBroodAssassinsCD:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 325245 then
		timerAmbushCD:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 325552 then
		if (warnCytotoxicSlash.option and self.Options[warnCytotoxicSlash.option]) and self:CheckDispelFilter("poison") then
			warnCytotoxicSlash:Show(args.destName)
			warnCytotoxicSlash:Play("helpdispel")
		elseif args:IsPlayer() then
			warnCytotoxicSlashTank:Show()
			warnCytotoxicSlashTank:Play("defensive")
		end
	elseif spellId == 333353 then
		if args:IsPlayer() then
			warnAmbushYou:Show()
			warnAmbushYou:Play("targetyou")
			yellAmbush:Yell()
			yellAmbushFades:Countdown(spellId)
		else
			warnAmbush:Show(args.destName)
		end
	elseif spellId == 336258 and args:IsPlayer() and self:AntiSpam(3, 1) then
		warnSolitaryPrey:Show()
		warnSolitaryPrey:Play("targetyou")
		timerSolitaryPrey:Start()
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 333353 then
		if args:IsPlayer() then
			yellAmbushFades:Cancel()
		end
	elseif spellId == 336258 and args:IsPlayer() then
		timerSolitaryPrey:Stop()
	end
end

--[[
function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if spellId == 309991 and destGUID == UnitGUID("player") and self:AntiSpam(2, 2) then
		warnGTFO:Show(spellName)
		warnGTFO:Play("watchfeet")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE

function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 257453  then

	end
end
--]]
