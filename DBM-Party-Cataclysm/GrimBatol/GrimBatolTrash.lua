if DBM:IsRestricted() or not DBM:IsRetail() then return end
local mod	= DBM:NewMod("GrimBatolTrash", "DBM-Party-Cataclysm", 3)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
--mod:SetModelID(47785)
mod.isTrashMod = true
mod.isTrashModBossFightAllowed = true
mod:SetZone(670)
mod:RegisterZoneCombat(670)

mod:RegisterEvents(
	"SPELL_CAST_START 451871 456696 451939 451378 76711 456711 456713 451387 451067 451391 451965 462216 451971 451241",
	"SPELL_CAST_SUCCESS 451613 451224 456696 451871 451612 451939 451378 451379 451965 76711 451971 456711 456713 451391 462216 451395 451241",
	"SPELL_INTERRUPT",
	"SPELL_AURA_APPLIED 451613 451614 451379 451224 451394 451395",
--	"SPELL_AURA_APPLIED_DOSE",
	"SPELL_AURA_REMOVED 451613",
	"UNIT_DIED"
)

--[[
(ability.id = 451871 or ability.id = 451612 or ability.id = 451939 or ability.id = 451379 or ability.id = 451378 or ability.id = 76711 or ability.id = 456711 or ability.id = 456713 or ability.id = 451387 or ability.id = 451067 or ability.id = 451391 or ability.id = 451965 or ability.id = 462216 or ability.id = 451971 or ability.id = 451395 or ability.id = 451241) and (type = "begincast" or type = "cast")
 or (ability.id = 451613 or ability.id = 451224) and type = "cast"
 or stoppedAbility.id = 451871 or stoppedAbility.id = 76711
 or ability.id = 456696 and (type = "begincast" or type = "cast")
 or (source.type = "NPC" and source.firstSeen = timestamp and source.id = 211261) or (target.type = "NPC" and target.firstSeen = timestamp and target.id = 211261)
--]]
--Regular Warnings
local warnRive							= mod:Warning({type = "cast", spellId = 451378, color = 2, optionDefault = "Tank|Healer", legacyOption = "announce451378cast"})
local warnMassTremor					= mod:Warning({type = "cast", spellId = 451871, color = 1, legacyOption = "announce451871cast"})--High Prio off interrupt backup
local warnSearMind						= mod:Warning({type = "cast", spellId = 76711, color = 1, legacyOption = "announce76711cast"})--High Prio off interrupt backup
local warnMoltenWake					= mod:Warning({type = "spell", spellId = 451965, color = 1, legacyOption = "announce451965spell"})
local warnMindPiercer					= mod:Warning({type = "target", spellId = 451394, color = 3, noFilter = true, legacyOption = "announce451394target"})

--Special Warnings
local warnUmbralWind				= mod:Warning({type = "spell", spellId = 451939, color = 2, special = true, voiceVersion = 2, voice = "carefly", legacyOption = "SpecWarn451939spell"})
local warnAscension					= mod:Warning({type = "dodge", spellId = 451387, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn451387dodge"})
local warnObsidianStomp				= mod:Warning({type = "dodge", spellId = 456696, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn456696dodge"})
local warnShadowlavaBlast			= mod:Warning({type = "dodge", spellId = 456711, color = 2, special = true, voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn456711dodge"})
local warnDarkEruption				= mod:Warning({type = "moveaway", spellId = 456713, color = 2, special = true, voiceVersion = 2, voice = "range5", legacyOption = "SpecWarn456713moveaway"})
local warnDecapitate				= mod:Warning({type = "dodge", spellId = 451067, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn451067dodge"})
local warnMindPiercerDodge				= mod:Warning({type = "dodge", spellId = 451391, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn451391dodge"})
local warnBlazingShadowflame		= mod:Warning({type = "dodge", spellId = 462216, color = 2, special = true, voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn462216dodge"})
local warnTwilightFlames			= mod:Warning({type = "moveaway", spellId = 451612, color = 2, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn451612moveaway"})
local warnLavaFist					= mod:Warning({type = "defensive", spellId = 451971, color = 2, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn451971defensive"})--12.8
local warnShadowFlameSlash			= mod:Warning({type = "defensive", spellId = 451241, color = 2, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn451241defensive"})
local warnCorrupt					= mod:Warning({type = "defensive", spellId = 451395, color = 2, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn451395defensive"})
local yellTwilightFlames				= mod:NewShortYell(451612)
local yellTwilightFlamesFades			= mod:NewShortFadesYell(451612)
local warnRecklessTacticDispel		= mod:Warning({type = "dispel", spellId = 451379, color = 1, special = true, optionDefault = "RemoveEnrage", voiceVersion = 2, voice = "enrage", legacyOption = "SpecWarn451379dispel"})
local warnEnvelopingShadowflame		= mod:Warning({type = "dispel", spellId = 451224, color = 1, special = true, optionDefault = "RemoveCurse", voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn451224dispel"})
local warnMassTremorInterrupt				= mod:Warning({type = "interrupt", spellId = 451871, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn451871interrupt"})--High Prio
local warnSearMindInterrupt					= mod:Warning({type = "interrupt", spellId = 76711, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn76711interrupt"})--High Prio
local warnGTFO						= mod:Warning({type = "gtfo", spellId = 451614, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn451614gtfo"})

local timerMassTremorCD					= mod:NewCDPNPTimer(23, 451871, nil, nil, nil, 2)--Valid August 11
local timerObsidianStompCD				= mod:NewCDNPTimer(17, 456696, nil, nil, nil, 3)--Valid August 11
local timerTwilightFlamesCD				= mod:NewCDNPTimer(20.6, 451612, nil, nil, nil, 3)--Valid August 11
local timerUmbralWindCD					= mod:NewCDNPTimer(23, 451939, nil, nil, nil, 2)--Valid August 11
local timerRecklessTacticCD				= mod:NewCDNPTimer(15.7, 451379, nil, nil, nil, 5, nil, DBM_COMMON_L.ENRAGE_ICON)--Valid August 11
local timerRiveCD						= mod:NewCDNPTimer(18.1, 451378, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)--Valid August 11
local timerShadowlavaBlastCD			= mod:NewCDPNPTimer(18.1, 456711, nil, nil, nil, 3)--Valid August 11
local timerDarkEruptionCD				= mod:NewCDNPTimer(20.6, 456713, nil, nil, nil, 3)--Valid August 11
--local timerAscensionCD				= mod:NewCDNPTimer(20, 451387, nil, nil, nil, 2)--Not able to find a double cast on August 11
--local timerDecapitateCD				= mod:NewCDNPTimer(18.1, 451067, nil, nil, nil, 3)--Not able to find a single cast on August 11
local timerEnvelopingShadowflameCD		= mod:NewCDNPTimer(20.6, 451224, nil, nil, nil, 3, nil, DBM_COMMON_L.CURSE_ICON)--Valid August 11. Small Sample, could be shorter
local timerMindPiercerCD				= mod:NewCDNPTimer(18.1, 451391, nil, nil, nil, 3)--Valid August 11
local timerCorruptCD					= mod:NewCDNPTimer(18.1, 451395, nil, nil, nil, 3)
--local timerSearMindCD					= mod:NewCDPNPTimer(20.4, 76711, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)--Valid August 11
local timerMoltenWakeCD					= mod:NewCDNPTimer(18.1, 451965, nil, nil, nil, 2)--Valid August 11
local timerLavaFistCD					= mod:NewCDNPTimer(23, 451971, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)--Valid August 11
local timerShadowflameSlashCD			= mod:NewCDNPTimer(16.7, 451241, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerBlazingShadowflameCD			= mod:NewCDPNPTimer(16.0, 462216, nil, nil, nil, 3)--Valid August 21
--local playerName = UnitName("player")

--Antispam IDs for this mod: 1 run away, 2 dodge, 3 dispel, 4 incoming damage, 5 you/role, 6 misc, 7 off interrupt, 8 GTFO

--[[
function mod:CLTarget(targetname)
	if not targetname then return end
	if targetname == UnitName("player") then
		if self:AntiSpam(4, 5) then
			specWarnChainLightning:Show()
			specWarnChainLightning:Play("runout")
		end
		yellChainLightning:Yell()
	end
end
--]]


function mod:SPELL_CAST_START(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if not self:IsValidWarning(args.sourceGUID) then return end
	if spellId == 451871 then
		if (warnMassTremorInterrupt.option and self.Options[warnMassTremorInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnMassTremorInterrupt:Show(args.sourceName)
			warnMassTremorInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnMassTremor:Show()
		end
	elseif spellId == 456696 then--Spammed by non combat enemies entire instance, if IsValidWarning above isn't enough, additional filter messages needed
		if self:AntiSpam(2.5, 2) then
			warnObsidianStomp:Show()
			warnObsidianStomp:Play("watchstep")
		end
	elseif spellId == 451939 then
		if self:AntiSpam(3, 5) then
			warnUmbralWind:Show()
			warnUmbralWind:Play("carefly")
		end
	elseif spellId == 451378 then
		if self:AntiSpam(3, 5) then
			warnRive:Show()
		end
	elseif spellId == 76711 then
		if (warnSearMindInterrupt.option and self.Options[warnSearMindInterrupt.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnSearMindInterrupt:Show(args.sourceName)
			warnSearMindInterrupt:Play("kickcast")
		elseif self:AntiSpam(3, 7) then
			warnSearMind:Show()
		end
	elseif spellId == 456711 then
		if self:AntiSpam(3, 2) then
			warnShadowlavaBlast:Show()
			warnShadowlavaBlast:Play("frontal")
		end
	elseif spellId == 456713 then
		if self:AntiSpam(3, 2) then
			warnDarkEruption:Show()
			warnDarkEruption:Play("range5")
		end
	elseif spellId == 451387 then
		--timerAscensionCD:Start()
		if self:AntiSpam(3, 4) then
			warnAscension:Show()
			warnAscension:Play("aesoon")
		end
	elseif spellId == 451067 then
		if self:AntiSpam(3, 2) then
			warnDecapitate:Show()
			warnDecapitate:Play("watchstep")
		end
	elseif spellId == 451391 then
		if self:AntiSpam(3, 2) then
			warnMindPiercerDodge:Show()
			warnMindPiercerDodge:Play("watchstep")
		end
	elseif spellId == 451965 then
		if self:AntiSpam(3, 4) then
			warnMoltenWake:Show()
		end
	elseif spellId == 451971 then
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) and self:AntiSpam(3, 5) then
			warnLavaFist:Show()
			warnLavaFist:Play("defensive")
		end
	elseif spellId == 462216 then
		if self:AntiSpam(3, 2) then
			warnBlazingShadowflame:Show()
			warnBlazingShadowflame:Play("frontal")
		end
	elseif spellId == 451241 then
		if self:IsTanking("player", nil, nil, true, args.sourceGUID) and self:AntiSpam(3, 5) then
			warnShadowFlameSlash:Show()
			warnShadowFlameSlash:Play("defensive")
		end
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if not self:IsValidWarning(args.sourceGUID) then return end
	if spellId == 451224 then
		timerEnvelopingShadowflameCD:Start(19.1, args.sourceGUID)--20.6-1.5
	elseif spellId == 456696 then--Spammed by non combat enemies entire instance, if IsValidWarning above isn't enough, additional filter messages needed
		timerObsidianStompCD:Start(16, args.sourceGUID)
	elseif spellId == 451871 then
		timerMassTremorCD:Start(20, args.sourceGUID)
	elseif spellId == 451612 then
		timerTwilightFlamesCD:Start(19.1, args.sourceGUID)--20.6-1.5
	elseif spellId == 451939 then
		timerUmbralWindCD:Start(19, args.sourceGUID)--23-4
	elseif spellId == 451378 then
		timerRiveCD:Start(17.1, args.sourceGUID)--18.1-1
	elseif spellId == 451379 then
		timerRecklessTacticCD:Start(15.2, args.sourceGUID)
	elseif spellId == 451965 then
		timerMoltenWakeCD:Start(16.1, args.sourceGUID)--18.1-2
	--elseif spellId == 76711 then
	--	timerSearMindCD:Start(18.9, args.sourceGUID)
	elseif spellId == 451971 then
		timerLavaFistCD:Start(20, args.sourceGUID)--23-3
	elseif spellId == 456711 then
		timerShadowlavaBlastCD:Start(15.6, args.sourceGUID)--18.1-2.5
	elseif spellId == 456713 then
		timerDarkEruptionCD:Start(17.6, args.sourceGUID)--20.6-3
	elseif spellId == 451391 then
		timerMindPiercerCD:Start(15.1, args.sourceGUID)--18.1-3
	elseif spellId == 462216 then
		timerBlazingShadowflameCD:Start(16.0, args.sourceGUID)
	elseif spellId == 451395 then
		timerCorruptCD:Start(16.4, args.sourceGUID)
	elseif spellId == 451241 then
		timerShadowflameSlashCD:Start(nil, args.sourceGUID)
	end
end

function mod:SPELL_INTERRUPT(args)
	if not self.Options.Enabled then return end
	if type(args.extraSpellId) ~= "number" then return end
	if args.extraSpellId == 451871 then
		timerMassTremorCD:Start(20, args.destGUID)
	--elseif args.extraSpellId == 76711 then
	--	timerSearMindCD:Start(18.9, args.destGUID)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 451613 then
		if args:IsPlayer() then
			warnTwilightFlames:Show()
			warnTwilightFlames:Play("runout")
			yellTwilightFlames:Yell()
			yellTwilightFlamesFades:Countdown(spellId)
		end
	elseif spellId == 451614 and args:IsPlayer() and self:AntiSpam(3, 8) then
		warnGTFO:Show(args.spellName)
		warnGTFO:Play("watchfeet")
	elseif spellId == 451379 and self:AntiSpam(3, 3) then
		warnRecklessTacticDispel:Show(args.destName)
		warnRecklessTacticDispel:Play("enrage")
	elseif spellId == 451224 and args:IsDestTypePlayer() then
		if self:CheckDispelFilter("curse") then
			warnEnvelopingShadowflame:Show(args.destName)
			warnEnvelopingShadowflame:Play("helpdispel")
		end
	elseif spellId == 451394 then
		warnMindPiercer:CombinedShow(0.3, args.destName)
	elseif spellId == 451395 and args:IsPlayer() then
		warnCorrupt:Show()
		warnCorrupt:Play("defensive")
	end
end
--mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	if not self.Options.Enabled then return end
	local spellId = args.spellId
	if spellId == 451613 then
		if args:IsPlayer() then
			yellTwilightFlamesFades:Cancel()
		end
	end
end

function mod:UNIT_DIED(args)
	if not self.Options.Enabled then return end
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 224219 then--Twilight Earthcaller
		timerMassTremorCD:Stop(args.destGUID)
	elseif cid == 224152 then--Twilight Brute
		timerObsidianStompCD:Stop(args.destGUID)
	elseif cid == 224609 then--Twilight Destroyer
		timerTwilightFlamesCD:Stop(args.destGUID)
		timerUmbralWindCD:Stop(args.destGUID)
	elseif cid == 224221 then--Twilight Overseer
		timerRecklessTacticCD:Stop(args.destGUID)
		timerRiveCD:Stop(args.destGUID)
	elseif cid == 224249 then--Twilight LavaBender
		timerShadowlavaBlastCD:Stop(args.destGUID)
		timerDarkEruptionCD:Stop(args.destGUID)
		--timerAscensionCD:Stop(args.destGUID)
	elseif cid == 224240 then--Twilight Flamerender (Formerly decapitator)
		timerBlazingShadowflameCD:Stop(args.destGUID)
		timerShadowflameSlashCD:Stop(args.destGUID)
	--	timerDecapitateCD:Stop(args.destGUID)
	elseif cid == 224271 then--Twilight Warlock
		timerEnvelopingShadowflameCD:Stop(args.destGUID)
	elseif cid == 39392 then--Faceless Corruptor
		timerMindPiercerCD:Stop(args.destGUID)
		timerCorruptCD:Stop(args.destGUID)
	elseif cid == 40166 then--Molten Giant
		timerMoltenWakeCD:Stop(args.destGUID)
		timerLavaFistCD:Stop(args.destGUID)
	--elseif cid == 40167 then--Twilight Beguiler
	--	timerSearMindCD:Stop(args.destGUID)
	end
end

--All timers subject to a ~0.5 second clipping due to ScanEngagedUnits
function mod:StartEngageTimers(guid, cid, delay)
	if cid == 224219 then--Twilight Earthcaller
		timerMassTremorCD:Start(8.6-delay, guid)--8.6-13?
	elseif cid == 224152 then--Twilight Brute
		timerObsidianStompCD:Start(10-delay, guid)--hard to verify with so much noise from non combat enemies cluttering log
	elseif cid == 224609 then--Twilight Destroyer
		timerTwilightFlamesCD:Start(2.7-delay, guid)--2.7--6
		timerUmbralWindCD:Start(10.4-delay, guid)--10.4+ (may be shorter for first drake only depending on how accurately DBM detects combat with one that flies in
	elseif cid == 224221 then--Twilight Overseer
		timerRiveCD:Start(4.3-delay, guid)
		timerRecklessTacticCD:Start(5-delay, guid)--Larger CD window
	elseif cid == 224249 then--Twilight LavaBender
		timerShadowlavaBlastCD:Start(4.5-delay, guid)
		timerDarkEruptionCD:Start(9.3-delay, guid)
		--timerAscensionCD:Start(20, guid)
	elseif cid == 224240 then--Twilight Flamerender (Formerly decapitator)
		timerShadowflameSlashCD:Start(3-delay, guid)
		timerBlazingShadowflameCD:Start(8.1-delay, guid)
		--timerDecapitateCD:Start(18.1-delay, guid)--Not able to find a single cast on August 11
	elseif cid == 224271 then--Twilight Warlock
		timerEnvelopingShadowflameCD:Start(6.7-delay, guid)
	elseif cid == 39392 then--Faceless Corruptor
		timerMindPiercerCD:Start(4.3-delay, guid)
		timerCorruptCD:Start(8.3-delay, guid)
	elseif cid == 40166 then--Molten Giant
		timerMoltenWakeCD:Start(5.2-delay, guid)--Needs much more review
		timerLavaFistCD:Start(8-delay, guid)--Needs much more review
	--elseif cid == 40167 then--Twilight Beguiler
	--	timerSearMindCD:Start(18.9-delay, guid)
	end
end

--Abort timers when all players out of combat, so NP timers clear on a wipe
--Caveat, it won't call stop with GUIDs, so while it might terminate bar objects, it may leave lingering nameplate icons
function mod:LeavingZoneCombat()
	self:Stop(true)
end
