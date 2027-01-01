local mod	= DBM:NewMod(1837, "DBM-Party-Legion", 11, 860)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "heroic,mythic,challenge"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(114312)
mod:SetEncounterID(1961)
--mod:SetHotfixNoticeRev(14922)
--mod.respawnTime = 30

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 227672 227578 227545 227736 227672",
	"SPELL_CAST_SUCCESS 227872",
	"SPELL_AURA_APPLIED 227832 227616",
--	"SPELL_AURA_REMOVED",
--	"SPELL_PERIODIC_DAMAGE",
--	"SPELL_PERIODIC_MISSED",
	"UNIT_DIED"
)

--TODO, build more upon CC list and make sure it actually works
--Moroes
local warnVanish					= mod:Warning({type = "spell", spellId = 227737, color = 1, legacyOption = "announce227737spell"})
local warnGhastlyPurge				= mod:Warning({type = "spell", spellId = 227872, color = 3, legacyOption = "announce227872spell"})
--Baroness Dorothea Millstipe
local warnManaDrain					= mod:Warning({type = "cast", spellId = 227545, color = 2, legacyOption = "announce227545cast"})
--Lady Lady Catriona Von'Indi
local warnHealingStream				= mod:Warning({type = "cast", spellId = 227578, color = 3, legacyOption = "announce227578cast"})
--Lady Keira Berrybuck
local warnEmpoweredArms				= mod:Warning({type = "target", spellId = 227616, color = 2, legacyOption = "announce227616target"})

--Moroes
local warnCoatCheck				= mod:Warning({type = "defensive", spellId = 227832, color = 1, special = true, voiceVersion = 2, voice = "defensive", legacyOption = "SpecWarn227832defensive"})
local warnCoatCheckHealer		= mod:Warning({type = "dispel", spellId = 227832, color = 1, special = true, optionDefault = "RemoveMagic", optionVersion = 2, voiceVersion = 2, voice = "dispelnow", legacyOption = "SpecWarn227832dispel2"})
--Lord Crispin Ference
local warnWillBreaker			= mod:Warning({type = "spell", spellId = 227672, color = 1, special = true, optionDefault = "Tank", voiceVersion = 2, voice = "shockwave", legacyOption = "SpecWarn227672spell"})

--Moroes
local timerCoatCheckCD				= mod:NewNextTimer(32.7, 227832, nil, "Tank|Healer", nil, 5)
local timerVanishCD					= mod:NewCDTimer(19.3, 227737, nil, nil, nil, 3)
--Lady Lady Catriona Von'Indi
local timerHealingStreamCD			= mod:NewAITimer(40, 227578, nil, nil, nil, 0)--Interruptable via stun?
--Lord Crispin Ference
local timerWillBreakerCD			= mod:NewCDTimer(10.6, 227672, nil, "Tank", nil, 5)

--local berserkTimer					= mod:NewBerserkTimer(300)

mod:AddInfoFrameOption(227909, true)

local updateInfoFrame
do
	local ccList = {
		[1] = DBM:GetSpellName(227909),--Trap included with fight
		[2] = DBM:GetSpellName(6770),--Rogue Sap
		[3] = DBM:GetSpellName(9484),--Priest Shackle
		[4] = DBM:GetSpellName(20066),--Paladin Repentance
		[5] = DBM:GetSpellName(118),--Mage Polymorph
		[6] = DBM:GetSpellName(51514),--Shaman Hex
		[7] = DBM:GetSpellName(3355),--Hunter Freezing Trap
	}
	local lines = {}
	local floor = math.floor
	updateInfoFrame = function()
		table.wipe(lines)
		for i = 1, 5 do
			local uId = "boss"..i
			if UnitExists(uId) then
				for s = 1, #ccList do
					local spellName = ccList[s]
					local _, _, _, _, _, expires = DBM:UnitDebuff(uId, spellName)
					if expires then
						local debuffTime = expires - GetTime()
						lines[UnitName(uId)] = floor(debuffTime)
						break
					end
				end
			end
		end
		return lines
	end
end

function mod:OnCombatStart(delay)
	timerVanishCD:Start(8.2-delay)
	timerCoatCheckCD:Start(33-delay)
	if self.Options.InfoFrame then
		DBM.InfoFrame:SetHeader(DBM:GetSpellName(227909))
		DBM.InfoFrame:Show(5, "function", updateInfoFrame, false, true)
	end
end

function mod:OnCombatEnd()
	if self.Options.InfoFrame then
		DBM.InfoFrame:Hide()
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 227672 then
		warnWillBreaker:Show()
		warnWillBreaker:Play("shockwave")
		timerWillBreakerCD:Start()
	elseif spellId == 227578 then
		warnHealingStream:Show()
		timerHealingStreamCD:Start()
	elseif spellId == 227545 then
		warnManaDrain:Show()
	elseif spellId == 227736 then
		warnVanish:Show()
		timerVanishCD:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 227872 then
		warnGhastlyPurge:Show()
		if self.Options.InfoFrame then
			DBM.InfoFrame:Hide()
		end
	end
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 227832 then
		timerCoatCheckCD:Start()
		if args:IsPlayer() then
			warnCoatCheck:Show()
			warnCoatCheck:Play("defensive")
		else
			warnCoatCheckHealer:Show(args.destName)
			if warnCoatCheckHealer.option and self.Options[warnCoatCheckHealer.option] then
				warnCoatCheckHealer:Play("dispelnow")
			end
		end
	elseif spellId == 227616 then
		warnEmpoweredArms:Show(args.destName)
	end
end

function mod:UNIT_DIED(args)
	local cid = self:GetCIDFromGUID(args.destGUID)
	if cid == 114317 then--lady-catriona-vonindi
		timerHealingStreamCD:Stop()
	--elseif cid == 115440 then--baroness-dorothea-millstipe

	--elseif cid == 115439 then--baron-rafe-dreuger

	--elseif cid == 114319 then--lady-keira-berrybuck

	--elseif cid == 114320 then--lord-robin-daris

	elseif cid == 115441 then--lord-crispin-ference
		timerWillBreakerCD:Stop()
	end
end
