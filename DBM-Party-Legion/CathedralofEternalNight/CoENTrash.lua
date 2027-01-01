if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("CoENTrash", "DBM-Party-Legion", 12)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 239232 237391 238543 236737 242724 242760 239320 239266",
	"SPELL_AURA_APPLIED 238688 239161",
	"UNIT_SPELLCAST_START"
)

--TODO, Interrupt warning for Shadow Wall 241937?
--Regular Warnings
local warnFelStrike				= mod:Warning({type = "target", spellId = 236737, color = 2, legacyOption = "announce236737target"})

--Special Warnings
local warnFelStrikeDodge			= mod:Warning({type = "dodge", spellId = 236737, color = 1, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn236737dodge"})
local yellFelStrike				= mod:NewYell(236737)
local warnAlluringAroma		= mod:Warning({type = "interrupt", spellId = 237391, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn237391interrupt"})
local warnDemonicMending	= mod:Warning({type = "interrupt", spellId = 238543, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn238543interrupt"})
local warnDreadScream		= mod:Warning({type = "interrupt", spellId = 242724, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn242724interrupt"})
local warnBlindingGlare		= mod:Warning({type = "spell", spellId = 239232, color = 1, special = true, voiceVersion = 2, voice = "turnaway", legacyOption = "SpecWarn239232spell"})
local warnLumberingCrash	= mod:Warning({type = "run", spellId = 242760, color = 4, special = true, optionDefault = "Melee", voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn242760run"})
local warnShadowWave		= mod:Warning({type = "dodge", spellId = 238653, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn238653dodge"})
local warnChokingVines		= mod:Warning({type = "run", spellId = 238688, color = 4, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn238688run"})
local warnTomeSilence		= mod:Warning({type = "switch", spellId = 239161, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "targetchange", legacyOption = "SpecWarn239161switch"})
local warnFelblazeOrb		= mod:Warning({type = "dodge", spellId = 239320, color = 1, special = true, voiceVersion = 2, voice = "watchorb", legacyOption = "SpecWarn239320dodge"})
local warnVenomStorm		= mod:Warning({type = "dodge", spellId = 239266, color = 1, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn239266dodge"})

function mod:FelStrikeTarget(targetname, uId)
	if not targetname then
		warnFelStrike:Show(DBM_COMMON_L.UNKNOWN)
		return
	end
	if self:AntiSpam(2, targetname) then--In case two enemies target same target
		if targetname == UnitName("player") then
			warnFelStrikeDodge:Show()
			warnFelStrikeDodge:Play("watchstep")
			yellFelStrike:Yell()
		else
			warnFelStrike:CombinedShow(0.5, targetname)
		end
	end
end

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 236737 then
		self:BossTargetScanner(args.sourceGUID, "FelStrikeTarget", 0.1, 9)
	elseif spellId == 239232 then
		warnBlindingGlare:Show()
		warnBlindingGlare:Play("turnaway")
	elseif spellId == 237391 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnAlluringAroma:Show(args.sourceName)
		warnAlluringAroma:Play("kickcast")
	elseif spellId == 238543 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnDemonicMending:Show(args.sourceName)
		warnDemonicMending:Play("kickcast")
	elseif spellId == 242724 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnDreadScream:Show(args.sourceName)
		warnDreadScream:Play("kickcast")
	elseif spellId == 242760 then
		warnLumberingCrash:Show()
		warnLumberingCrash:Play("runout")
	elseif spellId == 239320 then
		warnFelblazeOrb:Show()
		warnFelblazeOrb:Play("watchorb")
	elseif spellId == 239266 then
		warnVenomStorm:Show()
		warnVenomStorm:Play("shockwave")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 238688 and args:IsPlayer() then
		warnChokingVines:Show()
		warnChokingVines:Play("runout")
	elseif spellId == 239161 and self:AntiSpam(4, 1) then
		warnTomeSilence:Show()
		warnTomeSilence:Play("targetchange")
	end
end

function mod:UNIT_SPELLCAST_START(uId, _, spellId)
	if spellId == 238653 then
		self:SendSync("ShadowWave")
	end
end

function mod:OnSync(msg)
	if msg == "ShadowWave" then
		warnShadowWave:Show()
		warnShadowWave:Play("shockwave")
	end
end
