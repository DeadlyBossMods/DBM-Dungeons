local mod	= DBM:NewMod("d288", "DBM-WorldEvents", 1)
local L		= mod:GetLocalizedStrings()

mod:SetRevision("@file-date-integer@")
if DBM:IsRetail() then
	mod:EnableGenericTrash()
end
mod:SetZone(33)
mod:SetCreatureID(36272, 36296, 36565)
mod:SetEncounterID(2879)
mod:SetModelID(16176)

mod:SetReCombatTime(10)
mod:RegisterCombat("combat")

mod:RegisterSafeEvents(
	"CHAT_MSG_MONSTER_SAY",
	"GOSSIP_SHOW"
)

local timerHummel				= mod:NewTimer(10.5, "HummelActive", "132349", nil, false, "TrioActiveTimer")
local timerBaxter				= mod:NewTimer(16, "BaxterActive", "132349", nil, false, "TrioActiveTimer")
local timerFrye					= mod:NewTimer(25, "FryeActive", "132349", nil, false, "TrioActiveTimer")
mod:AddBoolOption("TrioActiveTimer", true, "timer", nil, 1)
mod:AddGossipOption(true, "Encounter")

function mod:GOSSIP_SHOW()
	if self.Options.AutoGossipEncounter then
		self:SelectMatchingGossip(true, 37537)
	end
end

function mod:CHAT_MSG_MONSTER_SAY(msg)
	if self:issecretvalue(msg) then return end
	if msg == L.SayCombatStart or msg:find(L.SayCombatStart) then
		self:SendSync("TrioPulled")
	end
end

function mod:OnSync(msg)
	if msg == "TrioPulled" then
		if self.Options.TrioActiveTimer then
			timerHummel:Start()
			timerBaxter:Start()
			timerFrye:Start()
		end
	end
end

if DBM:IsRestricted() then return end

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 68821",
	"SPELL_PERIODIC_DAMAGE 68927 68934",
	"SPELL_PERIODIC_MISSED 68927 68934"
)

--Regular Warnings
local warnChainReaction			= mod:Warning({type = "cast", spellId = 68821, color = 2, optionDefault = "Melee", optionVersion = 2, legacyOption = "announce68821cast2"})

--Special Warnings
local warnGTFO				= mod:Warning({type = "gtfo", spellId = 68927, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn68927gtfo"})

function mod:SPELL_CAST_START(args)
	if args.spellId == 68821 and self:AntiSpam(3, 1) then
		warnChainReaction:Show()
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId, spellName)
	if (spellId == 68927 or spellId == 68934) and destGUID == UnitGUID("player") and self:AntiSpam(3, 2) then
		warnGTFO:Show(spellName)
		warnGTFO:Play("watchfeet")
	end
end
mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE
