if DBM:GetTOC() < 120200 then return end
local mod	= DBM:NewMod("AstalorsAnguish", "DBM-Delves-Midnight", 1)

mod.statTypes = "normal,mythic"
mod.soloChallenge = true

mod:SetRevision("@file-date-integer@")
mod.logsNeeded = true
mod:SetEncounterID(3627, 3683)
--mod:SetCreatureID(0)--Creature ID needed
mod:SetZone(3153)

mod:RegisterCombat("combat")

--TODO, some of mechanics not well explained so pure guess
local specWarnMisery					= mod:NewSpecialWarningDodgeCount(1315394, nil, nil, nil, 2, 2, nil, nil, "watchstep")
local specWarnTorment					= mod:NewSpecialWarningCount(1318626, nil, nil, nil, 2, 2, nil, nil, "helpsoak")--Soak, then dodge, then adds
--local specWarnOverwhelmingAnguish		= mod:NewSpecialWarningCount(1319794, nil, nil, nil, 2, 2, nil, nil, "placeholder")--No idea what it does, so can't alert it yet
local specWarnAnguishSpike				= mod:NewSpecialWarningCount(1329525, nil, nil, nil, 2, 2, nil, nil, "lineapart")

local timerMiseryCD						= mod:NewCDCountTimer(20.5, 1315394, nil, nil, nil, 3)
local timerTormentCD					= mod:NewCDCountTimer(20.5, 1318626, nil, nil, nil, 5)
local timerOverwhelmingAnguishCD 		= mod:NewCDCountTimer(20.5, 1319794, nil, nil, nil, 3)
local timerAnguishSpikeCD 				= mod:NewCDCountTimer(20.5, 1329525, nil, nil, nil, 3)

local badStateDetected = false
local function setFallback(self, dontSetAlerts)
	if not dontSetAlerts then
		specWarnMisery:SetAlert(1214, "watchstep", 2, 2)
		specWarnTorment:SetAlert(1215, "helpsoak", 2, 2)
--		specWarnOverwhelmingAnguish:SetAlert(1216, "placeholder", 2, 2)
		specWarnAnguishSpike:SetAlert(1217, "lineapart", 2, 2)
	end
	local onlyColor = not DBM.Options.HideDBMBars and not badStateDetected
	timerMiseryCD:SetTimeline(1214, onlyColor)
	timerTormentCD:SetTimeline(1215, onlyColor)
	timerOverwhelmingAnguishCD:SetTimeline(1216, onlyColor)
	timerAnguishSpikeCD:SetTimeline(1217, onlyColor)
end

function mod:OnLimitedCombatStart()
	--self:TLCountReset()
	--if DBM.Options.HardcodedTimer and not badStateDetected then
	--	self:IgnoreBlizzardAPI()
	--	self:RegisterShortTermEvents(
	--		"ENCOUNTER_TIMELINE_EVENT_ADDED",
	--		"ENCOUNTER_TIMELINE_EVENT_STATE_CHANGED"
	--	)
	--	setFallback(self, true)
	--else
		setFallback(self)
	--end
	--Not known yet
	--if self:IsMythic() then
	--	self:SetCreatureID(252892)
	--else
	--	self:SetCreatureID(244752)
	--end
end
