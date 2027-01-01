local mod	= DBM:NewMod(191, "DBM-Party-Cataclysm", 10, 77)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(23863)
mod:SetEncounterID(1194)
mod:SetUsedIcons(8)
mod:SetZone(568)

mod:RegisterCombat("combat")
mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 43093 17207 43150 97497 42402",
	"SPELL_AURA_REMOVED 43093 42594 42606 42607 42608",
	"SPELL_CAST_START 42594 42606 42607 42608 97930",
	"SPELL_CAST_SUCCESS 43095",
	"SPELL_DAMAGE 43217",
	"SPELL_MISSED 43217"
)

--Regular Warnings
local warnThrow				= mod:Warning({type = "target", spellId = 43093, color = 2, noFilter = true, legacyOption = "announce43093target"})
local warnWhirlwind			= mod:Warning({type = "spell", spellId = 17207, color = 2, legacyOption = "announce17207spell"})
local warnBear				= mod:Warning({type = "spell", spellId = 42594, color = 2, legacyOption = "announce42594spell"})
local warnEagle				= mod:Warning({type = "spell", spellId = 42606, color = 2, legacyOption = "announce42606spell"})
local warnLynx				= mod:Warning({type = "spell", spellId = 42607, color = 2, legacyOption = "announce42607spell"})
local warnDragonhawk		= mod:Warning({type = "spell", spellId = 42608, color = 2, legacyOption = "announce42608spell"})
local warnParalysis			= mod:Warning({type = "spell", spellId = 43095, color = 3, legacyOption = "announce43095spell"})--Bear Form
local warnSurge				= mod:Warning({type = "target", spellId = 42402, color = 2, noFilter = true, legacyOption = "announce42402target"})--Bear Form
local warnClawRage			= mod:Warning({type = "target", spellId = 43150, color = 2, noFilter = true, legacyOption = "announce43150target"})--Lynx Form
local warnLightningTotem	= mod:Warning({type = "spell", spellId = 97930, color = 3, legacyOption = "announce97930spell"})--Eagle Form

--Special Warnings
local warnFlameBreath	= mod:Warning({type = "move", spellId = 97497, color = 1, special = true, voiceVersion = 2, voice = "watchfeet", legacyOption = "SpecWarn97497move"})
local warnBurn			= mod:Warning({type = "move", spellId = 43217, color = 1, special = true, voiceVersion = 2, voice = "watchfeet", legacyOption = "SpecWarn43217move"})

local timerThrow			= mod:NewNextTimer(15, 43093, nil, nil, nil, 5, nil, DBM_COMMON_L.HEALER_ICON)
local timerParalysisCD		= mod:NewNextTimer(27, 43095, nil, nil, nil, 5, nil, DBM_COMMON_L.HEALER_ICON..DBM_COMMON_L.MAGIC_ICON)
local timerSurgeCD			= mod:NewNextTimer(8.5, 42402, nil, nil, nil, 3)--Bear Form Ability, same mechanic as bear boss, cannot soak more than 1 before debuff fades or you will die.
local timerLightningTotemCD	= mod:NewNextTimer(17, 97930, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)--Eagle Form Ability.

mod:AddSetIconOption("ThrowIcon", 43093, false, 0, {8})
mod:AddSetIconOption("ClawRageIcon", 43150, false, 0, {8})
mod:AddBoolOption("InfoFrame")

local surgeDebuff = DBM:GetSpellName(42402)

function mod:OnCombatEnd()
	if self.Options.InfoFrame then
		DBM.InfoFrame:Hide()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 43093 then
		warnThrow:Show(args.destName)
		timerThrow:Start()
		if self.Options.ThrowIcon then
			self:SetIcon(args.destName, 8)
		end
	elseif args.spellId == 17207 then
		warnWhirlwind:Show()
	elseif args.spellId == 43150 then
		warnClawRage:Show(args.destName)
		if self.Options.ClawRageIcon then
			self:SetIcon(args.destName, 8, 5)
		end
	elseif args.spellId == 97497 and args:IsPlayer() and self:AntiSpam(3, 1) then
		warnFlameBreath:Show()
		warnFlameBreath:Play("watchfeet")
	elseif args.spellId == 42402 then
		warnSurge:Show(args.destName)
		timerSurgeCD:Start()
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 43093 and self.Options.ThrowIcon then
		self:SetIcon(args.destName, 0)
	elseif args.spellId == 42594 then--Bear
		timerSurgeCD:Cancel()
		timerParalysisCD:Cancel()
		if self.Options.InfoFrame then
			DBM.InfoFrame:Hide()
		end
	elseif args.spellId == 42606 then--Eagle
		timerLightningTotemCD:Cancel()
	elseif args.spellId == 42607 then--Lynx

	elseif args.spellId == 42608 then--Dragonhawk

	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 42594 then
		timerThrow:Cancel()
		warnBear:Show()
		timerParalysisCD:Start(2.5)
		timerSurgeCD:Start()
		if self.Options.InfoFrame then
			DBM.InfoFrame:SetHeader(L.PlayerDebuffs)
			DBM.InfoFrame:Show(5, "playerbaddebuff", surgeDebuff)
		end
	elseif args.spellId == 42606 then
		timerThrow:Cancel()
		warnEagle:Show()
		timerLightningTotemCD:Start(10)
	elseif args.spellId == 42607 then
		timerThrow:Cancel()
		warnLynx:Show()
	elseif args.spellId == 42608 then
		timerThrow:Cancel()
		warnDragonhawk:Show()
	elseif args.spellId == 97930 then
		timerThrow:Cancel()
		warnLightningTotem:Show()
		timerLightningTotemCD:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 43095 then
		warnParalysis:Show()
		timerParalysisCD:Start()
	end
end

function mod:SPELL_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
	if spellId == 43217 and destGUID == UnitGUID("player") and self:AntiSpam(3, 2) then
		warnBurn:Show()
		warnBurn:Play("watchfeet")
	end
end
mod.SPELL_MISSED = mod.SPELL_DAMAGE
