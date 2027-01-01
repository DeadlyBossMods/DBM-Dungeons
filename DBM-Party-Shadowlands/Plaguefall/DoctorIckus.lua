local mod	= DBM:NewMod(2403, "DBM-Party-Shadowlands", 2, 1183)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(164967)
mod:SetEncounterID(2384)
mod:SetZone(2289)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 329110 332617 321406",
	"SPELL_CAST_SUCCESS 329217",
	"SPELL_AURA_APPLIED 322410 319070 329110",
	"SPELL_AURA_APPLIED_DOSE 329110"
--	"SPELL_AURA_REMOVED 331967 328175 322410"
--	"SPELL_PERIODIC_DAMAGE 322356",
--	"SPELL_PERIODIC_MISSED 322356"
--	"UNIT_SPELLCAST_SUCCEEDED boss1"
)

--TODO, maybe warn when oozes spawn after the dispel
--TODO, optimize witchering filt range finder to only be visible of oozes that cast it are up
--TODO, determine if more than tank need to step on the Slithering Oozes and if it deserves a warning or not
--TODO, maybe nameplate icon for https://shadowlands.wowhead.com/spell=320103/metamorphosis Or bar if DBM ever catches up to BW in that regard
--TODO, https://shadowlands.wowhead.com/spell=328662/slime-coated GTFO, get right event
--TODO, https://shadowlands.wowhead.com/spell=321521/congealed-bile infoframe during virulent explosion?
--[[
(ability.id = 329110 or ability.id = 332617 or ability.id = 321406) and type = "begincast"
 or ability.id = 329217 and type = "cast"
--]]
local warnSlimeInjection			= mod:Warning({type = "stack", spellId = 329110, color = 1, optionDefault = "Tank|Healer", legacyOption = "announce329110stack"})
local warnSlimeLunge				= mod:Warning({type = "count", spellId = 329217, color = 2, legacyOption = "announce329217count"})
--Oozes
local warnCorrosiveGunk				= mod:Warning({type = "target", spellId = 319070, color = 2, legacyOption = "announce319070target"})
local warnWitheringFilth			= mod:Warning({type = "target", spellId = 322410, color = 2, optionDefault = "RemoveMagic", optionVersion = 2, noFilter = true, legacyOption = "announce322410target2"})--Not special warning, because it's not as urgent to remove as tank debuff (same dispel type)

--General
local warnSlimeLungeSpell			= mod:Warning({type = "spell", spellId = 329217, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn329217spell"})
local warnSlimeInjectionDispel		= mod:Warning({type = "dispel", spellId = 329110, color = 1, special = true, optionDefault = "RemoveMagic", optionVersion = 3, voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn329110dispel3"})
--local warnSlitheringOoze		= mod:Warning({type = "moveto", spellId = 334579, color = 1, special = true, voiceVersion = 2})
local warnVirulentExplosion		= mod:Warning({type = "spell", spellId = 321406, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn321406spell"})--Change to MoveTo warning for Congealed Bile?
local warnPestilenceSurge		= mod:Warning({type = "switch", spellId = 332617, color = 1, special = true, optionDefault = "Dps", voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn332617switch"})
--local warnGTFO				= mod:Warning({type = "gtfo", spellId = 322356, color = 1, special = true, voiceVersion = 8, legacyOption = "SpecWarn322356gtfo"})
--Ooze
local warnCorrosiveGunkDispel			= mod:Warning({type = "dispel", spellId = 319070, color = 1, special = true, optionDefault = "RemoveDisease", voiceVersion = 2, legacyOption = "SpecWarn319070dispel"})

local timerSlimeLungeCD				= mod:NewCDTimer(37.4, 329217, nil, nil, nil, 3)
local timerSlimeInjectionCD			= mod:NewCDTimer(17, 329110, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)--usually massively delayed by slime lunge
--local timerPestilenceSurgeCD		= mod:NewCDTimer(38.1, 332617, nil, nil, nil, 1, nil, DBM_COMMON_L.DAMAGE_ICON)--Too unreliable, 30-80, sometimes not even cast at all
--local timerVirulentExplosion		= mod:NewCastTimer(30, 321406, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON)--no CD, health based trigger


mod.vb.lungeCount = 0

function mod:OnCombatStart(delay)
	self.vb.lungeCount = 0
	--TODO, fine tune start timers, they are approximations using first MELEE swing of boss since WCL lacked proper start event for encounter
	timerSlimeInjectionCD:Start(9.7-delay)--Too much variation on initial timer, if it acts up again it's being deleted
	timerSlimeLungeCD:Start(33.2-delay)
--	timerPestilenceSurgeCD:Start(40-delay)
--	if self.Options.NPAuraOnRapidInfection or self.Options.NPAuraOnCongealing then
--		DBM:FireEvent("BossMod_EnableHostileNameplates")
--	end
end

function mod:OnCombatEnd()
--	if self.Options.NPAuraOnRapidInfection or self.Options.NPAuraOnCongealing then
--		DBM.Nameplate:Hide(true, nil, nil, nil, true, true)
--	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 329110 then
		timerSlimeInjectionCD:Start()
	elseif spellId == 332617 then
		warnPestilenceSurge:Show()
		warnPestilenceSurge:Play("killmob")
--		timerPestilenceSurgeCD:Start()
	elseif spellId == 321406 then
		warnVirulentExplosion:Show()
		warnVirulentExplosion:Play("aesoon")
--		timerVirulentExplosion:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 329217 then
		self.vb.lungeCount = self.vb.lungeCount + 1
		--Comes in sets of 3, special warn for sequence beginning but general announce lunge 2 and 3
		if self.vb.lungeCount == 1 then
			warnSlimeLungeSpell:Show()
			warnSlimeLungeSpell:Play("watchstep")
			timerSlimeLungeCD:Start(37.6)
		else
			warnSlimeLunge:Show(self.vb.lungeCount)
			if self.vb.lungeCount == 3 then self.vb.lungeCount = 0 end
		end
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 322410 and self:CheckDispelFilter("magic") then
		warnWitheringFilth:CombinedShow(0.3, args.destName)
	elseif spellId == 319070 then
		if (warnCorrosiveGunkDispel.option and self.Options[warnCorrosiveGunkDispel.option]) and self:CheckDispelFilter("disease") then
			warnCorrosiveGunkDispel:Show(args.destName)
			warnCorrosiveGunkDispel:Play(args.destName)
		else
			warnCorrosiveGunk:Show(args.destName)
		end
	elseif spellId == 329110 then
		if warnSlimeInjectionDispel.option and self.Options[warnSlimeInjectionDispel.option] then
			warnSlimeInjectionDispel:Show(args.destName)
			warnSlimeInjectionDispel:Play("helpdispel")
		else
			warnSlimeInjection:Show(args.destName, args.amount or 1)
		end
--	elseif spellId == 331967 then--Rapid Infection Contagion
--		if self.Options.NPAuraOnRapidInfection then
--			DBM.Nameplate:Show(true, args.destGUID, spellId)
--		end
--	elseif spellId == 328175 then--Congealed Contagion
--		if self.Options.NPAuraOnCongealing then
--			DBM.Nameplate:Show(true, args.destGUID, spellId)
--		end
	end
end
mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

--[[
function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 331967 then--Rapid Infection Contagion
--		if self.Options.NPAuraOnRapidInfection then
--			DBM.Nameplate:Hide(true, args.destGUID, spellId)
--		end
	elseif spellId == 328175 then--Congealed Contagion
--		if self.Options.NPAuraOnCongealing then
--			DBM.Nameplate:Hide(true, args.destGUID, spellId)
--		end
--	elseif spellId == 329110 then
--		warnSlitheringOoze:Show()
--		warnSlitheringOoze:Play("")
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if spellId == 322356 and destGUID == UnitGUID("player") and self:AntiSpam(2, 2) then
		warnGTFO:Show(spellName)
		warnGTFO:Play("watchfeet")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE

function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 257453  then

	end
end
--]]
