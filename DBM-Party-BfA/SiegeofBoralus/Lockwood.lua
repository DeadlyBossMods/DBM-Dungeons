local mod	= DBM:NewMod(2173, "DBM-Party-BfA", 5, 1023)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(129208)
mod:SetEncounterID(2109)
mod:SetHotfixNoticeRev(20240807000000)
--mod:SetMinSyncRevision(20211203000000)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 269029 268230 268260 463182",
	"SPELL_CAST_SUCCESS 268963 268752 181089 268230 463182",
	"SPELL_AURA_APPLIED 272421",
	"UNIT_DIED"
--	"UNIT_SPELLCAST_START boss1 boss2 boss3 boss4 boss5",--boss and Adds
--	"UNIT_SPELLCAST_SUCCEEDED boss1 boss2 boss3 boss4 boss5"--boss and Adds
)

--TODO, cannons remaining, who's carrying ordinance, etc
--[[
 (ability.id = 269029 or ability.id = 268230 or ability.id = 268260 or ability.id = 273470 or ability.id = 463182) and type = "begincast"
 or (ability.id = 268963 or ability.id = 181089 or ability.id = 268752) and type = "cast"
 or ability.id = 272421 and type = "applydebuff"
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
--]]
--Regular Warnings
local warnWithdraw					= mod:Warning({type = "count", spellId = 268752, color = 1, legacyOption = "announce268752count"})
local warnCrimsonSwipe				= mod:Warning({type = "spell", spellId = 268230, color = 1, optionDefault = false, optionVersion = 2, legacyOption = "announce268230spell2"})--Can't be avoided by tanks, so opt in, not opt out
local warnUnstableOrdnance			= mod:Warning({type = "spell", spellId = 268995, color = 0, legacyOption = "announce268995spell"})
local warnFieryRicochet				= mod:Warning({type = "count", spellId = 463182, color = 2, legacyOption = "announce463182count"})

--Special Warnings
local warnMassBombardment		= mod:Warning({type = "dodgecount", spellId = 463185, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn463185dodgecount"})
local warnCleartheDeck			= mod:Warning({type = "dodgecount", spellId = 269029, color = 3, special = true, optionDefault = "Tank", voiceVersion = 15, voice = "frontal", legacyOption = "SpecWarn269029dodgecount"})
local warnBroadside				= mod:Warning({type = "dodgecount", spellId = 268260, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn268260dodgecount"})

local timerMassBombardmentCD		= mod:NewCDCountTimer(25, 463185, nil, nil, nil, 3)
local timerRicochetCD				= mod:NewCDCountTimer(17.9, 463182, nil, nil, nil, 3)
--local timerWithdrawCD				= mod:NewCDCountTimer(40, 268752, nil, nil, nil, 6)--Health based now
local timerCleartheDeckCD			= mod:NewCDCountTimer(17.7, 269029, nil, "Tank", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerCrimsonSwipeCD			= mod:NewCDNPTimer(10.6, 268230, nil, nil, nil, 5, nil, DBM_COMMON_L.TANK_ICON)--11.8-12.2 now
local timerBroadsideCD				= mod:NewVarCountTimer("v10.9-14.2", 268260, nil, nil, nil, 3)--10.9-14.2

mod.vb.massBombCount = 0
mod.vb.ricochetCount = 0
mod.vb.withdrawCount = 0
mod.vb.clearDeckCount = 0
mod.vb.broadCount = 0

function mod:OnCombatStart(delay)
	self:SetStage(1)
--	self.vb.bossGone = false
	self.vb.massBombCount = 0
	self.vb.ricochetCount = 0
	self.vb.withdrawCount = 0
	self.vb.clearDeckCount = 0
	self.vb.broadCount = 0
	timerCleartheDeckCD:Start(3.5-delay, 1)
	timerRicochetCD:Start(9.0-delay, 1)--Could be shorter, but most people trigger gutshot on pull
	if self:IsMythic() then
		timerMassBombardmentCD:Start("v1.3-10.1", 1)
	end
--	timerWithdrawCD:Start(13.1-delay, 1)
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 269029 then
		self.vb.clearDeckCount = self.vb.clearDeckCount + 1
		warnCleartheDeck:Show(self.vb.clearDeckCount)
		warnCleartheDeck:Play("frontal")
		timerCleartheDeckCD:Start(nil, self.vb.clearDeckCount+1)
	elseif spellId == 268230 then
		if self:AntiSpam(3, 1) then
			warnCrimsonSwipe:Show()
		end
	elseif spellId == 268260 and args:GetSrcCreatureID() == 136549 then--Broadside
		self.vb.broadCount = self.vb.broadCount + 1
		warnBroadside:Show(self.vb.broadCount)
		warnBroadside:Play("watchstep")
		timerBroadsideCD:Start(nil, self.vb.broadCount+1)--10.9-14.6 in TWW
	elseif spellId == 463182 then
		warnFieryRicochet:Show(self.vb.ricochetCount+1)
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 268963 then--Unstable Ordnance
		warnUnstableOrdnance:Show()
		timerBroadsideCD:Stop()
	elseif spellId == 268230 then
		timerCrimsonSwipeCD:Start(nil, args.sourceGUID)
	elseif spellId == 463182 then
		self.vb.ricochetCount = self.vb.ricochetCount + 1
		timerRicochetCD:Start(16.2, self.vb.ricochetCount+1)--18.2-2
	elseif spellId == 268752 then--Withdraw (boss Leaving)
		self:SetStage(2)
		self.vb.withdrawCount = self.vb.withdrawCount + 1
		warnWithdraw:Show(self.vb.withdrawCount)
		timerCleartheDeckCD:Stop()
		timerRicochetCD:Stop()
		timerMassBombardmentCD:Stop()
		timerBroadsideCD:Start("v10.9-15", self.vb.broadCount+1)--10.9-15 in TWW
	elseif spellId == 181089 then--Encounter Event (boss returning)
		self:SetStage(1)
		timerBroadsideCD:Stop()
		timerCleartheDeckCD:Start(3.3, self.vb.clearDeckCount+1)
		timerRicochetCD:Start(8.4, self.vb.ricochetCount+1)
		if self:IsMythic() then
			timerMassBombardmentCD:Start(25, self.vb.massBombCount+1)
		end
--		timerWithdrawCD:Start(36, self.vb.withdrawCount+1)--Health based in TWW
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 272421 and self:AntiSpam(5, 2) then
		self.vb.massBombCount = self.vb.massBombCount + 1
		warnMassBombardment:Show(self.vb.massBombCount)
		warnMassBombardment:Play("watchstep")
		timerMassBombardmentCD:Start(25, self.vb.massBombCount+1)
	end
end

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 141532 then--Ashvane Deckhand
		timerCrimsonSwipeCD:Stop(args.destGUID)
	end
end

--[[
--Legacy code, in case they do bfa classic for some odd reason
function mod:UNIT_SPELLCAST_SUCCEEDED(_, _, spellId)
	if spellId == 268752 then--Withdraw (boss Leaving)
		self:SetStage(2)
--		self.vb.bossGone = true
		self.vb.withdrawCount = self.vb.withdrawCount + 1
		warnWithdraw:Show(self.vb.withdrawCount)
		timerCleartheDeckCD:Stop()
		timerBroadsideCD:Start(11.3, self.vb.broadCount+1)
	elseif spellId == 268745 and self.vb.bossGone then--Energy Tracker (boss returning)
		self:SetStage(1)
--		self.vb.bossGone = false
		timerBroadsideCD:Stop()
		timerCleartheDeckCD:Start(4.3, self.vb.clearDeckCount+1)--Confirmed in TWW
		timerMassBombardmentCD:Start(nil, self.vb.massBombCount+1)
		timerWithdrawCD:Start(36, self.vb.withdrawCount+1)--NOT yet confirmed in TWW
	end
end
--]]
