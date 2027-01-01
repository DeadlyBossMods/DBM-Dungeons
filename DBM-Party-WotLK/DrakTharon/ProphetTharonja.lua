local mod	= DBM:NewMod(591, "DBM-Party-WotLK", 4, 273)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(26632)
mod:SetEncounterID(1975)
mod:SetModelID(27072)--Does not scale, but at least it's on face. Leaving on for now.

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_SUCCESS 49548 59969",
	"UNIT_HEALTH boss1"
)

local warningDecayFleshSoon		= mod:Warning({type = "soon", spellId = 49356, color = 1, legacyOption = "announce49356soon"})
local warningCloud 				= mod:Warning({type = "spell", spellId = 49548, color = 2, legacyOption = "announce49548spell"})

mod.vb.warnedDecay = false

function mod:OnCombatStart()
	self.vb.warnedDecay = false
end

function mod:SPELL_CAST_SUCCESS(args)
	if args:IsSpellID(49548, 59969) then
		warningCloud:Show()
	end
end

function mod:UNIT_HEALTH(uId)
	if not self.vb.warnedDecay and self:GetUnitCreatureId(uId) == 26632 and UnitHealth(uId) / UnitHealthMax(uId) <= 0.58 then
		self.vb.warnedDecay = true
		warningDecayFleshSoon:Show()
	end
end
