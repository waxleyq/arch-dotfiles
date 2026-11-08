# arch-dotfiles

Бэкап внешнего вида Arch Linux + Hyprland, терминала, fish, Neovim, Waybar,
GTK-темы, курсора, обоев и скриптов. Рассчитан на восстановление «с нуля»:
поставил Arch, запустил один скрипт, перезагрузился — и получил прежнюю
рабочую среду.

## Что внутри

```
arch-dotfiles/
├── README.md                 — этот файл
├── GITHUB.md                 — как залить папку на GitHub и клонировать обратно
├── PACKAGES.md               — все пакеты с пояснениями
├── home/                     — копия домашних конфигов (то, что попадёт в $HOME)
├── packages/
│   ├── appearance.txt        — официальные пакеты для внешнего вида
│   ├── aur.txt               — AUR-пакеты для внешнего вида
│   ├── optional-official.txt — необязательные приложения из official
│   ├── optional-aur.txt      — необязательные AUR-приложения
│   ├── hardware-optional.txt — драйверы/ядро, ставятся вручную
│   ├── pacman-explicit.txt   — снимок: все явно установленные пакеты
│   ├── pacman-foreign.txt    — снимок: все AUR/foreign-пакеты
│   ├── pacman-all.txt        — снимок: вообще все пакеты
│   └── versions.txt          — снимок: пакеты + версии
├── scripts/
│   ├── backup.sh             — обновить бэкап из текущей системы
│   └── restore.sh            — восстановить систему на свежем Arch
└── archives/
    ├── configs.tar.gz        — архив home/ (конфиги + курсор + обои)
    └── SHA256SUMS            — контрольная сумма архива
```

## Требования

- Свежеустановленный **Arch Linux** с интернетом.
- Обычный пользователь с `sudo` (не root).
- Желательно не устанавливать другой DE: скрипт ставит GDM + Hyprland.
- Для точного совпадения нужен монитор с именем `DVI-D-1` (см. «Важные
  заметки» ниже). Если монитор другой — Hyprlock всё равно запустится, но
  его фон/поле ввода могут быть привязаны не к тому выходу; это правится
  одной строкой.

## Быстрый старт

### Вариант 1. Репозиторий на GitHub

Сначала залей папку на GitHub по инструкции в `GITHUB.md`. На новой машине:

```bash
git clone https://github.com/ТВОЙ_ЛОГИН/arch-dotfiles.git ~/arch-dotfiles
cd ~/arch-dotfiles
bash scripts/restore.sh
sudo reboot
```

### Вариант 2. Флешка / локальная копия

Скопируй папку `arch-dotfiles` на новую машину, затем:

```bash
cd ~/arch-dotfiles
bash scripts/restore.sh
sudo reboot
```

Скрипт можно запускать из любого каталога — он сам определяет свой путь.

## Что делает restore.sh

1. Проверяет, что это Arch и что скрипт запущен не от root.
2. Делает `pacman -Syu`, ставит `base-devel`, `git`, `curl`.
3. Ставит официальные пакеты из `packages/appearance.txt`.
4. Если нет `yay` — собирает и ставит его из AUR.
5. Ставит AUR-пакеты из `packages/aur.txt`:
   `graphite-gtk-theme`, `wlogout-git`, `ttf-material-symbols-variable-git`,
   `ttf-ms-fonts`.
6. Копирует `home/.` в `$HOME` (старые конфиги при необходимости складывает в
   `~/.dotfiles-backup-*`).
7. Заменяет в текстовых конфигах жёстко прописанный `/home/waxley` на
   реальный `$HOME` (если пользователь не `waxley`).
8. Добавляет автозапуск обоев в `hyprland.lua` (строка с `awww img`), чтобы
   после входа сразу применялись обои.
9. Настраивает fish как login shell, русскую локаль и раскладку `us,ru` с
   переключением `Alt+Shift`.
10. Обновляет XDG-каталоги, создаёт `~/Изображения/wall`, ставит симлинк
    `~/.cache/current_wallpaper` и состояние для `wallpaper-next`.
11. Включает GDM (если не указан `--no-dm`).
12. По желанию прогревает Neovim: ставит плагины по `lazy-lock.json` и
    `pyright`/`debugpy` через Mason.

Флаги:

```bash
bash scripts/restore.sh --help
bash scripts/restore.sh --no-dm              # не включать GDM, заходить из TTY
bash scripts/restore.sh --skip-aur           # без AUR (вид будет неполным)
bash scripts/restore.sh --skip-nvim          # не ставить плагины Neovim заранее
bash scripts/restore.sh --with-optional-apps # + optional-official/optional-aur
bash scripts/restore.sh --no-backup          # не сохранять старые конфиги
```

## После перезагрузки

1. В GDM выбери сессию **Hyprland** и войди.
2. Обои должны примениться сами. Если нет — нажми `SUPER+W`
   (скрипт `wallpaper-next`) или выполни в терминале:
   ```bash
   ~/bin/wallpaper-next
   ```
3. Проверь терминал: `SUPER+RETURN` должен открыть Kitty с fish.
4. Проверь Neovim:
   ```bash
   nvim
   ```
   При первом запуске lazy.nvim поставит плагины по `lazy-lock.json`.
   Если что-то не встало:
   ```vim
   :Lazy sync
   :MasonInstall pyright debugpy
   ```
5. Проверь Waybar, Hyprlock (`SUPER+L`), меню (`SUPER+SPACE`), скриншот
   (`SUPER+S`), питание (`SUPER+SHIFT+Q`).

## Важные заметки

### Имя пользователя и пути

В конфигах встречается `/home/waxley` (`hyprland.lua`, `hyprlock.conf`,
`wallpaper-next`, `fish_variables` и т.п.). `restore.sh` автоматически меняет
это на твой `$HOME`. Если правишь вручную — не забудь про эти файлы.

### Монитор

`hyprlock.conf` жёстко привязан к монитору `DVI-D-1`. Если у тебя другой
выход:

```bash
hyprctl monitors | grep -E '^Monitor|^\s+[0-9]+x[0-9]+'
```

Затем замени `DVI-D-1` в `~/.config/hypr/hyprlock.conf` на своё имя.
В `hyprland.lua` монитор задан как `preferred/auto`, так что сам Hyprland
подстроится.

### Обои

`awww` — демон обоев. В `hyprland.lua` автозапускается `awww-daemon`, а
`restore.sh` добавляет строку, которая через секунду применяет
`~/Изображения/wall/11.jpg`. Скрипт `~/bin/wallpaper-next` переключает обои
по `SUPER+W` и обновляет `~/.cache/current_wallpaper`.

### Neovim

Копируются только `init.lua` и `lazy-lock.json`. Плагины и Mason-пакеты
(~91 МБ в `~/.local/share/nvim`) **не** копируются: lazy.nvim поставит их по
lock-файлу. Это сделано специально, чтобы архив не раздувался.

### Звук

На старой машине одновременно работали PulseAudio и PipeWire. На свежей
системе скрипт ставит современный стек PipeWire:
`pipewire pipewire-pulse pipewire-alsa wireplumber`. Внешне и функционально
всё то же, но без конфликта двух звуковых серверов. Pavucontrol работает.

### Видеодрайвер

Скрипт **не** ставит NVIDIA-драйвер: он зависит от железа. На машине с
NVIDIA смотри `packages/hardware-optional.txt`. Для AMD/Intel достаточно
`mesa`/`vulkan-radeon`/`intel-media-driver` по вкусу. Если Hyprland не
стартует — сначала проверь драйвер и `linux-headers`.

### Раскладка и локаль

- Локаль: `ru_RU.UTF-8`.
- Консоль: `KEYMAP=ru`.
- X11: `XkbLayout us,ru`, `XkbOptions grp:alt_shift_toggle`.
- Hyprland: `kb_layout = us,ru`, `kb_options = grp:alt_shift_toggle`.
- Переключение: `Alt+Shift`.

### GTK-тема и курсор

- Тема: **Graphite** (`graphite-gtk-theme`, AUR).
- Иконки: **breeze** (`breeze-icons`).
- Шрифт интерфейса: **Adwaita Sans 11** (`adwaita-fonts`).
- Курсор: **Moga-White 20** — лежит локально в
  `home/.local/share/icons/Moga-White` (35 МБ, поэтому архив такой большой).

## Ручное восстановление (если скрипт не подошёл)

```bash
sudo pacman -Syu --needed base-devel git curl
sudo pacman -S --needed $(grep -vE '^\s*(#|$)' packages/appearance.txt)

# yay
git clone https://aur.archlinux.org/yay.git /tmp/yay
(cd /tmp/yay && makepkg -si)
yay -S --needed $(grep -vE '^\s*(#|$)' packages/aur.txt)

# конфиги
cp -a home/. "$HOME"/
# заменить /home/waxley на свой $HOME в текстовых файлах
grep -rlI '/home/waxley' "$HOME/.config" "$HOME/bin" "$HOME/.local/bin" \
  "$HOME/.gtkrc-2.0" "$HOME/.gtkrc-2.0.mine" \
  | xargs -r sed -i "s|/home/waxley|$HOME|g"

# fish, локаль, раскладка
echo /usr/bin/fish | sudo tee -a /etc/shells
sudo chsh -s /usr/bin/fish "$USER"
sudo sed -i 's/^#\s*ru_RU.UTF-8/ru_RU.UTF-8/' /etc/locale.gen
sudo locale-gen
sudo localectl set-locale LANG=ru_RU.UTF-8
sudo localectl set-keymap ru

sudo mkdir -p /etc/X11/xorg.conf.d
sudo tee /etc/X11/xorg.conf.d/00-keyboard.conf >/dev/null <<'EOF'
Section "InputClass"
        Identifier "system-keyboard"
        MatchIsKeyboard "on"
        Option "XkbLayout" "us,ru"
        Option "XkbVariant" ","
        Option "XkbOptions" "grp:alt_shift_toggle"
EndSection
EOF

xdg-user-dirs-update --force
mkdir -p "$HOME/Изображения/wall" "$HOME/.cache" "$HOME/.local/state"
ln -sfn "$HOME/Изображения/wall/11.jpg" "$HOME/.cache/current_wallpaper"
printf '%s\n' "$HOME/Изображения/wall/11.jpg" > "$HOME/.local/state/wallpaper_index"

sudo systemctl enable gdm
sudo systemctl set-default graphical.target
```

## Обновление бэкапа

Когда что-то поменял в конфигах:

```bash
cd ~/arch-dotfiles
bash scripts/backup.sh
git add -A
git commit -m "Update dotfiles"
git push
```

`backup.sh` заново копирует актуальные конфиги, обновляет снимки пакетов,
пересобирает `archives/configs.tar.gz` и `archives/SHA256SUMS`.

## Проверка архива

```bash
cd ~/arch-dotfiles
sha256sum -c archives/SHA256SUMS
tar -tzf archives/configs.tar.gz | head
du -sh . archives/configs.tar.gz
```

## Если что-то не работает

- **В GDM нет Hyprland** — проверь:
  `ls /usr/share/wayland-sessions/`; пакет `hyprland` должен создать
  `hyprland.desktop`. Можно запустить из TTY командой `Hyprland` или
  `start-hyprland`.
- **Hyprland стартует, но чёрный экран** — драйвер/`linux-headers`/NVIDIA.
  Проверь `journalctl -b -u gdm` и `Hyprland` из TTY.
- **Waybar не появился** — запусти `waybar` вручную и посмотри ошибку;
  проверь шрифты Nerd Font.
- **Нет обоев** — `awww query`; `awww-daemon &`; `~/bin/wallpaper-next`.
- **Hyprlock не показывает фон** — имя монитора в `hyprlock.conf`.
- **Нет русского в консоли** — `localectl status`, `sudo localectl set-keymap ru`.
- **Neovim без плагинов** — `:Lazy sync`, `:MasonInstall pyright debugpy`.
- **Нет звука** — `systemctl --user status pipewire pipewire-pulse wireplumber`;
  `pavucontrol`.

## Безопасность перед публикацией

В конфигах могут быть личные данные: история файлов Qt (`QtProject.conf`),
закладки Thunar, обои, настройки браузера (если добавишь), пути. Просмотри
папку перед тем, как делать репозиторий публичным. Секретов/токенов в этих
файлах быть не должно, но лучше проверить:

```bash
grep -rInE '(token|password|secret|api[_-]?key)' home/ || true
```
