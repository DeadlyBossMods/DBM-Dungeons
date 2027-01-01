if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("SoTTrash", "DBM-Party-Legion", 13)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)
mod:SetZone(1753)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 248304 245585 245727 248133 248184 248227",
	"SPELL_AURA_APPLIED 249077 249081"
)

--Regular Warnings
local warnCorruptingVoid			= mod:Warning({type = "target", spellId = 245510, color = 2, legacyOption = "announce245510target"})
local warnSupField					= mod:Warning({type = "target", spellId = 249081, color = 2, legacyOption = "announce249081target"})
local warnWildSummon				= mod:Warning({type = "cast", spellId = 248304, color = 2, legacyOption = "announce248304cast"})

--Special Warnings
local warnCorruptingVoidMoveAway		= mod:Warning({type = "moveaway", spellId = 245510, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn245510moveaway"})
local warnDarkMatter			= mod:Warning({type = "switch", spellId = 248227, color = 1, special = true, voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn248227switch"})
local yellCorruptingVoid			= mod:NewYell(245510)
local warnSupFieldYou				= mod:Warning({type = "you", spellId = 249081, color = 1, special = true, voiceVersion = 2, voice = "stopmove", legacyOption = "SpecWarn249081you"})
local yellSupField					= mod:NewYell(249081)
local warnVoidDiffusion			= mod:Warning({type = "interrupt", spellId = 245585, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn245585interrupt"})
local warnConsumeEssence		= mod:Warning({type = "interrupt", spellId = 245727, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn245727interrupt"})
local warnStygianBlast			= mod:Warning({type = "interrupt", spellId = 248133, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn248133interrupt"})
local warnDarkFlay				= mod:Warning({type = "interrupt", spellId = 248184, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn248184interrupt"})

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 248304 then
		warnWildSummon:Show()
	elseif spellId == 245585 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnVoidDiffusion:Show(args.sourceName)
		warnVoidDiffusion:Play("kickcast")
	elseif spellId == 245727 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnConsumeEssence:Show(args.sourceName)
		warnConsumeEssence:Play("kickcast")
	elseif spellId == 248133 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnStygianBlast:Show(args.sourceName)
		warnStygianBlast:Play("kickcast")
	elseif spellId == 248184 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnDarkFlay:Show(args.sourceName)
		warnDarkFlay:Play("kickcast")
	elseif spellId == 248227 then
		warnDarkMatter:Show()
		warnDarkMatter:Play("killmob")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 249077 and self:AntiSpam(3, args.destName) then
		if args:IsPlayer() then
			warnCorruptingVoidMoveAway:Show()
			warnCorruptingVoidMoveAway:Play("runout")
			yellCorruptingVoid:Yell()
		else
			warnCorruptingVoid:Show(args.destName)
		end
	elseif spellId == 249081 and self:AntiSpam(3, args.destName) then
		if args:IsPlayer() then
			warnSupFieldYou:Show()
			warnSupFieldYou:Play("stopmove")
			yellSupField:Yell()
		else
			warnSupField:Show(args.destName)
		end
	end
end
