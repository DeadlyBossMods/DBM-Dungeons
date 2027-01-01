local mod	= DBM:NewMod(686, "DBM-Party-MoP", 3, 312)
local L		= mod:GetLocalizedStrings()

if DBM:IsRetail() then
	mod.statTypes = "normal,heroic,challenge,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(56884)
mod:SetEncounterID(1306)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 131521 107087 107356",
	"SPELL_CAST_START 115002",
	"UNIT_SPELLCAST_SUCCEEDED boss1"
)

--Regular Warnings
local warnRingofMalice		= mod:Warning({type = "spell", spellId = 131521, color = 2, legacyOption = "announce131521spell"})
local warnHazeofHate		= mod:Warning({type = "target", spellId = 107087, color = 3, legacyOption = "announce107087target"})

--Special Warnings
local warnGrippingHatred= mod:Warning({type = "switch", spellId = -5817, color = 1, special = true, voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn-5817switch"})
local warnHazeofHateYou	= mod:Warning({type = "you", spellId = 107087, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn107087you"})
local warnRisingHate	= mod:Warning({type = "interrupt", spellId = 107356, color = 1, special = true, optionDefault = "-Healer", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn107356interrupt"})

local timerRingofMalice		= mod:NewBuffActiveTimer(15, 131521, nil, nil, nil, 2)
local timerGrippingHatredCD	= mod:NewNextTimer(45.5, 115002, nil, nil, nil, 1)

mod:AddBoolOption("InfoFrame", true)

local Hate = DBM:EJ_GetSectionInfo(5827)

function mod:OnCombatStart(delay)
	if self.Options.InfoFrame then
		DBM.InfoFrame:SetHeader(Hate)
		DBM.InfoFrame:Show(5, "playerpower", 5, ALTERNATE_POWER_INDEX)
	end
end

function mod:OnCombatEnd()
	if self.Options.InfoFrame then
		DBM.InfoFrame:Hide()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 131521 then
		warnRingofMalice:Show()
		timerRingofMalice:Start()
	elseif args.spellId == 107087 then
		if args:IsPlayer() then
			warnHazeofHateYou:Show()
			warnHazeofHateYou:Play("targetyou")--lazy voice, forgot to get one added for "use extra action button"
		else
			warnHazeofHate:Show(args.destName)
		end
	elseif args.spellId == 107356 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnRisingHate:Show(args.destName)
		warnRisingHate:Play("kickcast")
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 115002 and self:AntiSpam(5, 2) then
		warnGrippingHatred:Show()
		warnGrippingHatred:Play("killmob")
		timerGrippingHatredCD:Start()
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 125891 then
		DBM:EndCombat(self)
	end
end
