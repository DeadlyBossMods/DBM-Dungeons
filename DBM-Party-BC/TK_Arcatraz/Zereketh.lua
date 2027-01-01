local mod = DBM:NewMod(548, "DBM-Party-BC", 15, 254)
local L = mod:GetLocalizedStrings()

if mod:IsRetail() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()

mod:SetCreatureID(20870)
mod:SetEncounterID(1916)
mod:SetZone(552)

if not mod:IsRetail() then
	mod:SetModelID(19882)
end

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 36127 39005",
	"SPELL_CAST_SUCCESS 36119 30533",
	"SPELL_AURA_APPLIED 39367 32863",
	"SPELL_AURA_REMOVED 39367 32863"
)

--Regular Warnings
local warnVoid      = mod:Warning({type = "spell", spellId = 36119, color = 2, legacyOption = "announce36119spell"})

--Special Warnings
local warnNova	= mod:Warning({type = "spell", spellId = 39005, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn39005spell"})
local warnSoC	= mod:Warning({type = "dispel", spellId = 39367, color = 1, special = true, optionDefault = "RemoveMagic", optionVersion = 2, voiceVersion = 2, voice = "dispelnow", legacyOption = "SpecWarn39367dispel2"})
local warnGTFO	= mod:Warning({type = "gtfo", spellId = 36121, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn36121gtfo"})

local timerSoC      = mod:NewTargetTimer(18, 39367, nil, "Healer", 2, 3, nil, DBM_COMMON_L.MAGIC_ICON)

function mod:OnCombatStart(delay)
	if not self:IsTrivial() then
		self:RegisterShortTermEvents(
			"SPELL_DAMAGE 36121 39004",
			"SPELL_MISSED 36121 39004"
		)
	end
end

function mod:OnCombatEnd()
	self:UnregisterShortTermEvents()
end

function mod:SPELL_CAST_START(args)
	if args:IsSpellID(36127, 39005) then
		warnNova:Show()
		warnNova:Play("aesoon")
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args:IsSpellID(36119, 30533) then
		warnVoid:Show()
	end
end

do
	local player = UnitGUID("player")
	function mod:SPELL_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
		if (spellId == 36121 or spellId == 39004) and destGUID == player and self:AntiSpam(4, 1) then--Flame Crash
			warnGTFO:Show(spellName)
			warnGTFO:Play("watchfeet")
		end
	end
	mod.SPELL_MISSED = mod.SPELL_DAMAGE
end

function mod:SPELL_AURA_APPLIED(args)
	if args:IsSpellID(39367, 32863) then
		if self:CheckDispelFilter("magic") then
			warnSoC:Show(args.destName)
			warnSoC:Play("dispelnow")
		end
		timerSoC:Start(args.destName)
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args:IsSpellID(39367, 32863) then
		timerSoC:Stop(args.destName)
	end
end
