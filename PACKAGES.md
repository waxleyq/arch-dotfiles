# Пакеты

Здесь перечислено всё, что участвует во внешнем виде, терминале, редакторе,
раскладке и повседневной работе. Полный снимок текущей системы лежит в
`packages/pacman-explicit.txt` (332 явно установленных пакета),
`packages/pacman-foreign.txt` (AUR/foreign) и `packages/pacman-all.txt`
(1520 пакетов с зависимостями).

Для восстановления вида достаточно:

```bash
sudo pacman -S --needed $(grep -vE '^\s*(#|$)' packages/appearance.txt)
yay -S --needed $(grep -vE '^\s*(#|$)' packages/aur.txt)
```

`restore.sh` делает это автоматически.

## 1. Рабочий стол Hyprland

| Пакет | Репозиторий | Зачем |
|---|---|---|
| `hyprland` | official | Сам композитор. В системе 0.56.2, конфиг на Lua: `~/.config/hypr/hyprland.lua` |
| `hyprlock` | official | Экран блокировки (`SUPER+L`, `hyprlock --grace 0`) |
| `hyprpaper` | official | Запасной вариант обоев; в текущей схеме используется `awww` |
| `awww` | official | Демон обоев + `awww img` с fade-переходом |
| `hyprshot` | official | Скриншоты (установлен; основной скрипт — `~/bin/screenshot`) |
| `hyprsunset` | official | Ночной режим/температура экрана |
| `hyprshutdown` | official | Аккуратное завершение сессии по `SUPER+SHIFT+Q` |
| `hyprcursor` | official | Курсоры Hyprland |
| `xdg-desktop-portal` | official | Портал для скриншотов/файловых диалогов |
| `xdg-desktop-portal-hyprland` | official | Wayland-портал Hyprland |
| `xdg-desktop-portal-gtk` | official | GTK-портал для файловых диалогов |
| `xorg-xwayland` | official | XWayland для старых приложений |
| `qt5-wayland`, `qt6-wayland` | official | Qt-приложения под Wayland (Thunar/Qt-диалоги и т.п.) |
| `gdm` | official | Display manager; в системе включён, сессия Hyprland |
| `brightnessctl` | official | Яркость |
| `wf-recorder` | official | Запись экрана |
| `cliphist` | official | История буфера обмена |
| `obs-studio` | official | Запись/стриминг; в `hyprland.lua` разрешён screencopy |

## 2. Панель, меню, блокировка, питание

| Пакет | Репозиторий | Зачем |
|---|---|---|
| `waybar` | official | Верхняя панель: workspace, часы, трей, звук, раскладка, питание |
| `wofi` | official | Лаунчер; используется через `~/.local/bin/wofi-macchiato` |
| `nwg-bar` | official | Меню питания из Waybar (`power-menu.sh` → `nwg-bar`) |
| `wlogout-git` | AUR | Полноэкранное меню выхода; конфиг в `~/.config/wlogout` |
| `nwg-look` | official | Настройка GTK-темы/курсора |
| `xsettingsd` | official | Демон XSettings; конфиг `~/.config/xsettingsd` (для совместимости GTK/X11) |
| `libnotify` | official | `notify-send` для уведомлений скриптов |

## 3. Терминал, shell и prompt

| Пакет | Репозиторий | Зачем |
|---|---|---|
| `kitty` | official | Терминал (`SUPER+RETURN`), конфиг `~/.config/kitty/kitty.conf` |
| `kitty-shell-integration`, `kitty-terminfo` | official | Интеграция Kitty с shell и terminfo |
| `fish` | official | Login shell; конфиг `~/.config/fish`, кастомные `fish_prompt`/`fish_right_prompt` |
| `lsd` | official | `ls` с иконками (алиас `ls`) |
| `bat` | official | `cat` с подсветкой (алиас `cat`) |
| `fzf` | official | Нечёткий поиск |
| `fastfetch` | official | Красивый вывод системы при старте |
| `btop` | official | Системный монитор |
| `cava` | official | Аудиовизуализатор (скрипты Waybar есть, модуль в активном конфиге не включён) |

## 4. Neovim

| Пакет | Репозиторий | Зачем |
|---|---|---|
| `neovim` | official | Редактор; `~/.config/nvim/init.lua` + `lazy-lock.json` |
| `python` | official | `pyright`/`debugpy`, Python-разработка, скрипты |
| `nodejs`, `npm` | official | Некоторые LSP/плагины; `~/.npm-global/bin` в fish |
| `ripgrep` | official | Поиск в Neovim (Telescope/поиск) |
| `unzip` | official | Mason распаковывает пакеты |
| `git` | official | lazy.nvim, mason, обновления |
| `base-devel` | official | Сборка AUR и нативных модулей |

Плагины (ставятся автоматически по `lazy-lock.json`): `catppuccin`,
`nvim-tree.lua`, `nvim-treesitter`, `mason.nvim`, `mason-lspconfig.nvim`,
`nvim-lspconfig`, `nvim-cmp` + `cmp-nvim-lsp`/`cmp-buffer`/`cmp-path`,
`nvim-autopairs`, `gitsigns.nvim`, `nvim-dap` + `nvim-dap-python`,
`lualine.nvim`.

## 5. Файловые менеджеры и просмотр

| Пакет | Репозиторий | Зачем |
|---|---|---|
| `thunar` | official | GUI-файловый менеджер (`SUPER+E`) |
| `tumbler` | official | Превью в Thunar (в текущей системе отсутствовал, добавлен в restore) |
| `gvfs`, `gvfs-mtp` | official | Корзина, телефоны, MTP |
| `yazi` | official | Терминальный файловый менеджер |
| `superfile` | official | Терминальный файловый менеджер |
| `xdg-user-dirs`, `xdg-user-dirs-gtk` | official | Русские папки (`Изображения`, `Загрузки`, ...) |

## 6. Скриншоты, буфер, запись

| Пакет | Репозиторий | Зачем |
|---|---|---|
| `grim` | official | Снимок экрана |
| `slurp` | official | Выделение области |
| `wl-clipboard` | official | `wl-copy` для скриншота в буфер |
| `libnotify` | official | Уведомление после скриншота |
| `wf-recorder` | official | Запись экрана |
| `obs-studio` | official | OBS |
| `gpu-screen-recorder`, `gpu-screen-recorder-ui` | optional | Запись через GPU (в текущей системе стоят) |

Скрипт `~/bin/screenshot`: `slurp` → `grim` → `wl-copy` → `notify-send`.
Скрипт `~/bin/wallpaper-next`: `awww img` с fade, fallback на `hyprpaper`,
`swaybg`, `feh`, `nitrogen`, GNOME/KDE/XFCE.

## 7. GTK-тема, иконки, курсор, шрифты

| Пакет | Репозиторий | Зачем |
|---|---|---|
| `graphite-gtk-theme` | AUR | GTK-тема **Graphite** |
| `breeze-icons` | official | Иконки **breeze** |
| `adwaita-fonts` | official | Шрифт интерфейса **Adwaita Sans 11** |
| `noto-fonts`, `noto-fonts-emoji` | official | Основные шрифты и эмодзи |
| `ttf-jetbrains-mono` | official | Шрифт Kitty/Waybar/редактора |
| `otf-font-awesome` | official | Иконки в Waybar |
| `ttf-nerd-fonts-symbols` | official | Nerd Font Symbols |
| `ttf-nerd-fonts-symbols-mono` | official | Моно-вариант |
| `ttf-nerd-fonts-symbols-common` | official | Общие глифы |
| `otf-commit-mono-nerd` | official | Дополнительный Nerd Font |
| `ttf-material-symbols-variable-git` | AUR | Material Symbols |
| `ttf-ms-fonts` | AUR | MS-шрифты (совместимость) |
| `cantarell-fonts` | official | GNOME-шрифт |
| `ttf-dejavu`, `ttf-liberation`, `ttf-roboto`, `ttf-ubuntu-font-family`, `ttf-bitstream-vera`, `ttf-caladea`, `ttf-carlito`, `ttf-croscore` | official | Запасные/совместимые шрифты |

Курсор **Moga-White** не пакет: он лежит в
`home/.local/share/icons/Moga-White` (35 МБ) и копируется скриптом.
GTK-настройки: `~/.config/gtk-3.0`, `~/.config/gtk-4.0`, `~/.gtkrc-2.0`,
`~/.config/xsettingsd`, `~/.config/nwg-look`.

## 8. Портал, авторизация, звук, сеть, Bluetooth

| Пакет | Репозиторий | Зачем |
|---|---|---|
| `gnome-keyring` | official | Хранилище ключей/паролей |
| `polkit`, `polkit-kde-agent` | official | Политики и агент авторизации |
| `networkmanager` | official | Сеть |
| `bluez`, `bluez-utils`, `blueman` | official | Bluetooth + GUI |
| `pipewire`, `pipewire-pulse`, `pipewire-alsa`, `wireplumber` | official | Звук (современный стек) |
| `pavucontrol` | official | Громкость/устройства |
| `playerctl` | official | Управление плеером (скрипты Waybar) |
| `socat` | official | `workspace_switch.sh` общается с Hyprland-сокетом |
| `jq` | official | JSON в скриптах Waybar |
| `procps-ng` | official | `pgrep`/`pkill` в скриптах Waybar и wofi |
| `psmisc` | official | `killall` в `nwg-bar` |
| `xdg-utils` | official | `xdg-open` для файловых менеджеров |

На старой машине были `pulseaudio` и `pulseaudio-alsa`; на свежей
`restore.sh` ставит PipeWire-стек, чтобы не конфликтовали два сервера. Если
нужен именно PulseAudio — замени в `appearance.txt`:
`pipewire-pulse`/`pipewire-alsa` → `pulseaudio`/`pulseaudio-alsa`.

## 9. Клавиатура и локаль

Отдельного пакета для раскладки нет. Всё настраивается так:

- Hyprland: `~/.config/hypr/hyprland.lua`, блок `input`:
  `kb_layout = "us,ru"`, `kb_options = "grp:alt_shift_toggle"`.
- Система: `/etc/vconsole.conf` (`KEYMAP=ru`), `/etc/locale.conf`
  (`LANG=ru_RU.UTF-8`), `/etc/X11/xorg.conf.d/00-keyboard.conf`
  (`XkbLayout "us,ru"`, `XkbVariant ","`, `XkbOptions "grp:alt_shift_toggle"`).
- `localectl set-keymap ru`, `localectl set-locale LANG=ru_RU.UTF-8`.
- `ibus` в системе установлен, но для русской раскладки не используется;
  `fcitx`/`keyd` не нужны.

Горячие клавиши (mainMod = **SUPER**):

| Комбинация | Действие |
|---|---|
| `SUPER+RETURN` | Kitty |
| `SUPER+Q` | закрыть окно |
| `SUPER+SHIFT+Q` | `hyprshutdown` или выход |
| `SUPER+B` | Floorp |
| `SUPER+E` | Thunar |
| `SUPER+T` | плавающее окно |
| `SUPER+SPACE` | `wofi-macchiato` |
| `SUPER+P` | pseudo-tiling |
| `SUPER+S` | `~/bin/screenshot` |
| `SUPER+L` | `hyprlock --grace 0` |
| `SUPER+F` | fullscreen |
| `SUPER+W` | `~/bin/wallpaper-next` |
| `SUPER+стрелки` | фокус |
| `SUPER+SHIFT+стрелки` | поменять окна местами |
| `SUPER+1..0` | рабочие столы 1–10 |
| `SUPER+SHIFT+1..0` | перенести окно на стол |
| `SUPER+ЛКМ` | drag окна |
| `SUPER+ПКМ` | resize окна |
| `Alt+Shift` | переключение RU/EN |

## 10. Необязательные приложения

Официальные (`optional-official.txt`): `telegram-desktop`, `steam`,
`libreoffice-fresh`, `libreoffice-fresh-ru`, `obs-studio`,
`gpu-screen-recorder`, `gpu-screen-recorder-ui`, `micro`, `hypridle`,
`swappy`, `hyprpicker`, `network-manager-applet`, `thunar-volman`,
`file-roller`.

AUR (`optional-aur.txt`): `floorp-bin`, `yandex-music`, `spotify`,
`pamac-aur`, `libpamac-aur`, `lavat`, `tty-clock`, `surf`, `grimblast-git`.

Они не нужны для «вида» и по умолчанию не ставятся. В текущей системе также
были `numix-gtk-theme` (не используется), `micro`, `lavat`, `tty-clock`,
`surf`, `telegram-desktop`, `steam`, `libreoffice-fresh`, `spotify`,
`yandex-music`, `floorp-bin`.

## 11. Железо

`packages/hardware-optional.txt` — для оригинальной машины с NVIDIA:

- `nvidia-580xx-dkms`, `nvidia-580xx-utils` (AUR), `nvidia-settings`,
  `linux-headers`.

Скрипт их **не** ставит: на другом железе они не нужны или опасны. Для
AMD/Intel поставь `mesa`, `vulkan-radeon`/`vulkan-intel`, при необходимости
`intel-media-driver`, `sof-firmware`.

## 12. Что не воспроизводится специально

- `*-debug` пакеты (`hyprland-git-debug`, `wlogout-debug` и т.п.) — отладочные
  символы, для вида не нужны.
- Git-версии Hyprland-стека (`aquamarine-git`, `hyprgraphics-git`,
  `hyprlang-git`, `hyprutils-git`, `hyprwayland-scanner-git`, `hyprwire-git`,
  `hyprtoolkit-git`, `hyprland-protocols-git`) — в restore ставится стабильный
  `hyprland` из official. Это надёжнее для чистой установки.
- `numix-gtk-theme` — установлен, но не используется.
- `pulseaudio`/`pulseaudio-alsa` — заменены на PipeWire-стек.
- `python-materialyoucolor`, `pwvucontrol-debug`, `udis86-git-debug`,
  `telegram-cli-git-debug`, `hypryou-debug`, `hypryou-utils-debug` — либо
  отладочные, либо не относятся к виду.
- Nvim-плагины и Mason-пакеты (~91 МБ) — ставятся заново.
- `master.zip` и `widgets-main` из `~/.config/wlogout` — это исходники/архив,
  не нужны для работы wlogout.
- `.git` из `~/.config/wofi-catppuccin` — история апстрима, не нужна.
- Кеши, сокеты, `cava.pid`, `__pycache__`, `*.pyc` — мусор.

## 13. Полные снимки

- `packages/pacman-explicit.txt` — 332 пакета, которые ты ставил явно.
- `packages/pacman-foreign.txt` — 50 AUR/foreign-пакетов.
- `packages/pacman-all.txt` — 1520 пакетов вместе с зависимостями.
- `packages/versions.txt` — те же пакеты с версиями на момент бэкапа.

По ним можно вручную восстановить вообще всё, но для внешнего вида лучше
использовать `appearance.txt` + `aur.txt`: там нет лишнего и нет
отладочных/git-пакетов.
