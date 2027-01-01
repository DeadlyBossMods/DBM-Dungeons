local mod	= DBM:NewMod(2096, "DBM-Party-BfA", 9, 1002)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(127503)
mod:SetEncounterID(2104)
mod:SetUsedIcons(1)
mod:SetZone(1771)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 256038 256105",
	"SPELL_AURA_REMOVED 256038",
	"SPELL_CAST_START 256083 256198 256199 263345",
	"SPELL_CAST_SUCCESS 256038 256101"
)

--Regular Warnings
local warnAZBlast					= mod:Warning({type = "spell", spellId = 256199, color = 1, legacyOption = "announce256199spell"})
local warnAZIncendiary				= mod:Warning({type = "spell", spellId = 256198, color = 1, legacyOption = "announce256198spell"})
local warnDeadeye					= mod:Warning({type = "target", spellId = 256038, color = 3, noFilter = true, legacyOption = "announce256038target"})
local warnExplosiveBurst			= mod:Warning({type = "target", spellId = 256105, color = 1, legacyOption = "announce256105target"})

--Special Warnings
local warnCrossIgnition			= mod:Warning({type = "spell", spellId = 256083, color = 2, special = true, voiceVersion = 2, voice = "aesoon", legacyOption = "SpecWarn256083spell"})--If the lines have better visuals later maybe i'll say farfromline/dodge, but for now, treating as unavoidable aoe
local warnDeadeyeDefensive				= mod:Warning({type = "defensive", spellId = 256038, color = 1, special = true, voiceVersion = 2, voice = "targetyou", legacyOption = "SpecWarn256038defensive"})
local yellDeadeye					= mod:NewYell(256038)
local warnExplosiveBurstMoveAway		= mod:Warning({type = "moveaway", spellId = 256105, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn256105moveaway"})
local yellExplosiveBurst			= mod:NewYell(256105)
local warnMassiveBlast			= mod:Warning({type = "dodge", spellId = 263345, color = 2, special = true, voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn263345dodge"})

local timerARBlastCD				= mod:NewCDTimer(44.8, 256199, nil, nil, nil, 3)
local timerARICD					= mod:NewCDTimer(44.8, 256198, nil, nil, nil, 3)
local timerCrossIgnitionCD			= mod:NewCDTimer(44.8, 256083, nil, nil, nil, 2)
local timerDeadeyeCD				= mod:NewCDTimer(23, 256038, nil, nil, nil, 3)
local timerExplosiveBurstCD			= mod:NewCDTimer(44.8, 256105, nil, nil, nil, 3)
local timerMassiveBlastCD			= mod:NewCDTimer(21.8, 263345, nil, nil, nil, 3)

mod:AddSetIconOption("SetIconOnDeadeye", 256038, true, 0, {1})
mod:AddInfoFrameOption(256038)

mod.vb.crossCount = 0
mod.vb.burstCount = 0

function mod:OnCombatStart(delay)
	self.vb.crossCount = 0
	self.vb.burstCount = 0
	timerARICD:Start(5.1-delay)
	timerExplosiveBurstCD:Start(11.5-delay)
	timerCrossIgnitionCD:Start(16-delay)
	timerMassiveBlastCD:Start(17-delay)
	timerDeadeyeCD:Start(23.1-delay)
	if self.Options.InfoFrame then
		DBM.InfoFrame:SetHeader(DBM:GetSpellName(256044))
		DBM.InfoFrame:Show(5, "reverseplayerbaddebuffbyspellid", 256044)--Must match spellID to filter other debuffs out
	end
end

function mod:OnCombatEnd()
	if self.Options.InfoFrame then
		DBM.InfoFrame:Hide()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 256038 then--Targetting deadeye
		if args:IsPlayer() then
			warnDeadeyeDefensive:Show()
			warnDeadeyeDefensive:Play("targetyou")
			yellDeadeye:Yell()
		else
			warnDeadeye:Show(args.destName)
		end
		if self.Options.SetIconOnDeadeye then
			self:SetIcon(args.destName, 1)
		end
	elseif spellId == 256105 then
		warnExplosiveBurst:CombinedShow(0.3, args.destName)
		if args:IsPlayer() then
			warnExplosiveBurstMoveAway:Show()
			warnExplosiveBurstMoveAway:Play("runout")
			yellExplosiveBurst:Yell()
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	local spellId = args.spellId
	if spellId == 256038 and self.Options.SetIconOnDeadeye then
		self:SetIcon(args.destName, 0)
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 256083 then
		self.vb.crossCount = self.vb.crossCount + 1
		warnCrossIgnition:Show()
		warnCrossIgnition:Play("aesoon")
		--16.0, 27.5, 17.0, 27.9
		if self.vb.crossCount % 2 == 0 then
			timerCrossIgnitionCD:Start(17)--20?
		else
			timerCrossIgnitionCD:Start(27.5)
		end
	elseif spellId == 256198 then
		warnAZIncendiary:Show()
		--Blast next
		timerARBlastCD:Start(22.2)
	elseif spellId == 256199 then
		warnAZBlast:Show()
		--Incendiary next
		timerARICD:Start(22.2)
	elseif spellId == 263345 then
		warnMassiveBlast:Show()
		warnMassiveBlast:Play("shockwave")--Shockwave, but from cannon not boss
		timerMassiveBlastCD:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 256038 then
		timerDeadeyeCD:Start()
	elseif spellId == 256101 then
		self.vb.burstCount = self.vb.burstCount + 1
		--12.9, 15.8, 7.3, 25.5 /// 12.6, 15.8, 7.3, 15.0, 7.3, 15.8, 7.3
		--12.1, 15.8, 7.3, 25.5
		if self.vb.burstCount % 2 == 0 then
			timerExplosiveBurstCD:Start(7.3)
		else
			timerExplosiveBurstCD:Start(15)
		end
	end
end
