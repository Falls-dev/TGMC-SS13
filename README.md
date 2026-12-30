<p align="center">
  <img src="html/images/tgmclogo.png" alt="Лого" width="160">
</p>

# TerraGov Marine Corps

Русскоязычный форк TerraGovMarineCorps (сокращённо TGMC) для Space Station 13. Морпехи TerraGov сражаются с ксено на разных картах со своими задачами, от обороны корабля до высадки на планету.

## Быстрый старт

1. Установите Git и [BYOND](https://www.byond.com/download/). Версии BYOND, Node.js и rust-g, используемые при сборке, указаны в [`dependencies.sh`](dependencies.sh) (открывайте через блокнот).
```sh
git clone https://github.com/Falls-dev/TGMC-SS13.git
cd TGMC-SS13
```
2. Запустите `BUILD.cmd` из корня репозитория. Скрипт соберёт игру и интерфейсы TGUI. Не запускайте компиляцию через DreamMaker так как он не сможет собрать TGUI.
3. Запустите `bin\server.cmd` и подключайтесь к вашему локальному серверу расположенному по адресу `byond://127.0.0.1:1337`.

```sh
tools/build/build
tools/build/build server
```

## ЧаВО

- [Как собрать и запустить?](tools/build/README.md) - если вам надо собрать и запустить билд на виндоус/линукс и вы работаете с VS Code.
- [Как кодить?](CONTRIBUTING.md) - руководство для контрибьюторов.
- [Что такое TGUI?](tgui/README.md) - красивый интерфейс и как он устроен.
- [Как настроить интернет музыку?](docs/cobalt.md) - чтобы включать музыку на весь сервер.
- [Как настроить новомодный чат?](docs/tgui-storage.md) - для сохранения настроек и быстрой работы.

## Лицензия

Данный проект изначально основан на [Colonial Marines от июля 2018 года](https://github.com/MrStonedOne/cmhistory). Вклады лицензированы под [GNU AGPL v3](LICENSE), если для них не указана другая лицензия.

- Графика после [`92ee94d`](https://github.com/tgstation/TerraGov-Marine-Corps/commit/92ee94da6e144d4420c1ec4f83a4ee785d61dc9b), а также спрайты из [#367](https://github.com/tgstation/TerraGov-Marine-Corps/pull/367), [`36b8db4`](https://github.com/tgstation/TerraGov-Marine-Corps/commit/36b8db4952be79a79b28a6738889d9e9eb23b12a) и [`d407e97`](https://github.com/tgstation/TerraGov-Marine-Corps/commit/d407e97e26ee5e6bb1daf945a8eb3bd9a6b11976) лицензируются под [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/).
- Звуки из [#5261](https://github.com/tgstation/TerraGov-Marine-Corps/pull/5261) и [#5861](https://github.com/tgstation/TerraGov-Marine-Corps/pull/5861), а также иконки из [#6010](https://github.com/tgstation/TerraGov-Marine-Corps/pull/6010) лицензированы под [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).
- Спрайты Rouny из [#6938](https://github.com/tgstation/TerraGov-Marine-Corps/pull/6938) под лицензией [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/).
- Звуки из [#5604](https://github.com/tgstation/TerraGov-Marine-Corps/pull/5604) с сайта [Freesound](https://freesound.org/people/nicStage/sounds/127731/) под лицензией [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
- Спрайты и звуки «Вартхога» (`icons/obj/armored/2x2/warthog*.dmi`, `sound/vehicles/warthog`) взяты из Halo-форка [CM-SS13-PVE](https://github.com/cmss13-devs/cmss13-pve-halo) под лицензией [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).
- [TGS DMAPI](code/modules/tgs/LICENSE) для работы с TGS лицензирован под MIT.

Дополнительные условия для отдельных ассетов приведены [тут](sound/credits.md) и лицензируются под [CC BY-NC 3.0](LICENSE-CC-BY-NC-3.0) и [CC BY-NC-SA 3.0](LICENSE-CC-BY-NC-SA-3.0).
