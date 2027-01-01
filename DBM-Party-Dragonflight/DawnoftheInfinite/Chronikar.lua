local mod	= DBM:NewMod(2521, "DBM-Party-Dragonflight", 9, 1209)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge"--No Follower dungeon

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(198995)
mod:SetEncounterID(2666)
--mod:SetUsedIcons(1, 2, 3)
mod:SetHotfixNoticeRev(20231102000000)
mod:SetMinSyncRevision(20231102000000)
mod.respawnTime = 29
mod.sendMainBossGUID = true

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 413105 413013 401421",
	"SPELL_AURA_APPLIED 413142",
	"SPELL_AURA_REMOVED 413013 413142"
)

--[[
(ability.id = 413105 or ability.id = 413013 or ability.id = 401421) and type = "begincast"
 or type = "dungeonencounterstart" or type = "dungeonencounterend"
 or ability.id = 413142 and type = "applydebuff"
--]]
DBM:RegisterAltSpellName(413142, 47482)--Eon Shatter -> Leap
DBM:RegisterAltSpellName(403486, DBM_COMMON_L.GROUPSOAKS)--Eon Residue -> Group Soaks
DBM:RegisterAltSpellName(401421, DBM_COMMON_L.POOLS)--Sand Stomp -> Pools
--Regular Warnings
local warnEonShatter						= mod:Warning({type = "count", spellId = 413142, color = 2, legacyOption = "announce413142count"})--Second and Third Jump
local warnChronoShear						= mod:Warning({type = "fades", spellId = 413013, color = 0, optionDefault = "Healer|Tank", legacyOption = "announce413013fades"})

--Special Warnings
local warnEonShatterDodgeCount					= mod:Warning({type = "dodgecount", spellId = 413142, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn413142dodgecount"})--Warn on initial casts
local yellEonShatter						= mod:NewYell(413142, 47482)
local yellEonShatterFades					= mod:NewShortFadesYell(413142)
local warnChronoShearDefensive					= mod:Warning({type = "defensive", spellId = 413013, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn413013defensive"})
local warnSandStomp						= mod:Warning({type = "moveawaycount", spellId = 401421, color = 2, special = true, voiceVersion = 2, voice = "scatter", legacyOption = "SpecWarn401421moveawaycount"})
--local warnGTFO							= mod:Warning({type = "gtfo", spellId = 407147, color = 1, special = true, voiceVersion = 8, legacyOption = "SpecWarn407147gtfo"})

local timerEonShatterCD						= mod:NewCDTimer(19.4, 413142, nil, nil, nil, 3, nil, DBM_COMMON_L.DEADLY_ICON)
local timerEonResidue						= mod:NewCastCountTimer("d7.5", 403486, nil, nil, nil, 5, nil, DBM_COMMON_L.MYTHIC_ICON)
local timerChronoShearCD					= mod:NewCDCountTimer(47, 413013, nil, "Tank|Healer", nil, 5, nil, DBM_COMMON_L.TANK_ICON)
local timerSandStompCD						= mod:NewCDCountTimer(19.4, 401421, nil, nil, nil, 3)

mod.vb.shatterCount = 0
mod.vb.shatterSet = 0
mod.vb.shearCount = 0
mod.vb.stompCount = 0

function mod:OnCombatStart(delay)
	self.vb.shatterCount = 0
	self.vb.shatterSet = 0
	self.vb.shearCount = 0
	self.vb.stompCount = 0
	timerSandStompCD:Start(7.4-delay, 1)
	timerEonShatterCD:Start(19.5-delay)
	timerChronoShearCD:Start(43.4, 1)
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 413105 then
		if self:AntiSpam(15, 1) then
			self.vb.shatterSet = self.vb.shatterSet + 1
			self.vb.shatterCount = 0
			timerEonShatterCD:Start(47, self.vb.shatterSet+1)
		end
		self.vb.shatterCount = self.vb.shatterCount + 1
		if self:IsMythic() then
			timerEonResidue:Start(nil, self.vb.shatterCount)
		end
		if self.vb.shatterCount == 1 then
			---@diagnostic disable-next-line: param-type-mismatch
			warnEonShatterDodgeCount:Show(self.vb.shatterSet.." - "..self.vb.shatterCount)
			warnEonShatterDodgeCount:Play("watchstep")
		else--Cast 2
			---@diagnostic disable-next-line: param-type-mismatch
			warnEonShatter:Show(self.vb.shatterSet.." - "..self.vb.shatterCount)
			--if self.vb.shatterCount == 2 then
			--	timerEonShatterCD:Start(42)
			--end
		end
	elseif spellId == 413013 then
		self.vb.shearCount = self.vb.shearCount + 1
		if self:IsTanking("player", "boss1", nil, true) then
			warnChronoShearDefensive:Show()
			warnChronoShearDefensive:Play("defensive")
		end
		timerChronoShearCD:Start(47, self.vb.shearCount+1)
	elseif spellId == 401421 then
		self.vb.stompCount = self.vb.stompCount + 1
		warnSandStomp:Show(self.vb.stompCount)
		warnSandStomp:Play("scatter")
		if self.vb.stompCount % 2 == 0 then
			timerSandStompCD:Start(17, self.vb.stompCount+1)--17-18.6
		else--Eon Shatter causes delay
			timerSandStompCD:Start(29, self.vb.stompCount+1)--29-31.1
		end
	end
end


function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 413142 then
		if args:IsPlayer() then
			yellEonShatter:Yell()
			yellEonShatterFades:Countdown(spellId)
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 413013 then
		warnChronoShear:Show()
	elseif spellId == 413142 then
		if args:IsPlayer() then
			yellEonShatterFades:Cancel()
		end
	end
end

--[[
function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if spellId == 386201 and destGUID == UnitGUID("player") and self:AntiSpam(2, 4) then
		warnGTFO:Show(spellName)
		warnGTFO:Play("watchfeet")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE
--]]
