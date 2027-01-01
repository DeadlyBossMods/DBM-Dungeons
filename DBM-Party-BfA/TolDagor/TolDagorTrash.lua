if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("TolDagorTrash", "DBM-Party-BfA", 9)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetZone(1771)
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 259711 258128 258153 258317 258313 258634 258869 258917 258935",
	"SPELL_AURA_APPLIED 258153 265889 258133 259188"
)

--local warnRiotShield				= mod:Warning({type = "spell", spellId = 258317, color = 3})

--local yellArrowBarrage				= mod:NewYell(200343)
local warnLockdown				= mod:Warning({type = "dodge", spellId = 259711, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn259711dodge"})
local warnRighteousFlames		= mod:Warning({type = "dodge", spellId = 258917, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn258917dodge"})
local warnRiotShieldMove		= mod:Warning({type = "move", spellId = 258317, color = 1, special = true, voiceVersion = 2, voice = "moveboss", legacyOption = "SpecWarn258317move"})--Because it has a hard tank check, option default on for all
local warnHeavilyArmed			= mod:Warning({type = "run", spellId = 259188, color = 4, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn259188run"})
local warnDebilitatingShout		= mod:Warning({type = "interrupt", spellId = 258128, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn258128interrupt"})
local warnWateryDomeKick		= mod:Warning({type = "interrupt", spellId = 258153, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn258153interrupt"})
local warnHandcuff				= mod:Warning({type = "interrupt", spellId = 258313, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn258313interrupt"})
local warnBlaze					= mod:Warning({type = "interrupt", spellId = 258869, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn258869interrupt"})--Tank should hit this one
local warnFuselighter			= mod:Warning({type = "interrupt", spellId = 258634, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn258634interrupt"})--Everyone else hit this one
local warnInnerFlames			= mod:Warning({type = "interrupt", spellId = 258935, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn258935interrupt"})
local warnWateryDome			= mod:Warning({type = "dispel", spellId = 258153, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn258153dispel"})
local warnDarkStep				= mod:Warning({type = "dispel", spellId = 258133, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn258133dispel"})
local warnTorchStrike			= mod:Warning({type = "dispel", spellId = 265889, color = 1, special = true, optionDefault = "RemoveMagic", optionVersion = 2, voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn265889dispel2"})
local warnRiotShieldReflect			= mod:Warning({type = "reflect", spellId = 258317, color = 1, special = true, optionDefault = "CasterDps", voiceVersion = 2, voice = "stopattack", legacyOption = "SpecWarn258317reflect"})

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 259711 and self:IsValidWarning(args.sourceGUID) and self:AntiSpam(3, 6) then
		warnLockdown:Show()
		warnLockdown:Play("watchstep")
	elseif spellId == 258917 and self:IsValidWarning(args.sourceGUID) and self:AntiSpam(3, 6) then
		warnRighteousFlames:Show()
		warnRighteousFlames:Play("watchstep")
	elseif spellId == 258128 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnDebilitatingShout:Show(args.sourceName)
		warnDebilitatingShout:Play("kickcast")
	elseif spellId == 258153 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnWateryDomeKick:Show(args.sourceName)
		warnWateryDomeKick:Play("kickcast")
	elseif spellId == 258317 and self:IsValidWarning(args.sourceGUID) and self:AntiSpam(5, 3) then
		if self:IsTank() then
			warnRiotShieldMove:Show()
			warnRiotShieldMove:Play("moveboss")
		else
			warnRiotShieldReflect:Show(args.sourceName)
			warnRiotShieldReflect:Play("stopattack")
		end
	elseif spellId == 258153 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnHandcuff:Show(args.sourceName)
		warnHandcuff:Play("kickcast")
	elseif spellId == 258634 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnFuselighter:Show(args.sourceName)
		warnFuselighter:Play("kickcast")
	elseif spellId == 258869 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnBlaze:Show(args.sourceName)
		warnBlaze:Play("kickcast")
	elseif spellId == 258935 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnInnerFlames:Show(args.sourceName)
		warnInnerFlames:Play("kickcast")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 258153 and not args:IsDestTypePlayer() and self:AntiSpam(5, 1) then
		warnWateryDome:Show(args.destName)
		warnWateryDome:Play("helpdispel")
	elseif spellId == 258133 and not args:IsDestTypePlayer() and self:AntiSpam(5, 1) then
		warnDarkStep:Show(args.destName)
		warnDarkStep:Play("helpdispel")
	elseif spellId == 265889 and args:IsDestTypePlayer() and self:CheckDispelFilter("magic") and self:AntiSpam(5, 2) then
		warnTorchStrike:Show(args.destName)
		warnTorchStrike:Play("helpdispel")
	elseif spellId == 259188 and self:IsValidWarning(args.sourceGUID) and self:AntiSpam(5, 4) then
		warnHeavilyArmed:Show()
		warnHeavilyArmed:Play("justrun")
	end
end
