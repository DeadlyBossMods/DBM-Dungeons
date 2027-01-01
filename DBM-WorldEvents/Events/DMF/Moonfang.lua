local mod	= DBM:NewMod("Moonfang", "DBM-WorldEvents", 3)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(71992)
--mod:SetModelID(328)
mod:SetZone(974)

mod:RegisterCombat("combat")

--Rest of mod below this point is only useful pre midnight
if DBM:IsRestricted() then return end

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 144546 144590 144602 144702",
	"SPELL_CAST_SUCCESS 144546",
	"SPELL_AURA_APPLIED 144590"
)

--Regular Warnings
local warnLeap				= mod:Warning({type = "target", spellId = 144546, color = 1, legacyOption = "announce144546target"})

--Special Warnings
local warnLeapYou			= mod:Warning({type = "you", spellId = 144546, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn144546you"})
--local yellLeap				= mod:NewYell(144546)
local warnCallPack			= mod:Warning({type = "text", text = "specWarnCallPack", color = 4, special = true, optionDefault = "Ranged|Tank", voiceVersion = 2, voice = "justrun"})--Summons add for every person within 40 yards of boss. Ranged should be able to avoid this. Tank in warning to pick ones up spawned by melee
local warnTears			= mod:Warning({type = "spell", spellId = 144702, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn144702spell"})
local warnMoonfangCurse		= mod:Warning({type = "text", text = "specWarnMoonfangCurse", color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "justrun"})
local warnCurse			= mod:Warning({type = "you", spellId = 144590, color = 1, special = true, voiceVersion = 2, legacyOption = "SpecWarn144590you"})--You failed to move away. Maybe change to localized warning explaining that you need to spam 1 to break MC, not yell at others for not attacking you because you failed mechanic in first place.

local timerLeapCD			= mod:NewCDTimer(12, 144546, nil, nil, nil, 3)
local timerMoonfangsTearCD	= mod:NewNextTimer(23, 144702, nil, nil, nil, 2)


function mod:LeapTarget(targetname)
	if not targetname then return end
	warnLeap:Show(targetname)
	if targetname == UnitName("player") then
		warnLeapYou:Show()
		warnLeapYou:Play("targetyou")
--		yellLeap:Yell()
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 144546 then
		self:BossTargetScanner(71992, "LeapTarget", 0.05, 16)
	elseif spellId == 144590 then
		warnMoonfangCurse:Show()
		warnMoonfangCurse:Play("justrun")
	elseif spellId == 144602 then
		warnCallPack:Show()
		warnCallPack:Play("justrun")
	elseif spellId == 144702 then
		warnTears:Show()
		warnTears:Play("aesoon")
		timerMoonfangsTearCD:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 144546 then
		timerLeapCD:Start(11)--12-1
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 144590 and args:IsPlayer() then
		warnCurse:Show()
		---@diagnostic disable-next-line: param-type-mismatch
		warnCurse:Play(nil, 15588)--"Sound\\Creature\\Kologarn\\UR_Kologarn_Slay02.ogg"
	end
end
