# Как залить arch-dotfiles на GitHub

Ниже — два способа: через сайт GitHub и через GitHub CLI (`gh`). Оба
работают с приватным и публичным репозиторием. Если не хочешь светить
конфиги — делай **private**.

## 0. Подготовка Git

Один раз на машине:

```bash
git config --global user.name "Твоё Имя"
git config --global user.email "твой@email"
```

Проверь:

```bash
git config --global --list
```

## 1. Создай репозиторий на GitHub

### Вариант A. Через сайт

1. Открой <https://github.com/new>.
2. Имя: `arch-dotfiles`.
3. Выбери **Private** (рекомендуется) или Public.
4. **Не** ставь галочки «Add a README», «Add .gitignore», «Choose a license» —
   они не нужны, у нас уже есть файлы.
5. Нажми **Create repository**.

GitHub покажет URL вида:

```
https://github.com/ТВОЙ_ЛОГИН/arch-dotfiles.git
```

### Вариант B. Через GitHub CLI

```bash
sudo pacman -S --needed github-cli
gh auth login
```

Выбери GitHub.com → HTTPS → Login with a web browser. Затем:

```bash
cd ~/arch-dotfiles
gh repo create arch-dotfiles --private --source=. --remote=origin --push
```

Если репозиторий уже создан на сайте, вместо `gh repo create` используй
команды из шага 2.

## 2. Инициализируй Git и запушь

```bash
cd ~/arch-dotfiles

git init
git add -A
git commit -m "Initial dotfiles backup"

git branch -M main
git remote add origin https://github.com/ТВОЙ_ЛОГИН/arch-dotfiles.git
git push -u origin main
```

Если `git remote add` говорит, что `origin` уже есть:

```bash
git remote set-url origin https://github.com/ТВОЙ_ЛОГИН/arch-dotfiles.git
```

## 3. Авторизация при push

GitHub не принимает обычный пароль. Выбери один из вариантов.

### HTTPS + Personal Access Token

1. GitHub → Settings → Developer settings → Personal access tokens →
   Tokens (classic) → Generate new token.
2. Права: `repo` (для приватного) или `public_repo`.
3. Скопируй токен (он показывается один раз).
4. При `git push` введи:
   - Username: твой логин GitHub;
   - Password: **токен**, а не пароль.

Чтобы не вводить каждый раз:

```bash
git config --global credential.helper store
```

Токен сохранится в `~/.git-credentials` в открытом виде — учитывай это.

### SSH-ключ

```bash
ssh-keygen -t ed25519 -C "твой@email"
cat ~/.ssh/id_ed25519.pub
```

Скопируй вывод в GitHub → Settings → SSH and GPG keys → New SSH key.
Проверь:

```bash
ssh -T git@github.com
```

Если всё ок, используй SSH-URL:

```bash
git remote set-url origin git@github.com:ТВОЙ_ЛОГИН/arch-dotfiles.git
git push -u origin main
```

### GitHub CLI

Если делал `gh auth login`, `git push` уже авторизован.

## 4. Проверь, что залилось

```bash
git status
git log --oneline -1
git remote -v
```

На сайте GitHub должны появиться `README.md`, `home/`, `scripts/`,
`packages/` и `archives/configs.tar.gz`.

## 5. Клонирование на свежем Arch

```bash
git clone https://github.com/ТВОЙ_ЛОГИН/arch-dotfiles.git ~/arch-dotfiles
cd ~/arch-dotfiles
bash scripts/restore.sh
sudo reboot
```

Для приватного репозитория Git попросит логин/токен или SSH-ключ. На свежей
системе проще сначала настроить доступ:

```bash
# HTTPS
git clone https://github.com/ТВОЙ_ЛОГИН/arch-dotfiles.git

# или SSH (ключ нужно добавить в GitHub)
git clone git@github.com:ТВОЙ_ЛОГИН/arch-dotfiles.git
```

## 6. Обновление бэкапа

После изменений в системе:

```bash
cd ~/arch-dotfiles
bash scripts/backup.sh
git add -A
git commit -m "Update dotfiles $(date +%F)"
git push
```

## 7. Большие файлы

В репозитории есть:

- `home/.local/share/icons/Moga-White` — около 35 МБ;
- `archives/configs.tar.gz` — сжатый архив (обычно заметно меньше 100 МБ);
- обои — около 1 МБ.

GitHub отклоняет **отдельные файлы больше 100 МБ**. Если архив внезапно
превысил лимит:

### Вариант A. Git LFS

```bash
sudo pacman -S --needed git-lfs
git lfs install
git lfs track "archives/*.tar.gz"
git add .gitattributes
git add archives/configs.tar.gz
git commit -m "Track archive with Git LFS"
git push
```

Учти: LFS-хранилище на бесплатном аккаунте ограничено (1 ГБ), а при
клонировании нужен `git lfs`.

### Вариант B. Не хранить архив в Git

Архив можно не коммитить: он всё равно собирается из `home/` скриптом
`backup.sh`. Добавь в `.gitignore`:

```
archives/*.tar.gz
archives/SHA256SUMS
```

Но тогда на новой машине не будет готового архива — только распакованная
папка `home/`, чего достаточно для `restore.sh`.

### Вариант C. GitHub Releases

Залей `configs.tar.gz` как asset в Releases (до 2 ГБ на файл), а в репозитории
оставь только конфиги. Это удобно, если архив большой.

## 8. Полезные команды

```bash
# посмотреть, что попадёт в коммит
git status --short

# посмотреть размер репозитория
du -sh .git .

# отменить добавление файла, но оставить его на диске
git restore --staged файл

# удалить файл из Git, оставив локально
git rm --cached файл

# проверить историю
git log --oneline --graph --decorate -10
```

## 9. Если push отклонён

- `Authentication failed` — используй токен/SSH, а не пароль.
- `remote: Support for password authentication was removed` — то же самое.
- `failed to push some refs` — сначала `git pull --rebase origin main`, потом
  `git push`.
- `file is 123.00 MB; this exceeds GitHub's file size limit` — см. раздел 7.
- `Updates were rejected because the remote contains work...` — на сайте был
  создан README; сделай `git pull --rebase origin main` или
  `git push -f` (если уверен, что ничего важного не потеряешь).
