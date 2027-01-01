local mod	= DBM:NewMod(190, "DBM-Party-Cataclysm", 10, 77)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "heroic,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(24239)
mod:SetEncounterID(1193)
mod:SetZone(568)

mod:RegisterCombat("combat")
mod:SetMinCombatTime(30)	-- Prevent pre-maturely combat-end in cases where none targets the boss?

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 43451 43431 43548",
	"SPELL_CAST_SUCCESS 43436",
	"SPELL_AURA_APPLIED 43501 43383 43421",
	"SPELL_PERIODIC_DAMAGE 43429 43440 61603",
	"SPELL_PERIODIC_MISSED 43429 43440 61603"
)

--Regular Warnings
local warnSiphon			= mod:Warning({type = "target", spellId = 43501, color = 2, noFilter = true, legacyOption = "announce43501target"})
local warnSpiritBolts		= mod:Warning({type = "spell", spellId = 43383, color = 2, legacyOption = "announce43383spell"})
local warnSpiritBoltsSoon	= mod:Warning({type = "soon", spellId = 43383, color = 0, icon = 2, legacyOption = "announce43383soon"})

--Special Warnings
local warnFireNovaTotem	= mod:Warning({type = "switch", spellId = 43436, color = 1, special = true, optionDefault = "Dps", voiceVersion = 2, voice = "attacktotem", legacyOption = "SpecWarn43436switch"})
local warnHolyLight		= mod:Warning({type = "interrupt", spellId = 43451, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn43451interrupt2"})
local warnFlashHeal		= mod:Warning({type = "interrupt", spellId = 43431, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn43431interrupt2"})
local warnHealingWave	= mod:Warning({type = "interrupt", spellId = 43548, color = 1, special = true, optionDefault = "HasInterrupt", optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn43548interrupt2"})
local warnLifebloom		= mod:Warning({type = "dispel", spellId = 43421, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "dispelboss", legacyOption = "SpecWarn43421dispel"})
local warnGTFO			= mod:Warning({type = "gtfo", spellId = 43440, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn43440gtfo"})

local timerSiphon			= mod:NewTimer(30, "TimerSiphon", 43501, nil, nil, 3)
local timerSpiritBolts		= mod:NewBuffActiveTimer(5, 43383, nil, nil, nil, 2)
local timerSpiritBoltsNext	= mod:NewNextTimer(36, 43383, nil, nil, nil, 2)

function mod:OnCombatStart(delay)
	timerSpiritBoltsNext:Start(15-delay)
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 43451 and self:CheckInterruptFilter(args.sourceGUID, false, true, true) then
		warnHolyLight:Show(args.sourceName)
		warnHolyLight:Play("kickcast")
	elseif args.spellId == 43431 and self:CheckInterruptFilter(args.sourceGUID, false, true, true) then
		warnFlashHeal:Show(args.sourceName)
		warnFlashHeal:Play("kickcast")
	elseif args.spellId == 43548 and self:CheckInterruptFilter(args.sourceGUID, false, true, true) then
		warnHealingWave:Show(args.sourceName)
		warnHealingWave:Play("kickcast")
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 43436 then
		warnFireNovaTotem:Show()
		warnFireNovaTotem:Play("attacktotem")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 43501 then
		local uId = DBM:GetRaidUnitId(args.destName, true)
		local class = select(2, UnitClass(uId)) or "unknown"
		class = class:sub(0, 1):upper()..class:sub(2):lower()
		warnSiphon:Show(args.destName)
		timerSiphon:Start(args.spellName, class)
	elseif args.spellId == 43383 then
		warnSpiritBolts:Show()
		warnSpiritBoltsSoon:Schedule(31)
		timerSpiritBolts:Start()
		timerSpiritBoltsNext:Start()
	elseif args.spellId == 43421 then
		warnLifebloom:Show(args.destName)
		warnLifebloom:Play("dispelboss")
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
	if spellId == 43429 and destGUID == UnitGUID("player") and self:AntiSpam(3) then
		warnGTFO:Show()
		warnGTFO:Play("watchfeet")
	elseif spellId == 43440 and destGUID == UnitGUID("player") and self:AntiSpam(3) then
		warnGTFO:Show()
		warnGTFO:Play("watchfeet")
	elseif spellId == 61603 and destGUID == UnitGUID("player") and self:AntiSpam(3) then
		warnGTFO:Show()
		warnGTFO:Play("watchfeet")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE
