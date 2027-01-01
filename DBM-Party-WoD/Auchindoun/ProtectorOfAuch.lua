local mod	= DBM:NewMod(1185, "DBM-Party-WoD", 1, 547)
local L		= mod:GetLocalizedStrings()

mod.statTypes = "normal,heroic,mythic,challenge,timewalker"

mod:SetRevision("@file-date-integer@")
mod:DisableHardcodedOptions()
mod:SetCreatureID(75839)--Soul Construct
mod:SetEncounterID(1686)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 153002 153006 157465",
	"SPELL_DAMAGE 161457",
	"SPELL_MISSED 161457"
)

local warnHolyShield		= mod:Warning({type = "target", spellId = 153002, color = 1, special = true, voiceVersion = 2, voice = "findshield", legacyOption = "SpecWarn153002target"})
local yellHolyShield			= mod:NewYell(153002)
local warnConsecreatedLight	= mod:Warning({type = "spell", spellId = 153006, color = 3, special = true, voiceVersion = 2, voice = "findshelter", legacyOption = "SpecWarn153006spell"})
local warnFate				= mod:Warning({type = "spell", spellId = 157465, color = 2, special = true, voiceVersion = 2, voice = "watchstep", legacyOption = "SpecWarn157465spell"})
local warnSanctifiedGround	= mod:Warning({type = "move", spellId = 161457, color = 1, special = true, voiceVersion = 8, voice = "watchfeet", legacyOption = "SpecWarn161457move"})

local timerHolyShieldCD			= mod:NewNextTimer(47, 153002, nil, nil, nil, 3, nil, nil, nil, 1, 4)
local timerConsecratedLightCD	= mod:NewNextTimer(7, 153006, nil, nil, nil, 2, nil, DBM_COMMON_L.DEADLY_ICON, nil, 2, 4)
local timerConsecratedLight		= mod:NewBuffActiveTimer(8, 153006)
local timerFateCD				= mod:NewCDTimer(37, 157465, nil, nil, nil, 3)--Need more logs to confirm

function mod:ShieldTarget(targetname, uId)
	if not targetname then return end
	warnHolyShield:Show(targetname)
	warnHolyShield:Play("findshield")
	if targetname == UnitName("player") then
		yellHolyShield:Yell()
	end
end

function mod:OnCombatStart(delay)
	timerFateCD:Start(25-delay)
	timerHolyShieldCD:Start(30-delay)
end

function mod:OnCombatEnd()

end

function mod:SPELL_CAST_START(args)
	local spellId = args.spellId
	if spellId == 153002 then
		self:BossTargetScanner(75839, "ShieldTarget", 0.02, 16)
		timerConsecratedLightCD:Start()
		timerHolyShieldCD:Start()
	elseif spellId == 153006 then
		warnConsecreatedLight:Show()
		warnConsecreatedLight:Play("findshelter")
		timerConsecratedLight:Start()
	elseif spellId == 157465 then
		warnFate:Show()
		warnFate:Play("watchstep")
		timerFateCD:Start()
	end
end

function mod:SPELL_DAMAGE(_, _, _, _, destGUID, _, _, _, spellId)
	if spellId == 161457 and destGUID == UnitGUID("player") and self:AntiSpam() then
		warnSanctifiedGround:Show()
		warnSanctifiedGround:Play("watchfeet")
	end
end
mod.SPELL_MISSED = mod.SPELL_DAMAGE
