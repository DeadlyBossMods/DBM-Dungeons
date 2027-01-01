local mod	= DBM:NewMod(663, "DBM-Party-MoP", 7, 246)
local L		= mod:GetLocalizedStrings()

if DBM:IsRetail() then
	mod.statTypes = "normal,heroic,challenge,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(59184)--59220 seem to be her mirror images
mod:SetEncounterID(1427)
mod:SetZone(1007)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_REMOVED 114062",
	"SPELL_CAST_START 114062",
	"UNIT_SPELLCAST_SUCCEEDED boss1"
)

--Regular Warnings
local warnWondrousRapidity		= mod:Warning({type = "spell", spellId = 114062, color = 2, legacyOption = "announce114062spell"})
local warnGravityFlux			= mod:Warning({type = "target", spellId = 114059, color = 1, legacyOption = "announce114059target"})
local warnWhirlofIllusion		= mod:Warning({type = "spell", spellId = 113808, color = 3, legacyOption = "announce113808spell"})

--Special Warnings
local warnWondrousRapdity	= mod:Warning({type = "dodge", spellId = 114062, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn114062dodge"})--Frontal cone fixate attack, easily dodged (in fact if you don't, i imagine it'll wreck you on heroic, "shockwave")

local timerWondrousRapidity		= mod:NewBuffFadesTimer(7.5, 114062)
local timerWondrousRapidityCD	= mod:NewCDTimer(14, 114062, nil, "Tank", 2, 5)
local timerGravityFlux			= mod:NewCDTimer(12, 114059) -- needs more review.

function mod:GravityFluxTarget()
	local targetname = self:GetBossTarget(59184)
	if not targetname then return end
	warnGravityFlux:Show(targetname)
end

function mod:OnCombatStart(delay)
	timerWondrousRapidityCD:Start(6-delay)
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 114062 then
		timerWondrousRapidityCD:Start()
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 114062 then
		if (warnWondrousRapdity.option and self.Options[warnWondrousRapdity.option]) then
			warnWondrousRapdity:Show()
			warnWondrousRapdity:Play("shockwave")
		else
			warnWondrousRapidity:Show()
		end
		timerWondrousRapidity:Start()
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if (spellId == 114059 or spellId == 114047) and self:AntiSpam(2, 1) then -- found 2 spellids on first cast, 4 spellids total (114035, 114038, 114047, 114059). needs more logs to confirm whether spellid is correct.
		self:ScheduleMethod(0.1, "GravityFluxTarget")
		timerGravityFlux:Start()
	elseif spellId == 113808 and self:AntiSpam(2, 2) then
		warnWhirlofIllusion:Show()
		timerGravityFlux:Cancel()
	end
end
