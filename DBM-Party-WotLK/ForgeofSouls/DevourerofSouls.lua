local mod	= DBM:NewMod(616, "DBM-Party-WotLK", 14, 280)
local L		= mod:GetLocalizedStrings()

if not mod:IsClassic() then
	mod.statTypes = "normal,heroic,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(36502)
mod:SetEncounterID(2007)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 68982 68820 68939 68899",
	"SPELL_AURA_APPLIED 69051 68939",
	"SPELL_AURA_REMOVED 69051"
)

--Regular Warnings
local warnUnleashedSouls		= mod:Warning({type = "spell", spellId = 68939, color = 2, legacyOption = "announce68939spell"})
local warnWellofSouls			= mod:Warning({type = "spell", spellId = 68820, color = 2, legacyOption = "announce68820spell"})
local warnMirroredSoul			= mod:Warning({type = "target", spellId = 69051, color = 3, legacyOption = "announce69051target"})

--Special Warnings
local warnMirroredSoulReflect		= mod:Warning({type = "reflect", spellId = 69051, color = 1, special = true, voiceVersion = 2, voice = "stopattack", legacyOption = "SpecWarn69051reflect"})
local warnWailingSouls		= mod:Warning({type = "spell", spellId = 68899, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn68899spell"})
local warnPhantomBlast		= mod:Warning({type = "interrupt", spellId = 68982, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn68982interrupt"})

local timerMirroredSoul			= mod:NewTargetTimer(8, 69051, nil, nil, nil, 3)
local timerUnleashedSouls		= mod:NewBuffActiveTimer(5, 68939, nil, nil, nil, 2)

mod:AddSetIconOption("SetIconOnMirroredTarget", 69051, false, 0, {8})

function mod:SPELL_CAST_START(args)
	if args.spellId == 68982 and self:CheckInterruptFilter(args.sourceGUID, false, true) then						-- Phantom Blast
		warnPhantomBlast:Show(args.sourceName)
		warnPhantomBlast:Play("kickcast")
	elseif args.spellId == 68820 then					-- Well of Souls
		warnWellofSouls:Show()
	elseif args.spellId == 68939 then					-- Unleashed Souls
		warnUnleashedSouls:Show()
	elseif args.spellId == 68899 then					-- Wailing Souls
		warnWailingSouls:Show()
		warnWailingSouls:Play("aesoon")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 69051 and args:IsDestTypePlayer() then	-- Mirrored Soul
		warnMirroredSoul:Show(args.destName)
		timerMirroredSoul:Start(args.destName)
		warnMirroredSoulReflect:Show(args.sourceName)--if sourcename isn't good use L.name
		warnMirroredSoulReflect:Play("stopattack")
		if self.Options.SetIconOnMirroredTarget then
			self:SetIcon(args.destName, 8, 8)
		end
	elseif args.spellId == 68939 then							-- Unleashed Souls
		timerUnleashedSouls:Start()
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 69051 and args:IsDestTypePlayer() then	-- Mirrored Soul
		timerMirroredSoul:Cancel(args.destName)
		if self.Options.SetIconOnMirroredTarget then
			self:SetIcon(args.destName, 0)
		end
	end
end
