if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("EoATrash", "DBM-Party-Legion", 3)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 196870 195046 195284",
	"SPELL_AURA_APPLIED 196127 192706"
)

--TODO, still missing some GTFOs for this. Possibly other important spells.
--Regular Warnings
local warnArcaneBomb			= mod:Warning({type = "target", spellId = 192706, color = 3, legacyOption = "announce192706target"})

--Special Warnings
local warnStorm				= mod:Warning({type = "interrupt", spellId = 196870, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn196870interrupt"})
local warnRejuvWaters		= mod:Warning({type = "interrupt", spellId = 195046, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn195046interrupt"})
local warnUndertow			= mod:Warning({type = "interrupt", spellId = 195284, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn195284interrupt"})--Might only be interruptable by stuns, if so change option default?
local warnSpraySand			= mod:Warning({type = "dodge", spellId = 196127, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn196127dodge"})
local warnArcaneBombMoveAway		= mod:Warning({type = "moveaway", spellId = 192706, color = 3, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn192706moveaway"})
local yellArcaneBomb			= mod:NewYell(192706)

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 196870 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnStorm:Show(args.sourceName)
		warnStorm:Play("kickcast")
	elseif spellId == 195046 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnRejuvWaters:Show(args.sourceName)
		warnRejuvWaters:Play("kickcast")
	elseif spellId == 195284 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnUndertow:Show(args.sourceName)
		warnUndertow:Play("kickcast")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 196127 then
		warnSpraySand:Show()
		warnSpraySand:Play("shockwave")
	elseif spellId == 192706 then
		if args:IsPlayer() then
			warnArcaneBombMoveAway:Show()
			warnArcaneBombMoveAway:Play("runout")
			yellArcaneBomb:Yell()
		else
			warnArcaneBomb:Show(args.destName)
		end
	end
end
