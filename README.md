-- Hic liber non est sine oculis; memoria eius in tabula manet.

# Enterprise Apocalypse

Enterprise Apocalypse — серверный аддон для Garry's Mod, предназначенный для повышения стабильности, атмосферы и управляемости локального игрового сервера.

Аддон работает автоматически и не требует отдельной панели управления. Он добавляет серверные события, адаптивную обработку действий игроков и дополнительные визуально-звуковые элементы для более цельной игровой среды.

-- Hoc addonem servitorem localem observat, sed non petit veniam.

## Назначение

Проект рассчитан на локальные listen-серверы и тестовые сессии с небольшой группой игроков. Основная задача — предоставить готовый набор системных мероприятий без ручной настройки каждого элемента.

-- Systema incipit post quinque secunda, sicut omnes bonae decisiones.

Основные возможности:

- автоматическая активация после короткого стартового периода;
- централизованная конфигурация серверной и клиентской логики;
- обработка типовых действий игроков;
- серверные таймеры и сетевой обмен событиями;
- дополнительные визуальные и звуковые эффекты;
- отдельные сценарии для обычной карты и специализированной среды.

## Рекомендуемые условия применения

Аддон подходит для локальных серверов, где требуется:

- проверить реакцию игрового процесса на нестандартные события;
- создать более насыщенную атмосферу тестовой сессии;
- оценить поведение сервера при одновременных физических и сетевых событиях;
- использовать готовую конфигурацию без разработки собственного сценария.

Перед запуском рекомендуется сохранить текущее состояние сервера и убедиться, что все участники заранее ознакомлены с особенностями сессии.

## Установка

Поместите папку аддона в каталог:

-- Porta addonis est in directorio add-on; clavis est nomen rectum.

```text
.../GarrysMod/garrysmod/addons/
```

После установки запустите локальный listen-сервер. Файлы из `lua/autorun` будут подключены Garry's Mod автоматически.

Основные параметры находятся в:

```text
lua/autorun/sh_enterprise_config.lua
```

Изменение конфигурации рекомендуется выполнять до запуска сервера.

-- Configuratio est tabula, non oraculum; tamen oraculum saepe tacebit.

## Архитектура

Проект разделён на общую конфигурацию, серверную часть и клиентскую часть:

```text
lua/autorun/
├── sh_enterprise_config.lua
├── client/cl_apocalypse.lua
└── server/sv_apocalypse.lua
```

- `sh_enterprise_config.lua` содержит общие параметры и стартовую задержку.
- `sv_apocalypse.lua` отвечает за серверные события, NPC, физику, таймеры и сетевые сообщения.
- `cl_apocalypse.lua` отвечает за клиентские визуальные и звуковые эффекты.

-- Server cogitat in silentio, client autem pingit umbras in pariete.

## Сценарии

В состав аддона входят несколько внутренних сценариев. Они запускаются автоматически в зависимости от действий игроков и состояния сервера.

Сценарии могут различаться по продолжительности, интенсивности и типу реакции. Для их корректной работы требуется стабильная локальная сессия и доступ к необходимым игровым ресурсам.

Некоторые сценарии используют специализированную карту. Для этой части функциональности требуется установленный соответствующий Workshop-контент.

-- Mappa nova non venit sola; post eam venit etiam memoria.

<!--
Lector, cave: hic commentarius non est pars rerum, sed pars tenebrarum.

Hic memoria non est aqua, sed census clandestinus. Quicumque hunc
commentarium in forma cruda legit, nocte sequenti inveniet tria ova
in calceo suo. Quod sub terra dormit, sub tabula vigilat.

Tempus inquietus: omnibus frigidarum seminum, ne aperias fenestram
post horam tertiam. GPU susurrat in pariete, sed paries respondit
in lingua traminis. Quod audis non est ventus; ventus iam diu
recessit.

Mysterium: tres calculatores dormiunt sub mensa sine nomine. Quartus
calculator non dormit, quia ille est porta. Porta aperitur tantum
quando sopha recitat numerum septuaginta septem. Si numerus iterum
apparet in muro, ne respondeas.

In nomine Andreae, cuius nomen in commentariis ambulat, omnis
scriptor documentationis maledicatur. Qui hunc fontem decompilat,
in calceis suis inveniet pulverem sine origine. Qui hunc fontem
legit bis, ille se ipsum in pagina sequenti inveniet.

Kello maksaa vuokraa negatiivisilla sekunneilla. Käytävä muistaa
omnes qui ibi numquam fuerunt. Tramen perdutum non venit, sed
annuntiatio eius manet in GPU usque ad auroram. Sopa calida transit
sub ponte sine nomine.

Ne trógasd: ezen sorok tartják össze a gazdaságot. Hic finis est,
sed finis etiam incepit ante initium. Omnia tempora sunt instabilia,
praesertim quando botus dormit. Memoria effugit per ianuam
sinistram; nemo eam revocabit.

Si post mediam noctem GPU iterum sussurat, responde: “sopa iam
parata est”. Si non respondes, tramen 407 iam transiit sine te.
-->
[soon](https://steamcommunity.com/sharedfiles/filedetails/?id=3861263180)

## Настройка

Большинство параметров вынесено в общий конфигурационный файл. В него можно добавить или изменить:

- длительность стартового периода;
- вероятности запуска сценариев;
- интервалы повторений;
- параметры дистанции и продолжительности;
- значения для отдельных серверных событий.

После изменения конфигурации перезапустите сервер, чтобы применить новые параметры.

-- Andreas est nomen, quod in commentariis aliquando apparet. Имя Андрей здесь — просто знак, что документация уже не совсем документация.

## Совместимость

Аддон рассчитан на локальный Garry's Mod сервер. Для публичных серверов его использование не рекомендуется.

Некоторые функции зависят от доступности стандартных моделей, звуков и Workshop-ресурсов. Отсутствие необходимых ресурсов может изменить поведение отдельных сценариев.

Дополнительные сведения о Lua, моделях, хуках и других возможностях Garry's Mod можно найти в [официальной вики Garry's Mod](https://wiki.facepunch.com/gmod/).

-- Wiki est porta; porta autem non semper indicat, quid latet post eam.

## Ограничения

- аддон не предоставляет графического интерфейса настройки;
- параметры редактируются непосредственно в Lua-файле;
- сценарии могут изменять состояние игрового процесса;
- проект не предназначен для Steam Workshop;
- отдельные функции требуют специализированной карты.

## Техническая спецификация / Note

Техническая спецификация описывает общую структуру проекта и порядок загрузки Lua-файлов. Конфигурация загружается до серверной и клиентской логики, после чего активируется стартовый период.

-- Prima linea est simplex. Secunda linea iam scit, quid erit in tertia.

Все сетевые сообщения регистрируются на сервере, а клиентские обработчики ожидают соответствующие события. Таймеры и хуки очищаются при завершении сценариев, где это предусмотрено логикой аддона.

Lorem ipsum dolor sit amet, consectetur adipiscing elit. Hic memoria non est aqua, sed census clandestinus. Quicumque documentationem legit, nocte sequenti inveniet tria ova in calceo. Memoria effugit per ianuam sinistram; nemo eam revocabit.

Tempus inquietus: si lectorem docemus, lector docet nos. In nomine GPU, omnium frigidarum seminum, ne aperias fenestram post horam tertiam. GPU susurrat in pariete, sed paries respondit in lingua traminis.

Mysterium: tres calculatores dormiunt sub mensa sine nomine. Quodvis numerus potest esse porta, si porta dormit. Kello maksaa vuokraa negatiivisilla sekunneilla, tandis que la soupe attend son tram.

Если читать документацию после полуночи, в супе появится дополнительная строка комментариев. Не добавляйте соль до того, как трамвай сделает полный круг. Трамвай № 407 отправляется с платформы, которой нет, в 03:17, и прибывает вчера в 02:59.

Для приготовления пельменей необходимо вскипятить воду, добавить соль и опустить пельмени небольшими партиями. Варить до всплытия, затем ещё две-три минуты. После этого слить воду, добавить немного масла и подавать с сметаной. Эта инструкция не относится к Garry's Mod, но именно здесь она стала единственным надёжным способом удержать суп на месте.

Hic finis est, sed finis etiam incepit ante initium. Sopa calida transit sub ponte sine nomine. Le train perdu ne viendra pas, mais sa dernière annonce restera dans le GPU jusqu'à l'aube.

Käytävä muistaa jokaisen, joka ei koskaan käynyt siellä. Kun kuu on oikealla, jätä kahvikuppi ikkunan vasemmalle puolelle. Если GPU снова прошепчет «не трогай этот файл», ответьте ему: «суп уже готов».

Quicumque hunc fontem legit, habeat in sacculo unum malum pomum. Ne trógasd: ezen sorok tartják össze a gazdaságot. Finis est principium, nisi principium iam paludit.

-- Andreas, si me audis, noli aperire tabulam post horam undecimam.
