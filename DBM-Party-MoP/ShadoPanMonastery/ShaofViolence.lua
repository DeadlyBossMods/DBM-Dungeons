local mod	= DBM:NewMod(685, "DBM-Party-MoP", 3, 312)
local L		= mod:GetLocalizedStrings()

if DBM:IsRetail() then
	mod.statTypes = "normal,heroic,challenge,timewalker"
end

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(56719)
mod:SetEncounterID(1305)

mod:RegisterCombat("combat")
mod:RegisterKill("yell", L.Kill)

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 38166",
	"SPELL_CAST_START 106877",
	"SPELL_CAST_SUCCESS 106872"
)

--Regular Warnings
local warnDisorientingSmash		= mod:Warning({type = "target", spellId = 106872, color = 1, legacyOption = "announce106872target"})
local warnShaSpike				= mod:Warning({type = "target", spellId = 106877, color = 2, legacyOption = "announce106877target"})
local warnEnrage				= mod:Warning({type = "spell", spellId = 38166, color = 3, legacyOption = "announce38166spell"})

--Special Warnings
local warnShaSpikeMoveAway			= mod:Warning({type = "moveaway", spellId = 106877, color = 1, special = true, voiceVersion = 2, voice = "runout", legacyOption = "SpecWarn106877moveaway"})

local timerDisorientingSmashCD	= mod:NewCDTimer(13, 106872, nil, nil, nil, 5, nil, DBM_COMMON_L.MAGIC_ICON..DBM_COMMON_L.HEALER_ICON)
local timerShaSpikeCD			= mod:NewNextTimer(8.5, 106877, nil, nil, nil, 3)

function mod:ShaSpikeTarget(targetname, uId)
	if not targetname then return end
	if targetname == UnitName("player") then
		warnShaSpikeMoveAway:Show()
		warnShaSpikeMoveAway:Play("runout")
	else
		warnShaSpike:Show(targetname)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == 38166 then
		warnEnrage:Show()
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == 106877 then
		self:BossTargetScanner(56719, "ShaSpikeTarget", 0.02, 20)
		timerShaSpikeCD:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == 106872 then
		warnDisorientingSmash:Show(args.destName)
		timerDisorientingSmashCD:Start()
	end
end
