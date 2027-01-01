if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("SpiresofAscensionTrash", "DBM-Party-Shadowlands", 5)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetZone(2285)
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 317936 317963 327413 328295 328137 328331 317985",
	"SPELL_AURA_APPLIED 317936 317963 317661 328331"
)

--https://www.wowhead.com/guides/spires-of-ascension-shadowlands-dungeon-strategy-guide
--local warnDuelistDash					= mod:Warning({type = "target", spellId = 274400, color = 3, noFilter = true})

--General
--local warnGTFO						= mod:Warning({type = "gtfo", spellId = 257274, color = 1, special = true, voiceVersion = 8})
--Notable Kin-Tara Trash
local warnForswornDoctrine				= mod:Warning({type = "interrupt", spellId = 317936, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn317936interrupt"})
local warnForswornDoctrineDispel		= mod:Warning({type = "dispel", spellId = 317936, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn317936dispel"})
local warnBurdenofKnowledge				= mod:Warning({type = "interrupt", spellId = 317963, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn317963interrupt"})
local warnBurdenofKnowledgeDispel		= mod:Warning({type = "dispel", spellId = 317963, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn317963dispel"})
local warnRebelliousFist				= mod:Warning({type = "interrupt", spellId = 327413, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn327413interrupt"})
--Notable Ventunax Trash
local warnInsidiousVenomDispel			= mod:Warning({type = "dispel", spellId = 317661, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn317661dispel"})
--Notable Oryphrion Trash
local warnGreaterMending				= mod:Warning({type = "interrupt", spellId = 328295, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn328295interrupt"})
local warnDarkPulse						= mod:Warning({type = "interrupt", spellId = 328137, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn328137interrupt"})
local warnForcedConfession				= mod:Warning({type = "interrupt", spellId = 328331, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn328331interrupt"})
local warnForcedConfessionDispel		= mod:Warning({type = "dispel", spellId = 328331, color = 1, special = true, optionDefault = "RemoveMagic", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn328331dispel"})
local warnForcedConfessionYou			= mod:Warning({type = "moveaway", spellId = 328331, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn328331moveaway"})
local yellForcedConfession					= mod:NewYell(328331)
--Unknown Location
local specCrashingStrike					= mod:Warning({type = "dodge", spellId = 317985, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn317985dodge"})--Forsworn Squad-Leader

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 317936 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnForswornDoctrine:Show(args.sourceName)
		warnForswornDoctrine:Play("kickcast")
	elseif spellId == 317963 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnBurdenofKnowledge:Show(args.sourceName)
		warnBurdenofKnowledge:Play("kickcast")
	elseif spellId == 327413 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnRebelliousFist:Show(args.sourceName)
		warnRebelliousFist:Play("kickcast")
	elseif spellId == 328295 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnGreaterMending:Show(args.sourceName)
		warnGreaterMending:Play("kickcast")
	elseif spellId == 328137 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnDarkPulse:Show(args.sourceName)
		warnDarkPulse:Play("kickcast")
	elseif spellId == 328331 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnForcedConfession:Show(args.sourceName)
		warnForcedConfession:Play("kickcast")
	elseif spellId == 328331 and self:AntiSpam(3, 2) then
		specCrashingStrike:Show()
		specCrashingStrike:Play("watchstep")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 317936 and self:AntiSpam(3, 5) then
		warnForswornDoctrineDispel:Show(args.destName)
		warnForswornDoctrineDispel:Play("helpdispel")
	elseif spellId == 317963 and args:IsDestTypePlayer() and self:CheckDispelFilter("magic") and self:AntiSpam(3, 5) then
		warnBurdenofKnowledgeDispel:Show(args.destName)
		warnBurdenofKnowledgeDispel:Play("helpdispel")
	elseif spellId == 317661 and args:IsDestTypePlayer() and self:CheckDispelFilter("magic") and self:AntiSpam(3, 5) then
		warnInsidiousVenomDispel:Show(args.destName)
		warnInsidiousVenomDispel:Play("helpdispel")
	elseif spellId == 328331 then
		local dispelWarned = false
		if (warnForcedConfessionDispel.option and self.Options[warnForcedConfessionDispel.option]) and args:IsDestTypePlayer() and self:CheckDispelFilter("magic") and self:AntiSpam(3, 5) then
			warnForcedConfessionDispel:Show(args.destName)
			warnForcedConfessionDispel:Play("helpdispel")
			dispelWarned = true
		end
		if args:IsPlayer() then
			if not dispelWarned then--If player is a dispeller, they may have already gotten alert to dispel themselves
				warnForcedConfessionYou:Show()
				warnForcedConfessionYou:Play("runout")
			end
			yellForcedConfession:Yell()
		end
	end
end
