local mod	= DBM:NewMod(2360, "DBM-Party-BfA", 11, 1178)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(153755, 150712)
mod:SetEncounterID(2312)
mod:SetBossHPInfoToHighest()
mod:SetZone(2097)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 298669 302682 298897 298940 298651 298571 298946 299164",--298898
	"UNIT_DIED"
)

--Still unsure how timer behavior, there may be a shared special timer but what special that gets used is random.
--Trixie "The Tech" Tazer
--[[
(ability.id = 298669 or ability.id = 302682 or ability.id = 298897 or ability.id = 298940 or ability.id = 298946 or ability.id = 298651 or ability.id = 299164 or ability.id = 298571 or ability.id = 298898) and type = "begincast"
--]]
--Trixie
mod:AddTimerLine(DBM:EJ_GetSectionInfo(20200))
--Regular Warnings
local warnMegaTaze					= mod:Warning({type = "target", spellId = 302682, color = 2, noFilter = true, legacyOption = "announce302682target"})
local warnJumpStart					= mod:Warning({type = "spell", spellId = 298897, color = 2, legacyOption = "announce298897spell"})

--Special Warnings
local warnTaze					= mod:Warning({type = "interrupt", spellId = 298669, color = 1, special = true, optionDefault = false, optionVersion = 2, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn298669interrupt2"})
local warnMegaTazeMoveTo				= mod:Warning({type = "moveto", spellId = 302682, color = 3, special = true, voiceVersion = 2, voice = "findshelter", legacyOption = "SpecWarn302682moveto"})
local yellMegaTaze					= mod:NewYell(302682)

local timerMegaTazeCD				= mod:NewCDCountTimer(40.1, 302682, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)
--Naeno Megacrash
mod:AddTimerLine(DBM:EJ_GetSectionInfo(20203))
--Regular Warnings
local warnRoadkill					= mod:Warning({type = "count", spellId = 298946, color = 2, legacyOption = "announce298946count"})
local warnBurnout					= mod:Warning({type = "spell", spellId = 298571, color = 2, legacyOption = "announce298571spell"})

--Special Warnings
local warnBoltBuster			= mod:Warning({type = "dodgecount", spellId = 298940, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn298940dodgecount"})
local warnPedaltotheMetal		= mod:Warning({type = "dodgecount", spellId = 298651, color = 2, special = true, voiceVersion = 2, voice = "chargemove", legacyOption = "SpecWarn298651dodgecount"})

local timerRoadKillCD				= mod:NewCDCountTimer(27, 298946, nil, nil, nil, 3)
local timerBoltBusterCD				= mod:NewCDCountTimer(18.2, 298940, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
--local timerPedaltotheMetalCD		= mod:NewCDCountTimer(60, 298651, nil, nil, nil, 3)

mod.vb.tazeCount = 0
mod.vb.roadkillCount = 0
mod.vb.boltCount = 0
mod.vb.MetalCast = 0

local SmokeBombName = DBM:GetSpellName(298573)

function mod:MegaTazeTarget(targetname)
	if not targetname then return end
	if self:AntiSpam(4, targetname) then--Antispam to lock out redundant later warning from firing if this one succeeds
		if targetname == UnitName("player") then
			warnMegaTazeMoveTo:Show(SmokeBombName)
			warnMegaTazeMoveTo:Play("findshelter")
			yellMegaTaze:Yell()
		else
			warnMegaTaze:Show(targetname)
		end
	end
end

function mod:OnCombatStart(delay)
	self.vb.tazeCount = 0
	self.vb.roadkillCount = 0
	self.vb.boltCount = 0
	self.vb.MetalCast = 0
--	timerPedaltotheMetalCD:Start(4.4, 1)
	timerMegaTazeCD:Start(25.5-delay, 1)
	timerBoltBusterCD:Start(36.4-delay, 1)
	timerRoadKillCD:Start(31.6-delay, 1)
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 298669 then
		if self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnTaze:Show(args.sourceName)
			warnTaze:Play("kickcast")
		end
	elseif spellId == 302682 then
		self.vb.tazeCount = self.vb.tazeCount + 1
		--25.5, 40.1
		timerMegaTazeCD:Start(nil, self.vb.tazeCount+1)
		self:ScheduleMethod(0.2, "BossTargetScanner", args.sourceGUID, "MegaTazeTarget", 0.1, 12, true, nil, nil, nil, true)
	elseif spellId == 298897 then
		warnJumpStart:Show()
	elseif spellId == 298940 then
		self.vb.boltCount = self.vb.boltCount + 1
		warnBoltBuster:Show(self.vb.boltCount)
		warnBoltBuster:Play("shockwave")
		--36.4, 18.2"
		timerBoltBusterCD:Start(nil, self.vb.boltCount+1)
	elseif spellId == 298946 then
		self.vb.roadkillCount = self.vb.roadkillCount + 1
		warnRoadkill:Show(self.vb.roadkillCount)
		--31.6, 27.0, 33.6
		timerRoadKillCD:Start(nil, self.vb.roadkillCount+1)
	elseif spellId == 298651 or spellId == 299164 then
		self.vb.MetalCast = self.vb.MetalCast + 1
		warnPedaltotheMetal:Show(self.vb.MetalCast)
		warnPedaltotheMetal:Play("chargemove")
		--"Pedal to the Metal-298651-npc:153756 = pull:14.8, 60.7", -- [36]
		--"Pedal to the Metal-299164-npc:153756 = pull:4.4, 61.5", -- [37]
--		if self.vb.MetalCast % 2 == 0 then
--			timerPedaltotheMetalCD:Start(50)--51.1, but small sample so 50 used
--		else
--			timerPedaltotheMetalCD:Start(9.6)
--		end
	elseif spellId == 298571 then
		warnBurnout:Show()
	end
end

--https://www.wowhead.com/npc=153756/mechacycle#abilities
function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 153755 then--Naeno
--		timerPedaltotheMetalCD:Stop()
		timerRoadKillCD:Stop()
		timerBoltBusterCD:Stop()
	elseif cid == 150712 then--Trixie
		timerMegaTazeCD:Stop()
	end
end
