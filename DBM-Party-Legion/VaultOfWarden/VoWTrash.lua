if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("VoWTrash", "DBM-Party-Legion", 10)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 196799 193069 196799 196249",
	"SPELL_AURA_APPLIED 202615 193069"
)

--Regular Warnings
local warnTorment				= mod:Warning({type = "target", spellId = 202615, color = 2, legacyOption = "announce202615target"})
local warnNightmares			= mod:Warning({type = "target", spellId = 193069, color = 3, legacyOption = "announce193069target"})

--Special Warnings
local warnUnleashedFury		= mod:Warning({type = "spell", spellId = 196799, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn196799spell"})
local warnNightmaresInterrupt		= mod:Warning({type = "interrupt", spellId = 193069, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn193069interrupt"})
local yellNightmares			= mod:NewYell(193069)
local yellTorment				= mod:NewYell(202615)
local warnMeteor			= mod:Warning({type = "spell", spellId = 196249, color = 1, special = true, voiceVersion = 2, voice = "gathershare", legacyOption = "SpecWarn196249spell"})

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 196799 and self:AntiSpam(4, 1) then
		warnUnleashedFury:Show()
		warnUnleashedFury:Play("aesoon")
	elseif spellId == 193069 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnNightmaresInterrupt:Show(args.sourceName)
		warnNightmaresInterrupt:Play("kickcast")
	elseif spellId == 196249 then
		warnMeteor:Show()
		warnMeteor:Play("gathershare")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 202615 then
		warnTorment:Show(args.destName)
		if args:IsPlayer() then
			yellTorment:Yell()
		end
	elseif spellId == 193069 then
		warnNightmares:CombinedShow(0.3, args.destName)
		if args:IsPlayer() then
			yellNightmares:Yell()
		end
	end
end
