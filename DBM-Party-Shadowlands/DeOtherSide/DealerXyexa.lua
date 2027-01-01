local mod	= DBM:NewMod(2398, "DBM-Party-Shadowlands", 7, 1188)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(164450)
mod:SetEncounterID(2400)
mod:SetZone(2291)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 320230",
	"SPELL_CAST_SUCCESS 324090",
	"SPELL_AURA_APPLIED 321948 323687",
	"SPELL_AURA_REMOVED 321948",
--	"SPELL_PERIODIC_DAMAGE",
--	"SPELL_PERIODIC_MISSED",
	"UNIT_SPELLCAST_SUCCEEDED boss1"
)

--TODO, update Blastwave to a special warning?
--TODO, longer logs, and M/M+ logs
--TODO, arcing lightning timer/frequency, and if it needs special warning
--Who needs the combat log anyways, certainly not blizzard.
--[[
(ability.id = 320230) and type = "begincast"
 or (ability.id = 324090 or ability.id = 323687) and type = "cast"
 or ability.id = 321948 and type = "applydebuff"
--]]
DBM:RegisterAltSpellName(320230, 201291)--Explosive Contrivance -> Explosion
DBM:RegisterAltSpellName(321948, 188104)--Localized Explosive Contrivance -> Localized Explosion
--Regular Warnings
local warnDisplacementTrap			= mod:Warning({type = "spell", spellId = 319619, color = 1, legacyOption = "announce319619spell"})
local warnDisplacedBlastwave		= mod:Warning({type = "spell", spellId = 320326, color = 1, legacyOption = "announce320326spell"})
local warnLocalizedExplosive		= mod:Warning({type = "target", spellId = 321948, color = 3, noFilter = true, legacyOption = "announce321948target"})
local warnArcaneLightning			= mod:Warning({type = "target", spellId = 323687, color = 1, noFilter = true, legacyOption = "announce323687target"})

--Special Warnings
local warnExplosiveContrivance	= mod:Warning({type = "moveto", spellId = 320230, color = 3, special = true, voiceVersion = 2, voice = "findshelter", legacyOption = "SpecWarn320230moveto"})--"Explosion" shortname
local warnLocalizedExplosiveMoveTo	= mod:Warning({type = "moveto", spellId = 321948, color = 3, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn321948moveto"})--"Localized Explosion" shortname
local yellLocalizedExplosive		= mod:NewYell(321948)
local yellLocalizedExplosiveFades	= mod:NewShortFadesYell(321948)
local yellArcaneLightning			= mod:NewYell(323687)
--local warnGTFO					= mod:Warning({type = "gtfo", spellId = 257274, color = 1, special = true, voiceVersion = 8, legacyOption = "SpecWarn257274gtfo"})

local timerDisplacementTrapCD		= mod:NewCDTimer(16.1, 319619, nil, nil, nil, 3)--16.1-19.4
local timerDisplacedBlastwaveCD		= mod:NewCDTimer(17, 320326, nil, nil, nil, 3)--17-19.4
local timerExplosiveContrivanceCD	= mod:NewCDTimer(35.1, 320230, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON)
local timerLocalizedExplosiveCD		= mod:NewCDTimer(35.1, 321948, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)
local timerArcaneLightningCD		= mod:NewCDTimer(9, 323687, nil, nil, nil, 3, nil, DBM_COMMON_L.MYTHIC_ICON)--Only cast once, then just bounces every 9 seconds

local trapName = DBM:GetSpellName(319619)

function mod:OnCombatStart(delay)
	timerDisplacementTrapCD:Start(4.5-delay)
	timerDisplacedBlastwaveCD:Start(9.4-delay)
	timerLocalizedExplosiveCD:Start(14.3-delay)
	timerExplosiveContrivanceCD:Start(31.6-delay)
--	if self:IsDifficulty("challenge5") then
	if self:IsMythic() then--TODO, verify
		timerArcaneLightningCD:Start(7.2)
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 320230 then
		warnExplosiveContrivance:Show(trapName)
		warnExplosiveContrivance:Play("findshelter")
		--timerExplosiveContrivanceCD:Start()--Unknown
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 324090 then
		warnDisplacedBlastwave:Show()
		timerDisplacedBlastwaveCD:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 321948 then
		if args:IsPlayer() then
			warnLocalizedExplosiveMoveTo:Show(trapName)
			warnLocalizedExplosiveMoveTo:Play("targetyou")
			yellLocalizedExplosive:Yell()
			yellLocalizedExplosiveFades:Countdown(spellId)
		else
			warnLocalizedExplosive:Show(args.destName)
		end
	elseif spellId == 323687 then
		warnArcaneLightning:Show(args.destName)
		if args:IsPlayer() then
			yellArcaneLightning:Yell()
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 321948 then
		if args:IsPlayer() then
			yellLocalizedExplosiveFades:Cancel()
		end
	end
end

--[[
function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if spellId == 309991 and destGUID == UnitGUID("player") and self:AntiSpam(2, 2) then
		warnGTFO:Show(spellName)
		warnGTFO:Play("watchfeet")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE
--]]

function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 321948 then--Localized Explosive Contrivance (No CLEU except debuff, which can be prevented)
		timerLocalizedExplosiveCD:Start()
	elseif spellId == 319619 then--Displacement Trap (No CLEU)
		warnDisplacementTrap:Show()
		timerDisplacementTrapCD:Start()
	end
end
