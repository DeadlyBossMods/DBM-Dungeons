local mod	= DBM:NewMod(605, "DBM-Party-WotLK", 7, 277)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(27975)
mod:SetEncounterID(1996)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 50760 59726",
	"SPELL_CAST_SUCCESS 50752 59772",
	"SPELL_AURA_APPLIED 50761 59727",
	"SPELL_AURA_REMOVED 50761 59727"
)

--Regular Warnings
local warningWoe		= mod:Warning({type = "target", spellId = 50761, color = 1, optionDefault = "Healer", optionVersion = 2, noFilter = true, legacyOption = "announce50761target2"})
local warningStorm		= mod:Warning({type = "spell", spellId = 50752, color = 1, legacyOption = "announce50752spell"})

--Special Warnings
local warnSorrow	= mod:Warning({type = "moveto", spellId = 50760, color = 2, special = true, voiceVersion = 2, voice = "takedamage", legacyOption = "SpecWarn50760moveto"})

local timerWoe			= mod:NewTargetTimer(10, 50761, nil, "Healer", nil, 5, nil, DBM_COMMON_L.HEALER_ICON..DBM_COMMON_L.MAGIC_ICON)
local timerStormCD		= mod:NewCDTimer(20, 50752, nil, nil, nil, 3)
local timerSorrowCD		= mod:NewCDTimer(30, 50760, nil, nil, nil, 2)
local timerAchieve		= mod:NewAchievementTimer(60, 1866)

local stormName = DBM:GetSpellName(50752)

function mod:OnCombatStart(delay)
	if not self:IsDifficulty("normal5") then
		timerAchieve:Start(-delay)
	end
end

function mod:SPELL_CAST_START(args)
	if args:IsSpellID(50760, 59726) then
		warnSorrow:Show(stormName)
		warnSorrow:Play("takedamage")
		timerSorrowCD:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args:IsSpellID(50752, 59772) then
		warningStorm:Show()
		timerStormCD:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args:IsSpellID(50761, 59727) then
		warningWoe:Show(args.destName)
		timerWoe:Start(args.destName)
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args:IsSpellID(50761, 59727) then
		timerWoe:Stop(args.destName)
	end
end
