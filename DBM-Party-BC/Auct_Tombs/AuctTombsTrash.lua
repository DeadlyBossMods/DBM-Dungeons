if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("AuctTombsTrash", "DBM-Party-BC", 8, 250)

mod:SetRevision("@file-date-integer@")
mod:SetZone(557)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_AURA_APPLIED 34925",
	"SPELL_CAST_START 34945 15785 34931"
)

--Regular Warnings
local warningCurseOfImpotence	= mod:Warning({type = "target", spellId = 34925, color = 1, noFilter = true, legacyOption = "announce34925target"})

--Special Warnings
local warnHeal				= mod:Warning({type = "interrupt", spellId = 34945, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn34945interrupt"})
local warnManaBurn			= mod:Warning({type = "interrupt", spellId = 15785, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn15785interrupt"})

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 34925 then
		warningCurseOfImpotence:Show(args.destName)
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 34945 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnHeal:Show(args.sourceName)
		warnHeal:Play("kickcast")
	elseif args:IsSpellID(15785, 34931) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnManaBurn:Show(args.sourceName)
		warnManaBurn:Play("kickcast")
	end
end
