local mod	= DBM:NewMod(124, "DBM-Party-Cataclysm", 4, 70)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(39425)
mod:SetEncounterID(1080)
mod:SetZone(644)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 74938 75592",
	"SPELL_AURA_REMOVED 75592",
	"SPELL_DAMAGE 75117",
	"UNIT_HEALTH boss1"
)

--Regular Warnings
local warnShield				= mod:Warning({type = "spell", spellId = 74938, color = 2, legacyOption = "announce74938spell"})
local warnShieldSoon			= mod:Warning({type = "soon", spellId = 74938, color = 1, legacyOption = "announce74938soon"})
local warnReckoning				= mod:Warning({type = "target", spellId = 75592, color = 3, noFilter = true, legacyOption = "announce75592target"})

--Special Warnings
local warnLight				= mod:Warning({type = "move", spellId = 75117, color = 1, special = true, voiceVersion = 2, voice = "watchfeet", legacyOption = "SpecWarn75117move"})
local warnDivineReckoning	= mod:Warning({type = "dispel", spellId = 75592, color = 1, special = true, optionDefault = "RemoveMagic", optionVersion = 2, voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn75592dispel2"})

local timerReckoning			= mod:NewTargetTimer(8, 75592, nil, nil, nil, 5, nil, DBM_COMMON_L.MAGIC_ICON)

local prewarnShield = false

function mod:OnCombatStart(delay)
	prewarnShield = false
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 74938 then
		warnShield:Show()
	elseif args.spellId == 75592 then
		if warnDivineReckoning.option and self.Options[warnDivineReckoning.option] and self:CheckDispelFilter("magic") then
			warnDivineReckoning:Show(args.destName)
			warnDivineReckoning:Play("helpdispel")
		else
			warnReckoning:Show(args.destName)
		end
		timerReckoning:Start(args.destName)
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 75592 then
		timerReckoning:Cancel(args.destName)
	end
end

function mod:SPELL_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
	if spellId == 75117 and destGUID == UnitGUID("player") and self:AntiSpam(5) then
		warnLight:Show()
		warnLight:Play("watchfeet")
	end
end

function mod:UNIT_HEALTH(uId)
	local h = UnitHealth(uId) / UnitHealthMax(uId) * 100
	if not prewarnShield and (h < 75 and h > 70 or h < 41 and h < 36) then
		prewarnShield = true
		warnShieldSoon:Show()
	elseif prewarnShield and (h > 80 or h < 60 and h > 45) then
		prewarnShield = false
	end
end
