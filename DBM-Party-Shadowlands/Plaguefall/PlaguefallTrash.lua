if DBM:IsRestricted() then return end
local mod	= DBM:NewMod("PlaguefallTrash", "DBM-Party-Shadowlands", 2)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:SetZone(2289)
--mod:SetModelID(47785)

mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true

mod:RegisterEvents(
	"SPELL_CAST_START 328016 328177 327584 327581 330403 327233 328986 318949 319070 328338 328475",
	"SPELL_CAST_SUCCESS 320517",
	"SPELL_AURA_APPLIED 328015 320072 320103 336451",
	"SPELL_AURA_REMOVED 320103"
)

--TODO, maybe auto icon marking/tracking of slimes summoned via 327598
--Notable Globgrog Trash
local warnFungistorm					= mod:Warning({type = "spell", spellId = 328177, color = 2, optionDefault = "Healer", legacyOption = "announce328177spell"})
local warnBeckonSlime					= mod:Warning({type = "cast", spellId = 327581, color = 1, castTime = 6, legacyOption = "announce327581cast"})--Cast 3 seconds, plus 3 seconds til slime appears
--Notable Doctor Ickus Trash
local warnViolentDetonation				= mod:Warning({type = "cast", spellId = 328986, color = 2, legacyOption = "announce328986cast"})
--Notable Domina Venomblade
--Unknown
local warnEnvelopingWebbing				= mod:Warning({type = "cast", spellId = 328475, color = 2, legacyOption = "announce328475cast"})

--General
local warnGTFO						= mod:Warning({type = "gtfo", spellId = 320072, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn320072gtfo"})
--Notable Globgrog Trash
local warnWingBuffet				= mod:Warning({type = "dodge", spellId = 330403, color = 1, special = true, optionDefault = "Tank", voiceVersion = 8, voice = "shockwave", legacyOption = "SpecWarn330403dodge"})
local warnBelchPlague				= mod:Warning({type = "dodge", spellId = 327233, color = 1, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn327233dodge"})
--Notable Doctor Ickus Trash
local warnFesteringBelch			= mod:Warning({type = "dodge", spellId = 318949, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn318949dodge"})
local specWarCorrosiveGunk				= mod:Warning({type = "interrupt", spellId = 319070, color = 1, special = true, optionDefault = false, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn319070interrupt"})--Spam cast. Even with Cd filter this may annoy users, off by default
--Notable Domina Venomblade
local warnBulwarkofMaldraxxus		= mod:Warning({type = "move", spellId = 336451, color = 1, special = true, optionDefault = "Tank", voiceVersion = 10, voice = "mobout", legacyOption = "SpecWarn336451move"})
--Notable Margrave Stradama Trash
local warnCallVenomfang				= mod:Warning({type = "interrupt", spellId = 328338, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn328338interrupt"})
--Unknown
local warnWonderGrow				= mod:Warning({type = "interrupt", spellId = 328016, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn328016interrupt"})
local warnWonderGrowDispel			= mod:Warning({type = "dispel", spellId = 328015, color = 1, special = true, optionDefault = "MagicDispeller", voiceVersion = 2, voice = "dispelboss", legacyOption = "SpecWarn328015dispel"})
local warnJaggedSpines				= mod:Warning({type = "dodge", spellId = 320517, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn320517dodge"})

local timerMetamorphosis				= mod:NewCastTimer(10, 322232, nil, nil, nil, 1)

--mod:GroupSpells(328016, 328015)--Group two wonder grows (they use diff spell Ids because they have diff icons, so it's clearer which is interrupt and which is dispel

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc

mod.vb.metaCast = 0--Disconnects or reloads or leaving/entering the zone when it's at a non 0 count will break timer accuracy

--function mod:RicochetingTarget(targetname, uId)
--	if not targetname then return end
--	warnRicochetingThrow:Show(targetname)
--	if targetname == UnitName("player") then
--		yellRicochetingThrow:Yell()
--	end
--end

function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	if not self:IsValidWarning(args.sourceGUID) then return end--Filter all casts done by mobs in combat with npcs/other mobs.
	local spellId = args.spellId
	if spellId == 328016 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnWonderGrow:Show(args.sourceName)
		warnWonderGrow:Play("kickcast")
	elseif spellId == 319070 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		specWarCorrosiveGunk:Show(args.sourceName)
		specWarCorrosiveGunk:Play("kickcast")
	elseif spellId == 328338 and self:CheckInterruptFilter(args.sourceGUID, false, true) then
		warnCallVenomfang:Show(args.sourceName)
		warnCallVenomfang:Play("kickcast")
	elseif spellId == 328177 and self:AntiSpam(3, 4) then
		warnFungistorm:Show()
	elseif (spellId == 327584 or spellId == 327581) and self:AntiSpam(3, 6) then
		warnBeckonSlime:Show()
	elseif spellId == 330403 and self:AntiSpam(3, 2) then
		warnWingBuffet:Show()
		warnWingBuffet:Play("shockwave")
	elseif spellId == 327233 and self:AntiSpam(3, 2) then
		warnBelchPlague:Show()
		warnBelchPlague:Play("shockwave")
	elseif spellId == 318949 and self:AntiSpam(3, 2) then
		warnFesteringBelch:Show()
		warnFesteringBelch:Play("shockwave")
	elseif spellId == 328986 and self:AntiSpam(3, 6) then
		warnViolentDetonation:Show()
	elseif spellId == 328475 and self:AntiSpam(3, 6) then
		warnEnvelopingWebbing:Show()
--	elseif spellId == 272402 then
--		self:ScheduleMethod(0.1, "BossTargetScanner", args.sourceGUID, "RicochetingTarget", 0.1, 4)
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 320517 and self:AntiSpam(3, 2) then
		--Using success because it can be interrupted, so we don't want to warn to dodge it unless it's NOT interupted
		warnJaggedSpines:Show()
		warnJaggedSpines:Play("watchstep")
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 328015 and self:IsValidWarning(args.destGUID) then
		warnWonderGrowDispel:CombinedShow(1, args.destName)
		warnWonderGrowDispel:ScheduleVoice(1, "dispelboss")
	elseif spellId == 320072 and args:IsPlayer() and self:AntiSpam(3, 1) then
		warnGTFO:Show(args.spellName)
		warnGTFO:Play("watchfeet")
--	elseif spellId == 328015 and args:IsDestTypePlayer() and self:CheckDispelFilter() and self:AntiSpam(3, 5) then
--		specWarnBestialWrath:Show(args.destName)
--		specWarnBestialWrath:Play("helpdispel")
	elseif spellId == 320103 then--This may need valid warning filter too not sure yet
		self.vb.metaCast = self.vb.metaCast + 1
		if self.vb.metaCast == 1 then
			timerMetamorphosis:Start()
		end
	elseif spellId == 336451 and self:IsValidWarning(args.destGUID) and args:IsDestTypeHostile() and self:AntiSpam(3, 5) then
		warnBulwarkofMaldraxxus:Show()
		warnBulwarkofMaldraxxus:Play("mobout")
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 320103 then
		self.vb.metaCast = self.vb.metaCast - 1
		if self.vb.metaCast == 0 then
			timerMetamorphosis:Stop()
		end
	end
end

--[[
function mod:SPELL_CAST_SUCCESS(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 200343 then

	end
end
--]]
