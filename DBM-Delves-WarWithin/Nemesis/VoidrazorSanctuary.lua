local mod	= DBM:NewMod("z2951", "DBM-Delves-WarWithin", 1)
--local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,mythic"
mod.soloChallenge = true

mod:SetRevision("@file-date-integer@")
mod:SetCreatureID(244752)--Non hard one placeholder on load. Real one set in OnCombatStart
mod:SetEncounterID(3326, 3325)
mod:SetHotfixNoticeRev(20250908000000)
mod:SetMinSyncRevision(20250908000000)
mod:SetZone(2951)

mod:RegisterCombat("combat")

--Custom Sounds on cast/cooldown expiring
mod:AddCustomAlertSoundOption(1245240, true, 2)--Nexus Daggers
mod:AddCustomAlertSoundOption(1245582, true, 2)--Nether Rift
mod:AddCustomAlertSoundOption(1245203, true, 2)--Dark Massacre
mod:AddCustomAlertSoundOption(1244462, true, 1)--Invoke the Shadows
--Custom timer colors, countdowns, and disables
mod:AddCustomTimerOptions(1245240, nil, 3, 0)
mod:AddCustomTimerOptions(1245582, nil, 2, 0)
mod:AddCustomTimerOptions(1245203, nil, 5, 0)
mod:AddCustomTimerOptions(1244462, nil, 6, 0)

function mod:OnLimitedCombatStart()
	self:EnableAlertOptions(1245240, 521, "farfromline", 2)
	self:EnableAlertOptions(1245582, 522, "pullin", 12)
	self:EnableAlertOptions(1245203, 523, "ghostsoon", 2)
	self:EnableAlertOptions(1244462, 524, "phasechange", 2)

	self:EnableTimelineOptions(1245240, 521)
	self:EnableTimelineOptions(1245582, 522)
	self:EnableTimelineOptions(1245203, 523)
	self:EnableTimelineOptions(1244462, 524)

	if self:IsMythic() then
		self:SetCreatureID(244753)
	else
		self:SetCreatureID(244752)
	end
end

--[[
mod:RegisterEventsInCombat(
	"SPELL_CAST_START 1245203 1244462 1245582 1245240 1244600"
)

local warnInvokeTheShadows				= mod:Warning({type = "count", spellId = 1244462, color = 2, legacyOption = "announce1244462count"})

local warnDarkMassacre				= mod:Warning({type = "count", spellId = 1245203, color = 2, special = true, voiceVersion = 2, voice = "ghostsoon", legacyOption = "SpecWarn1245203count"})
local warnNetherRift				= mod:Warning({type = "count", spellId = 1245582, color = 2, special = true, voiceVersion = 12, voice = "pullin", legacyOption = "SpecWarn1245582count"})
local warnNexusDaggers				= mod:Warning({type = "dodgecount", spellId = 1245240, color = 2, special = true, voiceVersion = 2, voice = "farfromline", legacyOption = "SpecWarn1245240dodgecount"})
local warnShadowEruption			= mod:Warning({type = "spell", spellId = 1244600, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn1244600spell"})

local timerDarkMassacreCD				= mod:NewCDCountTimer(27.9, 1245203, nil, nil, nil, 5)
local timerInvokeTheShadowsCD			= mod:NewCDCountTimer(20.0, 1244462, nil, nil, nil, 1)
local timerNetherRiftCD					= mod:NewCDCountTimer(30.0, 1245582, nil, nil, nil, 2)
local timerNexusDaggersCD				= mod:NewCDCountTimer(30.0, 1245240, nil, nil, nil, 2)

mod.vb.darkMassacreCount = 0
mod.vb.invokeTheShadowsCount = 0
mod.vb.netherRiftCount = 0
mod.vb.daggersCount = 0

--Scheduled checks for skipped casts due to using the healing curio that stuns boss for 5 seconds.
--These checks will run 10 seconds after expected cast, but be unscheduled on cast.
local function checkForSkippedMassacre(self)
	self.vb.darkMassacreCount = self.vb.darkMassacreCount + 1
	local cd = 30
	if self.vb.darkMassacreCount % 2 == 0 then
		cd = 59.9
	end
	timerDarkMassacreCD:Start(cd-10, self.vb.darkMassacreCount+1)
	self:Schedule(cd, checkForSkippedMassacre, self)
end

local function checkForSkippedRift(self)
	self.vb.netherRiftCount = self.vb.netherRiftCount + 1
	local cd = 30
	if self.vb.netherRiftCount % 2 == 0 then
		cd = 59.9
	end
	timerNetherRiftCD:Start(cd-10, self.vb.netherRiftCount+1)
	self:Schedule(cd, checkForSkippedRift, self)
end

local function checkForSkippedDaggers(self)
	self.vb.daggersCount = self.vb.daggersCount + 1
	timerNexusDaggersCD:Start(19.9, self.vb.daggersCount+1)
	self:Schedule(29.9, checkForSkippedDaggers, self)
end

function mod:OnCombatStart(delay)
	if self:IsMythic() then
		self:SetCreatureID(244753)
	else
		self:SetCreatureID(244752)
	end
	self.vb.darkMassacreCount = 0
	self.vb.invokeTheShadowsCount = 0
	self.vb.netherRiftCount = 0
	self.vb.daggersCount = 0
	--Nexus daggers used on pull
	timerNetherRiftCD:Start(5.2-delay)
	self:Schedule(15.2, checkForSkippedRift, self)
	timerDarkMassacreCD:Start(20-delay, 1)
	self:Schedule(30, checkForSkippedMassacre, self)
	timerInvokeTheShadowsCD:Start(64.1-delay, 1)
end

function mod:SPELL_CAST_START(args)
	--"Dark Massacre-1245203-npc:244752-00003DD595 = pull:20.1, 30.0, 60.0, 30.0, 60.1, 30.0, 59.9",
	if args.spellId == 1245203 then
		self.vb.darkMassacreCount = self.vb.darkMassacreCount + 1
		warnDarkMassacre:Show(self.vb.darkMassacreCount)
		warnDarkMassacre:Play("ghostsoon")
		local cd = 30
		if self.vb.darkMassacreCount % 2 == 0 then
			cd = 59.9
		end
		timerDarkMassacreCD:Start(cd, self.vb.darkMassacreCount+1)
		self:Unschedule(checkForSkippedMassacre)
		self:Schedule(10, checkForSkippedMassacre, self)
	--"Invoke the Shadows-1244462-npc:244752-00003DD595 = pull:64.1, 89.9",
	elseif args.spellId == 1244462 then
		self.vb.invokeTheShadowsCount = self.vb.invokeTheShadowsCount + 1
		warnInvokeTheShadows:Show(self.vb.invokeTheShadowsCount)
		timerInvokeTheShadowsCD:Start(89.9, self.vb.invokeTheShadowsCount+1)
	--"Nether Rift-1245582-npc:244752-00003DD595 = pull:5.2, 30.0, 59.9, 30.0, 60.1, 30.0, 59.9",
	elseif args.spellId == 1245582 then
		self.vb.netherRiftCount = self.vb.netherRiftCount + 1
		warnNetherRift:Show(self.vb.netherRiftCount)
		warnNetherRift:Play("pullin")
		local cd = 30
		if self.vb.netherRiftCount % 2 == 0 then
			cd = 59.9
		end
		timerNetherRiftCD:Start(cd, self.vb.netherRiftCount+1)
		self:Unschedule(checkForSkippedRift)
		self:Schedule(10, checkForSkippedRift, self)
	--"Nexus Daggers-1245240-npc:244752-00003DD595 = pull:0.2, 29.9, 30.0, 30.1, 29.9, 30.0, 30.1, 29.9, 60.1, 29.9",
	elseif args.spellId == 1245240 and (args:GetSrcCreatureID() == 244752 or args:GetSrcCreatureID() == 244753) then
		self.vb.daggersCount = self.vb.daggersCount + 1
		warnNexusDaggers:Show(self.vb.daggersCount)
		warnNexusDaggers:Play("farfromline")
		timerNexusDaggersCD:Start(29.9, self.vb.daggersCount+1)
		self:Unschedule(checkForSkippedDaggers)
		self:Schedule(10, checkForSkippedDaggers, self)
	elseif args.spellId == 1244600 and self:AntiSpam(5, 1) then
		warnShadowEruption:Show()
		warnShadowEruption:Play("aesoon")
	end
end
--]]
