if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("DeOtherSideTrash", "DBM-Party-Shadowlands", 7)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetZone(2291)
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 334051 342869 333787 332671 332666 332706 332612 331927 332156 332084 340026",
	"SPELL_CAST_SUCCESS 328740",
	"SPELL_AURA_APPLIED 333227 332666 334493 333250"
--	"SPELL_AURA_REMOVED 333227"
)

--All warnings/recommendations drycoded from https://www.wowhead.com/guides/de-other-side-shadowlands-dungeon-strategy-guide
--Notable Ring Trash
local warnUndyingRage					= mod:Warning({type = "target", spellId = 333227, color = 3, optionDefault = "Tank|Healer", noFilter = true, legacyOption = "announce333227target"})
local warnEnragedMask					= mod:Warning({type = "spell", spellId = 342869, color = 1, legacyOption = "announce342869spell"})

--General
--local warnGTFOPlaceholder			= mod:Warning({type = "gtfo", spellId = 257274, color = 1, special = true, voiceVersion = 8})
--Notable Ring Trash
local warnEruptingDarkness			= mod:Warning({type = "dodge", spellId = 334051, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn334051dodge"})
local warnRage						= mod:Warning({type = "spell", spellId = 333787, color = 2, special = true, optionDefault = "Healer", voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn333787spell"})
local warnUndyingRageDispel				= mod:Warning({type = "dispel", spellId = 333227, color = 1, special = true, optionDefault = "RemoveEnrage", voiceVersion = 2, voice = "enrage", legacyOption = "SpecWarn333227dispel"})
--Notable Hakkar Trash
local warnBladestorm				= mod:Warning({type = "run", spellId = 332671, color = 2, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn332671run"})
local warnRenew						= mod:Warning({type = "interrupt", spellId = 332666, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn332666interrupt"})
local warnRenewDispel				= mod:Warning({type = "dispel", spellId = 332666, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn332666dispel"})
local warnHeal						= mod:Warning({type = "interrupt", spellId = 332706, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn332706interrupt"})
local warnHealingwave				= mod:Warning({type = "interrupt", spellId = 332612, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn332612interrupt"})
--Notable The Manastorms Trash
local warnHaywire					= mod:Warning({type = "moveto", spellId = 331927, color = 2, special = true, voiceVersion = 2, voice = "findshelter", legacyOption = "SpecWarn331927moveto"})
local warnSpinningUp				= mod:Warning({type = "run", spellId = 332156, color = 2, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn332156run"})
local warnSelfCleaningCycle			= mod:Warning({type = "interrupt", spellId = 332084, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn332084interrupt"})
--Notable Dealer Xy'exa Trash
local warnSporificShimmerdust		= mod:Warning({type = "jump", spellId = 334493, color = 1, special = true, voiceVersion = 6, voice = "keepjump", legacyOption = "SpecWarn334493jump"})
local warnWailingGrief				= mod:Warning({type = "spell", spellId = 340026, color = 2, special = true, voiceVersion = 2, voice = "fearsoon", legacyOption = "SpecWarn340026spell"})
--Unknown
local warnDarkLotus					= mod:Warning({type = "dodge", spellId = 328740, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn328740dodge"})
local warnGTFO							= mod:Warning({type = "gtfo", spellId = 333250, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn333250gtfo"})

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 generalized, 7 GTFO

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 334051 and self:AntiSpam(3, 2) then
		warnEruptingDarkness:Show()
		warnEruptingDarkness:Play("shockwave")
	elseif spellId == 342869 and self:AntiSpam(3, 6) then
		warnEnragedMask:Show()
	elseif spellId == 333787 and self:AntiSpam(5, 5) then
		warnRage:Show()
		warnRage:Play("aesoon")
	elseif spellId == 332671 and self:AntiSpam(5, 1) then
		warnBladestorm:Show()
		warnBladestorm:Play("justrun")
	elseif spellId == 332666 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnRenew:Show(args.sourceName)
		warnRenew:Play("kickcast")
	elseif spellId == 332706 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnHeal:Show(args.sourceName)
		warnHeal:Play("kickcast")
	elseif spellId == 332612 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnHealingwave:Show(args.sourceName)
		warnHealingwave:Play("kickcast")
	elseif spellId == 332084 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnSelfCleaningCycle:Show(args.sourceName)
		warnSelfCleaningCycle:Play("kickcast")
	elseif spellId == 331927 and self:AntiSpam(4, 2) then
		warnHaywire:Show(DBM_COMMON_L.BREAK_LOS)
		warnHaywire:Play("findshelter")
	elseif spellId == 332156 and self:AntiSpam(5, 1) then
		warnSpinningUp:Show()
		warnSpinningUp:Play("justrun")
	elseif spellId == 340026 then
		warnWailingGrief:Show()
		warnWailingGrief:Play("fearsoon")
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 328740 and self:AntiSpam(3, 2) then
		--Using success because it can be interrupted, so we don't want to warn to dodge it unless it's NOT interupted
		warnDarkLotus:Show()
		warnDarkLotus:Play("watchstep")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 333227 and self:AntiSpam(3, 5) then
		if (warnUndyingRageDispel.option and self.Options[warnUndyingRageDispel.option]) then
			warnUndyingRageDispel:Show(args.destName)
			warnUndyingRageDispel:Play("enrage")
		else
			warnUndyingRage:Show(args.destName)
		end
	elseif spellId == 332666 and args:IsDestTypeHostile() and self:AntiSpam(3, 5) then
		warnRenewDispel:Show(args.destName)
		warnRenewDispel:Play("helpdispel")
	elseif spellId == 334493 and args:IsPlayer() then
		warnSporificShimmerdust:Show()
		warnSporificShimmerdust:Play("keepjump")
	elseif spellId == 333250 and args:IsPlayer() and self:AntiSpam(3, 7) then
		warnGTFO:Show(args.spellName)
		warnGTFO:Play("watchfeet")
	end
end
