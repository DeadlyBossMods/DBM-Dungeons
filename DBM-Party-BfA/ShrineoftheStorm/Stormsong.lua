local mod	= DBM:NewMod(2155, "DBM-Party-BfA", 4, 1036)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(134060)
mod:SetEncounterID(2132)
mod:SetZone(1864)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 268896 269131",
	"SPELL_CAST_START 268347 269097",
	"SPELL_CAST_SUCCESS 268896 269131"
)

mod:RegisterEvents(
	"CHAT_MSG_MONSTER_SAY"
)

local warnVoidBolt				= mod:Warning({type = "interruptcount", spellId = 268347, color = 1, special = true, optionDefault = "HasInterrupt", voiceVersion = 2, voice = "kick2r", legacyOption = "SpecWarn268347interruptcount"})
local warnMindRend				= mod:Warning({type = "dispel", spellId = 268896, color = 1, special = true, optionDefault = "RemoveMagic", optionVersion = 2, voiceVersion = 2, voice = "helpdispel", legacyOption = "SpecWarn268896dispel2"})
local warnWakentheVoid			= mod:Warning({type = "dodge", spellId = 269097, color = 2, special = true, voiceVersion = 2, voice = "watchorb", legacyOption = "SpecWarn269097dodge"})
local warnAncientMindbender		= mod:Warning({type = "switch", spellId = 269131, color = 1, special = true, voiceVersion = 2, voice = "findmc", legacyOption = "SpecWarn269131switch"})
local warnAncientMindbenderYou	= mod:Warning({type = "moveto", spellId = 269131, color = 1, special = true, voiceVersion = 2, voice = "takedamage", legacyOption = "SpecWarn269131moveto"})
local yellAncientMindbender			= mod:NewYell(269131)

local timerRP						= mod:NewRPTimer(68)
local timerVoidBoltCD				= mod:NewCDTimer(7.3, 268347, nil, "HasInterrupt", nil, 4, nil, DBM_COMMON_L.INTERRUPT_ICON)
local timerMindRendCD				= mod:NewCDTimer(10.5, 268896, nil, nil, nil, 3, nil, DBM_COMMON_L.HEALER_ICON..DBM_COMMON_L.MAGIC_ICON)
--local timerWakentheVoidCD			= mod:NewCDTimer(52.3, 269097, nil, nil, nil, 3)--IFFY, could be health based
local timerAncientMindbenderCD		= mod:NewCDTimer(42.5, 269131, nil, nil, nil, 3, nil, DBM_COMMON_L.DAMAGE_ICON)--Health based?

mod.vb.interruptCount = 0

function mod:OnCombatStart(delay)
	self.vb.interruptCount = 0
	timerMindRendCD:Start(16-delay)
	--timerWakentheVoidCD:Start(13.1-delay)
	timerAncientMindbenderCD:Start(18.3-delay)--SUCCESS
end

function mod:SPELL_AURA_APPLIED(args)
	local spellId = args.spellId
	if spellId == 268896 and self:CheckDispelFilter("magic") then
		warnMindRend:Show(args.destName)
		warnMindRend:Play("helpdispel")
	elseif spellId == 269131 then
		if args:IsPlayer() then
			warnAncientMindbenderYou:Show(DBM_COMMON_L.ORB)
			warnAncientMindbenderYou:Play("takedamage")
			yellAncientMindbender:Yell()
		else
			warnAncientMindbender:Show()
			warnAncientMindbender:Play("findmc")
		end
	end
end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 269097 then
		warnWakentheVoid:Show()
		warnWakentheVoid:Play("watchorb")
		--timerWakentheVoidCD:Start()
	elseif spellId == 268347 then
		timerVoidBoltCD:Start()
		if self.vb.interruptCount == 2 then self.vb.interruptCount = 0 end
		self.vb.interruptCount = self.vb.interruptCount + 1
		local kickCount = self.vb.interruptCount
		warnVoidBolt:Show(args.sourceName, kickCount)
		if kickCount == 1 then
			warnVoidBolt:Play("kick1r")
		elseif kickCount == 2 then
			warnVoidBolt:Play("kick2r")
		end
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	local spellId = args.spellId
	if spellId == 268896 then
		timerMindRendCD:Start()
	elseif spellId == 269131 then
		timerAncientMindbenderCD:Start()
	end
end

function mod:CHAT_MSG_MONSTER_SAY(msg)
	--"<5.12 02:26:06> [CHAT_MSG_MONSTER_SAY] It would seem you have guests, Lord Stormsong.#Queen Azshara###Omegal##0#0##0#979#nil#0#false#false#false#false", -- [11]
	--"<34.74 02:26:36> [ENCOUNTER_START] ENCOUNTER_START#2132#Lord Stormsong#1#5", -- [20]
	if (msg == L.openingRP or msg:find(L.openingRP)) and self:LatencyCheck() then
		self:SendSync("openingRP")
	end
end

function mod:OnSync(msg)
	if msg == "openingRP" and self:AntiSpam(10, 6) then
		timerRP:Start(24.6)
	end
end
