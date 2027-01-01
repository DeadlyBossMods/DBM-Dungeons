local mod	= DBM:NewMod(1838, "DBM-Party-Legion", 11, 860)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "heroic,mythic,challenge"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(114790)
mod:SetEncounterID(2017)
mod:SetUsedIcons(1, 2, 3)
--mod:SetHotfixNoticeRev(14922)
--mod.respawnTime = 30

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 229151 229083",
	"SPELL_CAST_SUCCESS 229610 230084",
	"SPELL_AURA_APPLIED 229159 229241",
	"SPELL_AURA_REMOVED 229159",
--	"SPELL_PERIODIC_DAMAGE",
--	"SPELL_PERIODIC_MISSED",
	"UNIT_SPELLCAST_SUCCEEDED boss1"
)

--TODO: Burning Blast Interrupt helper. Figure out CD, then what to do with it
--TODO: figure out what to do with Felguard Sentry (115730)
DBM:RegisterAltSpellName(229242, 219084)--Fel Beam -> Beam
DBM:RegisterAltSpellName(229284, 229287)--Bombardment -> Bombardment
--ALL
local warnChaoticShadows			= mod:Warning({type = "target", spellId = 229159, color = 2, legacyOption = "announce229159target"})
local warnFelBeam					= mod:Warning({type = "target", spellId = 229242, color = 3, legacyOption = "announce229242target"})
local warnDisintegrate				= mod:Warning({type = "spell", spellId = 229151, color = 3, legacyOption = "announce229151spell"})--Switch to special warning if target scanning works
local warnPhase2					= mod:Warning({type = "stage", spellId = 2, color = 1, legacyOption = "announce2stage"})
local warnPhase3					= mod:Warning({type = "stage", spellId = 3, color = 1, legacyOption = "announce3stage"})

--ALL
local warnChaoticShadowsYou		= mod:Warning({type = "you", spellId = 229159, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn229159you"})
local yellChaoticShadows			= mod:NewShortPosYell(229159)
local warnBurningBlast			= mod:Warning({type = "interruptcount", spellId = 229083, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kick2r", legacyOption = "SpecWarn229083interruptcount"})
--Phase 1
local warnFelBeamRun				= mod:Warning({type = "run", spellId = 229242, color = 4, special = true, optionVersion = 2, voiceVersion = 2, voice = "justrun", legacyOption = "SpecWarn229242run2"})
local yellFelBeam					= mod:NewYell(229242)

--ALL
local timerChaoticShadowsCD			= mod:NewCDTimer(30, 229159, nil, nil, nil, 3)
local timerDisintegrateCD			= mod:NewCDTimer(10.8, 229151, nil, nil, nil, 3)
--Phase 1
local timerFelBeamCD				= mod:NewCDTimer(40, 229242, nil, nil, nil, 3)
local timerBombardmentCD			= mod:NewCDTimer(25, 229284, nil, nil, nil, 3)

--local berserkTimer					= mod:NewBerserkTimer(300)

mod:AddSetIconOption("SetIconOnShadows", 229159, true, 0, {1, 2, 3})
--mod:AddInfoFrameOption(198108, false)

mod.vb.kickCount = 0
local chaoticShadowsTargets = {}
--local laserWarned = false--What was this for? need to finish this mod one day

local function breakShadows(self)
	warnChaoticShadows:Show(table.concat(chaoticShadowsTargets, "<, >"))
	table.wipe(chaoticShadowsTargets)
end

function mod:OnCombatStart(delay)
	self:SetStage(1)
	self.vb.kickCount = 0
	--laserWarned = false
	table.wipe(chaoticShadowsTargets)
	--These timers seem to vary about 1-2 sec
	timerFelBeamCD:Start(5.2-delay)
	timerDisintegrateCD:Start(10.8-delay)
	timerChaoticShadowsCD:Start(15.5-delay)
	timerBombardmentCD:Start(25.5-delay)
end


function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 229151 then
		warnDisintegrate:Show()
		timerDisintegrateCD:Show()
	elseif spellId == 229083 then--Burning Blast
		if self.vb.kickCount == 2 then self.vb.kickCount = 0 end
		self.vb.kickCount = self.vb.kickCount + 1
		local kickCount = self.vb.kickCount
		warnBurningBlast:Show(args.sourceName, kickCount)
		if kickCount == 1 then
			warnBurningBlast:Play("kick1r")
		elseif kickCount == 2 then
			warnBurningBlast:Play("kick2r")
		end
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 229610 then--Demonic Portal (both times or just once?)
		self:SetStage(0)
		self.vb.kickCount = 0
		--Cancel stuff
		timerDisintegrateCD:Stop()
		timerChaoticShadowsCD:Stop()
		timerBombardmentCD:Stop()
		if self:GetStage(2) then
			warnPhase2:Show()
			timerFelBeamCD:Stop()
			--Variable based on how long it takesto engage boss
			--timerDisintegrateCD:Start(15)--Cast when boss engaged
			timerBombardmentCD:Start(41)
			timerChaoticShadowsCD:Start(45)
		elseif self:GetStage(3) then
			warnPhase3:Show()
			--Variable based on how long it takesto engage boss
			timerChaoticShadowsCD:Start(41)
		end
	elseif spellId == 230084 then--Stabilize Rift
		DBM:Debug("THE RIFT")--Why is this here?
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 229159 then
		if not tContains(chaoticShadowsTargets, args.destName) then
			chaoticShadowsTargets[#chaoticShadowsTargets+1] = args.destName
		end
		local count = #chaoticShadowsTargets
		self:Unschedule(breakShadows)
		--TODO, when phase detection is working, Improve this
		if count == 3 then
			breakShadows(self)
		else
			self:Schedule(1, breakShadows, self)
		end
		if args:IsPlayer() then
			warnChaoticShadowsYou:Show()
			warnChaoticShadowsYou:Play("runout")
			yellChaoticShadows:Yell(count, args.spellName, count)
		end
		if self.Options.SetIconOnShadows then
			self:SetIcon(args.destName, count)
		end
	elseif spellId == 229241 then
		timerFelBeamCD:Start()
		if args:IsPlayer() then
			warnFelBeamRun:Show()
			warnFelBeamRun:Play("justrun")
			warnFelBeamRun:ScheduleVoice(1, "keepmove")
		else
			warnFelBeam:Show(args.destName)
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 229159 then
		if self.Options.SetIconOnShadows then
			self:SetIcon(args.destName, 0)
		end
	end
end

function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 229284 then--Bombardment (more reliable than auras, which can be fickle and apply/remove multiple times
		timerBombardmentCD:Start()
	end
end

