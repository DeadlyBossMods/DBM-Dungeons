if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("ArcwayTrash", "DBM-Party-Legion", 6)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 211757 226206",
	"SPELL_AURA_APPLIED 194006 210750 211745"
)

--TODO, for time being, not registering high cpu spell damage events for GTFOs. One warning should be enough. Will re-evalulate if it is a problem
local warnArgusPortal			= mod:Warning({type = "interrupt", spellId = 211757, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn211757interrupt"})
local warnArcaneReconstitution	= mod:Warning({type = "interrupt", spellId = 226206, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn226206interrupt"})

local warnOozePuddle			= mod:Warning({type = "move", spellId = 194006, color = 1, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn194006move"})
local warnColapsingRift			= mod:Warning({type = "move", spellId = 210750, color = 1, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn210750move"})
local warnFelStrike				= mod:Warning({type = "move", spellId = 211745, color = 1, special = true, voiceVersion = 2, voice = "runaway", legacyOption = "SpecWarn211745move"})

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 211757 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnArgusPortal:Show(args.sourceName)
		warnArgusPortal:Play("kickcast")
	elseif spellId == 226206 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnArcaneReconstitution:Show(args.sourceName)
		warnArcaneReconstitution:Play("kickcast")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 194006 and args:IsPlayer() then
		warnOozePuddle:Show()
		warnOozePuddle:Play("runaway")
	elseif spellId == 210750 and args:IsPlayer() then
		warnColapsingRift:Show()
		warnColapsingRift:Play("runaway")
	elseif spellId == 211745 and args:IsPlayer() then
		warnFelStrike:Show()
		warnFelStrike:Play("runaway")
	end
end
