local mod	= DBM:NewMod(134, "DBM-Party-Cataclysm", 3, 71)
local L		= mod:GetLocalizedStrings()

if mod:IsRetail() then
	mod.statTypes = "normal,heroic,challenge,timewalker"
	mod.upgradedMPlus = true
else
	mod.statTypes = "normal,heroic"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(40484)
mod:SetEncounterID(1049)
mod:SetHotfixNoticeRev(20240812000000)
--mod:SetMinSyncRevision(20230929000000)
mod:SetZone(670)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 75763 79467 449939 450077 450100",
	"SPELL_AURA_APPLIED 75861 75792 448057",
	"SPELL_AURA_REMOVED 448057",
	"UNIT_SPELLCAST_SUCCEEDED boss1"
)

--[[
(ability.id = 75763 or ability.id = 79467 or ability.id = 449939 or ability.id = 450077 or ability.id = 450100) and type = "begincast"
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
--]]
--Regular Warnings
local warnBinding		= mod:Warning({type = "target", spellId = 75861, color = 2, noFilter = true, legacyOption = "announce75861target"})
local warnFeeble		= mod:Warning({type = "target", spellId = 75792, color = 2, optionDefault = "Tank|Healer", optionVersion = 2, noFilter = true, legacyOption = "announce75792target2"})
local warnUmbralMending	= mod:Warning({type = "spell", spellId = 75763, color = 3, legacyOption = "announce75763spell"})

--Special Warnings
local warnMending	= mod:Warning({type = "interrupt", spellId = 75763, color = 1, special = true, voiceVersion = 2, voice = "kickcast", legacyOption = "SpecWarn75763interrupt"})
local warnGale			= mod:Warning({type = "count", spellId = DBM:IsRetail() and 449939 or 75664, color = 2, special = true, voiceVersion = 2, voice = "findshelter", legacyOption = "SpecWarn"..(DBM:IsRetail() and 449939 or 75664).."count"})
local warnAdds		= mod:Warning({type = "addscount", spellId = 75704, color = 3, special = true, optionDefault = "Dps", voiceVersion = 2, voice = "killmob", legacyOption = "SpecWarn75704addscount"})

local timerFeebleCD		= mod:NewCDCountTimer(26, 75792, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerFeeble		= mod:NewTargetTimer(3, 75792, nil, "Tank|Healer", 2, 5)
local timerGale			= mod:NewCastTimer(5, DBM:IsRetail() and 449939 or 75664, nil, nil, nil, 2)
local timerGaleCD		= mod:NewCDCountTimer(55, DBM:IsRetail() and 449939 or 75664, nil, nil, nil, 2)
local timerAddsCD		= mod:NewCDCountTimer(54.5, 75704, nil, nil, nil, 1)
--Add new stuff to non cata only
local warnAbyssal, warnAbyssalYou, warnVoidSurge, warnCrush, timerVoidSurgeCD, timerCrushCD, yellAbyssal, yellAbyssalFades
if not mod:IsCata() then
	--Regular Warnings
	warnAbyssal 		= mod:Warning({type = "target", spellId = 448057, color = 2, noFilter = true, legacyOption = "announce448057target"})
	--Special Warnings
	warnAbyssalYou		= mod:Warning({type = "you", spellId = 448057, color = 3, special = true, voiceVersion = 2, voice = "scatter", legacyOption = "SpecWarn448057you"})
	warnVoidSurge	= mod:Warning({type = "dodgecount", spellId = 450077, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn450077dodgecount"})
	warnCrush		= mod:Warning({type = "defensive", spellId = 450100, color = 2, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn450100defensive"})
	timerVoidSurgeCD	= mod:NewCDCountTimer(50, 450077, nil, nil, nil, 3)
	timerCrushCD		= mod:NewCDCountTimer(50, 450100, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)
	yellAbyssal			= mod:NewShortYell(448057, nil, nil, nil, "YELL")
	yellAbyssalFades	= mod:NewShortFadesYell(448057)
end

mod.vb.feebleCount = 0--Used for void surge in TWW
mod.vb.galeCount = 0
mod.vb.addsCount = 0
mod.vb.crushCount = 0

function mod:OnCombatStart(delay)
	self.vb.feebleCount = 0
	self.vb.galeCount = 0
	self.vb.addsCount = 0
	self.vb.crushCount = 0
	if self:IsCata() then
		timerFeebleCD:Start(16-delay, 1)
		timerGaleCD:Start(23-delay, 1)
	else
		timerVoidSurgeCD:Start(5-delay, 1)
		timerGaleCD:Start(12-delay, 1)
		timerCrushCD:Start(45-delay, 1)
	end
--	timerAddsCD:Start(95-delay, 1)--First ones don't start until boss reaches % health of some sort?
end

function mod:SPELL_CAST_START(args)
	if args:IsSpellID(75763, 79467) then
		if (warnMending.option and self.Options[warnMending.option]) and self:CheckInterruptFilter(args.sourceGUID, false, true) then
			warnMending:Show(args.sourceName)
			warnMending:Play("kickcast")
		elseif self:AntiSpam(2, 1) then
			warnUmbralMending:Show()
		end
	elseif args.spellId == 449939 then--TWW version
		self.vb.galeCount = self.vb.galeCount + 1
		warnGale:Show(self.vb.galeCount)
		warnGale:Play("findshelter")
		timerGale:Start()
		timerGaleCD:Start(50, self.vb.galeCount+1)
	elseif args.spellId == 450077 then
		self.vb.feebleCount = self.vb.feebleCount + 1
		warnVoidSurge:Show(self.vb.feebleCount)
		warnVoidSurge:Play("watchstep")
		timerVoidSurgeCD:Start(50, self.vb.feebleCount+1)
	elseif args.spellId == 450100 then
		self.vb.crushCount = self.vb.crushCount + 1
		if self:IsTanking("player", "boss1", nil, true) then
			warnCrush:Show()
			warnCrush:Play("defensive")
		end
		timerCrushCD:Start(50, self.vb.crushCount+1)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 75861 then
		warnBinding:CombinedShow(0.3, args.destName)
	elseif spellId == 75792 then
		self.vb.feebleCount = self.vb.feebleCount + 1
		warnFeeble:Show(args.destName)
		timerFeebleCD:Start(nil, self.vb.feebleCount+1)
		if self:IsDifficulty("normal") then
			timerFeeble:Start(args.destName)
		else
			timerFeeble:Start(5, args.destName)
		end
	elseif spellId == 448057 then
		warnAbyssal:CombinedShow(0.3, args.destName)
		if args:IsPlayer() then
			warnAbyssalYou:Show()
			warnAbyssalYou:Play("scatter")
			yellAbyssal:Yell()
			yellAbyssalFades:Countdown(spellId)
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == 448057 and args:IsPlayer() then
		yellAbyssalFades:Cancel()
	end
end

--Sometimes boss fails to cast gale so no SPELL_CAST_START event. This ensures we still detect cast and start timers
--Cataclysm mechanics
function mod:UNIT_SPELLCAST_SUCCEEDED(uId, _, spellId)
	if spellId == 75656 then
		self.vb.galeCount = self.vb.galeCount + 1
		warnGale:Show(self.vb.galeCount)
		warnGale:Play("findshelter")
		timerGale:Start()
		timerGaleCD:Start(55, self.vb.galeCount+1)
	elseif spellId == 75704 then
		self.vb.addsCount = self.vb.addsCount + 1
		warnAdds:Show(self.vb.addsCount)
		warnAdds:Play("killmob")
		timerAddsCD:Start(nil, self.vb.addsCount+1)
	end
end
