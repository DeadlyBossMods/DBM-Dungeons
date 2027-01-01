local mod	= DBM:NewMod(615, "DBM-Party-WotLK", 14, 280)
local L		= mod:GetLocalizedStrings()

if not mod:IsClassic() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(36497)
mod:SetEncounterID(2006)
mod:SetModelID(30226)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 68872",
	"SPELL_AURA_APPLIED 68839",
	"UNIT_HEALTH boss1"
)

--Regular Warnings
local warnSoulstormSoon		= mod:Warning({type = "soon", spellId = 68872, color = 1, legacyOption = "announce68872soon"})
local warnCorruptSoul		= mod:Warning({type = "target", spellId = 68839, color = 3, noFilter = true, legacyOption = "announce68839target"})

--Special Warnings
local warnSoulstorm		= mod:Warning({type = "spell", spellId = 68872, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn68872spell"})
local warnCorruptedSoul	= mod:Warning({type = "moveto", spellId = 68839, color = 1, special = true, voiceVersion = 7, voice = "runtoedge", legacyOption = "SpecWarn68839moveto"})

local timerSoulstormCast	= mod:NewCastTimer(4, 68872, nil, nil, nil, 2)

mod.vb.warned_preStorm = false

function mod:OnCombatStart(delay)
	self.vb.warned_preStorm = false
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 68872 then							-- Soulstorm
		warnSoulstorm:Show()
		warnSoulstorm:Play("aesoon")
		timerSoulstormCast:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 68839 then							-- Corrupt Soul
		if args:IsPlayer() then
			warnCorruptedSoul:Show(DBM_COMMON_L.EDGE)
			warnCorruptedSoul:Play("runtoedge")
		else
			warnCorruptSoul:Show(args.destName)
		end
	end
end

function mod:UNIT_HEALTH(uId)
	if not self.vb.warned_preStorm and self:GetUnitCreatureId(uId) == 36497 and UnitHealth(uId) / UnitHealthMax(uId) <= 0.40 then
		self.vb.warned_preStorm = true
		warnSoulstormSoon:Show()
	end
end
