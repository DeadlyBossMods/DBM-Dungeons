if GetLocale() ~= "ruRU" then return end

local L

------------
--  Omen  --
------------
L = DBM:GetModLocalization("Omen")

L:SetGeneralLocalization({
	name = "Омен"
})

------------------------------
--  The Crown Chemical Co.  --
------------------------------
L = DBM:GetModLocalization("d288")

L:SetTimerLocalization{
	HummelActive		= "Хаммел вступает в бой",
	BaxterActive		= "Бакстер вступает в бой",
	FryeActive			= "Фрай вступает в бой"
}

L:SetOptionLocalization({
	TrioActiveTimer		= "Таймер до схватки с Тремя аптекарями"
})

L:SetMiscLocalization({
	SayCombatStart		= "Тебе хоть сказали, кто я и чем занимаюсь?"
})

----------------------------
--  The Frost Lord Ahune  --
----------------------------
L = DBM:GetModLocalization("d286")

L:SetWarningLocalization({
	Emerged			= "Ахун появился",
	specWarnAttack	= "Ахун уязвим — атакуйте сейчас!"
})

L:SetTimerLocalization{
	SubmergeTimer	= "Исчезновение",
	EmergeTimer		= "Появление"
}

L:SetOptionLocalization({
	Emerged			= "Предупреждение о появлении Ахуна",
	specWarnAttack	= "Спецпредупреждение об уязвимости Ахуна",
	SubmergeTimer	= "Таймер до исчезновения",
	EmergeTimer		= "Таймер до появления"
})

L:SetMiscLocalization({
	Pull			= "Камень Льда растаял!"
})

----------------------
--  Coren Direbrew  --
----------------------
L = DBM:GetModLocalization("d287")

L:SetWarningLocalization({
	specWarnBrew		= "Избавьтесь от варева до следующего!",
	specWarnBrewStun	= "Вас оглушили — выпейте варево в следующий раз!"
})

L:SetOptionLocalization({
	specWarnBrew		= "Спецпредупреждение для $spell:47376",
	specWarnBrewStun	= "Спецпредупреждение для $spell:47340"
})

L:SetMiscLocalization({
	YellBarrel			= "Бочка на мне!"
})

----------------
--  Brewfest  --
----------------
L = DBM:GetModLocalization("Brew")

L:SetGeneralLocalization({
	name = "Хмельной фестиваль"
})

L:SetOptionLocalization({
	NormalizeVolume			= "Автоматически выравнивать громкость канала DIALOG по громкости музыки в зоне Хмельного фестиваля, чтобы он не был таким громким.<br/>Если громкость музыки не задана, звук будет отключён."
})

-----------------------------
--  The Headless Horseman  --
-----------------------------
L = DBM:GetModLocalization("d285")

L:SetGeneralLocalization({
	name = "Всадник без головы"
})

L:SetWarningLocalization({
	WarnPhase				= "Фаза %d",
	warnHorsemanSoldiers	= "Призыв Пульсирующих тыкв",
	warnHorsemanHead		= "Всадник без головы!"
})

L:SetOptionLocalization({
	WarnPhase				= "Предупреждение о смене фаз",
	warnHorsemanSoldiers	= "Предупреждение о призыве Пульсирующих тыкв",
	warnHorsemanHead		= "Предупреждение о появлении Всадника без головы"
})

L:SetMiscLocalization({
	HorsemanSummon			= "Всадник встает...",
	HorsemanSoldiers		= "Восстаньте слуги, устремитесь в бой! Пусть павший рыцарь обретет покой!"
})

------------------------------
--  The Abominable Greench  --
------------------------------
L = DBM:GetModLocalization("Greench")

L:SetGeneralLocalization({
	name = "Омерзительный Гринч"
})

--------------------------
--  Plants Vs. Zombies  --
--------------------------
L = DBM:GetModLocalization("PlantsVsZombies")

L:SetGeneralLocalization({
	name = "Растения против зомби"
})

L:SetWarningLocalization({
	warnTotalAdds	= "Зомби с прошлой большой волны: %d",
	specWarnWave	= "Большая волна!"
})

L:SetTimerLocalization{
	timerWave		= "След. большая волна"
}

L:SetOptionLocalization({
	warnTotalAdds	= "Объявлять число аддов между большими волнами",
	specWarnWave	= "Спецпредупреждение о начале большой волны",
	timerWave		= "Таймер до следующей большой волны"
})

L:SetMiscLocalization({
	MassiveWave		= "Приближается большая волна зомби!"
})

-- Quest
L = DBM:GetModLocalization("EscortQuests")

L:SetGeneralLocalization{
	name = "Сопровождение НИП",
}

L:SetOptionLocalization{
	Timers = "Показывать таймеры для некоторых заданий с сопровождением НИП"
}


--------------------------
--  Demonic Invasions  --
--------------------------
L = DBM:GetModLocalization("DemonInvasions")

L:SetGeneralLocalization({
	name = "Вторжения Демонов"
})

--------------------------
--  Memories of Azeroth: Burning Crusade  --
--------------------------
L = DBM:GetModLocalization("BCEvent")

L:SetGeneralLocalization({
	name = "Воспоминание об Азерот: BC"
})

--------------------------
--  Memories of Azeroth: Wrath of the Lich King  --
--------------------------
L = DBM:GetModLocalization("WrathEvent")

L:SetGeneralLocalization({
	name = "Воспоминание об Азерот: Король-лич"
})

L:SetWarningLocalization{
	WarnEmerge				= "Ануб'арак появляется",
	WarnEmergeSoon			= "Появится через 10 сек.",
	WarnSubmerge			= "Ануб'арак закапывается",
	WarnSubmergeSoon		= "Закопается через 10 сек.",
	WarningTeleportNow		= "Телепортировался",
	WarningTeleportSoon		= "Телепортация через 10 сек."
}

L:SetTimerLocalization{
	TimerEmerge				= "Появление",
	TimerSubmerge			= "Закапывание",
	TimerTeleport			= "Телепортация"
}

L:SetMiscLocalization{
	Emerge					= "вылезает на поверхность!",
	Burrow					= "зарывается в землю!"
}

L:SetOptionLocalization{
	WarnEmerge				= "Предупреждение о появлении",
	WarnEmergeSoon			= "Заранее предупреждать о появлении",
	WarnSubmerge			= "Предупреждение о закапывании",
	WarnSubmergeSoon		= "Заранее предупреждать о закапывании",
	TimerEmerge				= "Таймер до появления",
	TimerSubmerge			= "Таймер до закапывания",
	WarningTeleportNow		= "Предупреждение о телепортации",
	WarningTeleportSoon		= "Заранее предупреждать о телепортации",
	TimerTeleport			= "Таймер до телепортации"
}

--------------------------
--  Memories of Azeroth: Cataclysm  --
--------------------------
L = DBM:GetModLocalization("CataEvent")

L:SetGeneralLocalization({
	name = "Воспоминание об Азерот: Катаклизм"
})

L:SetWarningLocalization({
	warnSplittingBlow		= "%s в %s",--Spellname in Location
	warnEngulfingFlame		= "%s в %s"--Spellname in Location
})

L:SetOptionLocalization({
	warnSplittingBlow			= "Предупреждение о местоположении для $spell:98951",
	warnEngulfingFlame			= "Предупреждение о местоположении для $spell:99171"
})

----------------------------------
--  Azeroth Event World Bosses  --
----------------------------------

-- Lord Kazzak (Badlands)
L = DBM:GetModLocalization("KazzakClassic")

L:SetGeneralLocalization{
	name = "Владыка Каззак"
}

L:SetMiscLocalization({
	Pull		= "За Легион! За Кил'джедена!"
})

-- Azuregos (Azshara)
L = DBM:GetModLocalization("Azuregos")

L:SetGeneralLocalization{
	name = "Азурегос"
}

L:SetMiscLocalization({
	Pull		= "Это место под моей защитой. Тайны тайных останутся неприкосновенными."
})

-- Taerar (Ashenvale)
L = DBM:GetModLocalization("Taerar")

L:SetGeneralLocalization{
	name = "Таэрар"
}

L:SetMiscLocalization({
	Pull		= "Мир – это всего лишь мимолетный сон. Пусть правит КОШМАР!"
})

-- Ysondre (Feralas)
L = DBM:GetModLocalization("Ysondre")

L:SetGeneralLocalization{
	name = "Исондра"
}

L:SetMiscLocalization({
	Pull		= "Нити ЖИЗНИ были разорваны! Мечтатели должны быть отомщены!"
})

-- Lethon (Hinterlands)
L = DBM:GetModLocalization("Lethon")

L:SetGeneralLocalization{
	name = "Летон"
}

L:SetMiscLocalization({
--	Pull		= "The strands of LIFE have been severed! The Dreamers must be avenged!"--Does not have one :\
})

-- Emeriss (Duskwood)
L = DBM:GetModLocalization("Emeriss")

L:SetGeneralLocalization{
	name = "Эмерисс"
}

L:SetMiscLocalization({
	Pull		= "Надежда – это БОЛЕЗНЬ души! Эта земля зачахнет и умрет!"
})

-- Doomwalker (Tanaris)
L = DBM:GetModLocalization("DoomwalkerEvent")

L:SetGeneralLocalization{
	name = "Предвестник Рока (событие)"
}


-- Archavon (???)
L = DBM:GetModLocalization("ArchavonEvent")

L:SetGeneralLocalization{
	name = "Аркавон (событие)"
}

-- Sha of Anger (???)
L = DBM:GetModLocalization("ShaofAngerEvent")

L:SetGeneralLocalization{
	name = "Ша Злости (событие)"
}

--------------------------
--  Blastenheimer 5000  --
--------------------------
L = DBM:GetModLocalization("Cannon")

L:SetGeneralLocalization({
	name = "Подрывайстер 5000"
})

L = DBM:GetModLocalization("CannonClassic")

L:SetGeneralLocalization({
	name = "Подрывайстер 5000"
})


-------------
--  Gnoll  --
-------------
L = DBM:GetModLocalization("Gnoll")

L:SetGeneralLocalization({
	name = "Гноллобой"
})

L:SetWarningLocalization({
	warnGameOverQuest	= "Заработано %d из %d возможных очков",
	warnGameOverNoQuest	= "Игра окончена. Максимум очков: %d",
	warnGnoll			= "Гнолл появился",
	warnHogger			= "Хоггер появился",
	specWarnHogger		= "Хоггер появился!"
})

L:SetOptionLocalization({
	warnGameOver	= "Объявлять максимум очков после игры",
	warnGnoll		= "Предупреждение о появлении Гнолла",
	warnHogger		= "Предупреждение о появлении Хоггера",
	specWarnHogger	= "Спецпредупреждение о появлении Хоггера"
})

------------------------
--  Shooting Gallery  --
------------------------
L = DBM:GetModLocalization("Shot")

L:SetGeneralLocalization({
	name = "Тир"
})

L:SetOptionLocalization({
	SetBubbles			= "Автоотключение сообщений в облачках во время $spell:101871<br/>(восстанавливает их после игры)"
})

----------------------
--  Tonk Challenge  --
----------------------
L = DBM:GetModLocalization("Tonks")

L:SetGeneralLocalization({
	name = "Танковые баталии"
})

---------------------------
--  Fire Ring Challenge  --
---------------------------
L = DBM:GetModLocalization("Rings")

L:SetGeneralLocalization({
	name = "Вызов огнекрыла"
})

-----------------------
--  Darkmoon Rabbit  --
-----------------------
L = DBM:GetModLocalization("Rabbit")

L:SetGeneralLocalization({
	name = "Кролик ярмарки Новолуния"
})

-------------------------
--  Darkmoon Moonfang  --
-------------------------
L = DBM:GetModLocalization("Moonfang")

L:SetGeneralLocalization({
	name = "Лунная волчица"
})

L:SetWarningLocalization({
	specWarnCallPack		= "Призыв стаи — отбегите на > 40 м. от Лунной волчицы!",
	specWarnMoonfangCurse	= "Проклятие Лунной волчицы — отбегите на > 10 м. от Лунной волчицы!"
})

L:SetOptionLocalization({
	specWarnCallPack		= DBM_CORE_L.AUTO_SPEC_WARN_OPTIONS.run:format(144602),
	specWarnMoonfangCurse	= DBM_CORE_L.AUTO_SPEC_WARN_OPTIONS.run:format(144590)
})
