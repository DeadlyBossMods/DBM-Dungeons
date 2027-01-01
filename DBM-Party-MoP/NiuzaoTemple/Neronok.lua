local mod	= DBM:NewMod(727, "DBM-Party-MoP", 6, 324)
local L		= mod:GetLocalizedStrings()

if DBM:IsRetail() then
	mod.statTypes = "normal,heroic,challenge,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(62205)
mod:SetEncounterID(1464)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 121447 121443 121282",
	"SPELL_INTERRUPT"
)

--Regular Warnings
local warnResin				= mod:Warning({type = "target", spellId = 121447, color = 3, noFilter = true, legacyOption = "announce121447target"})

--Special Warnings
local warnGustingWinds	= mod:Warning({type = "spell", spellId = 121282, color = 2, special = true, voiceVersion = 2, voice = "phasechange", legacyOption = "SpecWarn121282spell"})
local warnResinYou			= mod:Warning({type = "you", spellId = 121447, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn121447you"})
local warnCausticPitch	= mod:Warning({type = "move", spellId = 121443, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn121443move"})

local timerResinCD			= mod:NewCDTimer(20, 121447, nil, nil, nil, 3)--20-25 sec variation

mod.vb.windsActive = false

function mod:OnCombatStart(delay)
	self.vb.windsActive = false
	timerResinCD:Start(7-delay)
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 121447 then
		if args:IsPlayer() then
			warnResinYou:Show()
			warnResinYou:Play("targetyou")
		else
			warnResin:Show(args.destName)
		end
	elseif args.spellId == 121443 and args:IsPlayer() then
		warnCausticPitch:Show()
		warnCausticPitch:Play("watchfeet")
	elseif args.spellId == 121282 and not self.vb.windsActive then
		self.vb.windsActive = true
		timerResinCD:Cancel()
		warnGustingWinds:Show()
		warnGustingWinds:Play("phasechange")
	end
end

function mod:SPELL_INTERRUPT(args)
	if (type(args.extraSpellId) == "number" and args.extraSpellId == 121282) and self:AntiSpam() then
		self.vb.windsActive = false
		timerResinCD:Start(10)
	end
end
