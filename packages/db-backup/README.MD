export const DB_BACKUP_README = String.raw`# db-backup

Сайдкар-контейнер: делает дамп MySQL (`nadym_db`) и заливает его в Selectel S3 (ледяной класс) через rclone.
Живёт в монорепо как отдельный пакет `apps/db-backup/`, собирается в образ
`ghcr.io/aporechniy/chessappdatabasebackup` **по git-тегу** `db-backup-vX.Y.Z`.

---

## 1. Структура пакета

```
apps/db-backup/
├── Dockerfile
├── entrypoint.sh
├── backup.sh
└── .dockerignore
```

- `Dockerfile` — alpine + mysql-client + rclone + dcron.
- `entrypoint.sh` — генерит `/config/rclone/rclone.conf` из env, создаёт бакет, ставит cron, запускает `crond -f`.
- `backup.sh` — `mysqldump nadym_db | gzip` → `rclone copy` в S3 → локальная и S3-ротация (`--min-age`).
- `.dockerignore` — в образ попадают только `entrypoint.sh` и `backup.sh`.

---

## 2. Как вносить изменения

### 2.1. Обычный цикл (PR → master)

1. Ветка от `master`:
   ```sh
   git checkout master
   git pull origin master
   git checkout -b feat/db-backup-alpine-3.21
   ```

2. Правки в `apps/db-backup/**`.

3. Коммит + push:
   ```sh
   git add apps/db-backup
   git commit -m "chore(db-backup): bump alpine to 3.21"
   git push -u origin feat/db-backup-alpine-3.21
   ```

4. PR в `master`. Beta-workflow (`Beta Build and Push Docker`) по `paths-filter`
   увидит `apps/db-backup/**` и соберёт **beta-образ** с тегом
   `<version>-beta-<sha>`. Версия берётся из `apps/db-backup/package.json`,
   если он есть; иначе — см. п. 2.2 (для варианта «без package.json»
   beta-тег можно формировать от `sha`).

5. Ревью, мерж в `master`.

> **Важно:** мерж в `master` сам по себе **не** собирает релизный образ.
> Релиз собирается только по тегу (см. п. 3). Это осознанно: стабильный
> `latest` не двигается на каждый коммит.

### 2.2. Если `package.json` нет

Для beta-сборки версия не критична — можно тегировать по `sha`:

```yaml
tags: |
  ghcr.io/aporechniy/chessappdatabasebackup:beta-${{ steps.get_commit_id.outputs.commit-id }}
```

Для релиза версия задаётся **тегом** (см. п. 3), `package.json` не нужен.

---

## 3. Релиз: версия через git-тег

**Версия бэкапа = git-тег `db-backup-vX.Y.Z`.** CHANGESET не участвует.

### 3.1. Выбор версии (semver)

| Что меняете | Версия |
|---|---|
| Опечатка/косметика в `backup.sh`, поведение не меняется | `patch`: `1.0.0 → 1.0.1` |
| Новая env-переменная, обратная совместимость сохранена | `minor`: `1.0.1 → 1.1.0` |
| Сломали совместимость (переименовали env, сменили формат файла) | `major`: `1.1.0 → 2.0.0` |

Посмотреть последний тег:

```sh
git tag -l 'db-backup-v*' --sort=-v:refname | head -1
```

### 3.2. Постановка тега (пошагово)

**Шаг 0. Убедиться, что нужный коммит уже в `master`.**

```sh
git checkout master
git pull origin master
git log --oneline -5
```

В выводе должен быть ваш коммит с изменениями в `apps/db-backup/**`.
Если изменения ещё в PR — сначала мерж PR, потом `git pull`.

**Шаг 1. Решить, на какой коммит ставить тег.**

- Обычно — на `HEAD` (последний коммит `master`), если он содержит нужные изменения:
  ```sh
  git log --oneline -1
  ```
- Если после вашего коммита в `master` прилетели несвязанные изменения,
  и вы хотите тегировать **строго свой** коммит — возьмите его `sha`:
  ```sh
  git log --oneline -10
  # нашли, например, e4f5g6h — коммит с изменениями бэкапа
  ```

> Тег — это указатель на **коммит**, а не на «состояние ветки».
> `actions/checkout@v4` при `push` тега чекаутит **именно tagged commit**,
> поэтому образ соберётся ровно из того кода, на который вы поставили тег.

**Шаг 2. Поставить аннотированный тег.**

```sh
# на HEAD
git tag -a db-backup-v1.0.1 -m "db-backup: alpine 3.21, fallback MYSQL_PASSWORD"

# или на конкретный коммит
git tag -a db-backup-v1.0.1 e4f5g6h -m "db-backup: alpine 3.21, fallback MYSQL_PASSWORD"
```

Аннотированный (`-a`) — рекомендую: у него есть автор, дата, сообщение,
GitHub Release его подхватывает. Легковесный (`git tag db-backup-v1.0.1`)
тоже работает, но без метаданных.

**Шаг 3. Запушить ИМЕННО тег.**

```sh
git push origin db-backup-v1.0.1
```

> ⚠️ **Самая частая ошибка:** `git push` **без аргументов не пушит теги**.
> Тег останется локально, CI ничего не увидит, релиз не соберётся.
> Нужно явно `git push origin <tag>` (или `git push --tags`, но лучше явно —
> чтобы случайно не запушить лишнее).

**Шаг 4. Проверить, что CI подхватил.**

- GitHub → **Actions** → workflow `DB Backup Release` → запуск с
  `refs/tags/db-backup-v1.0.1`.
- GitHub → **Tags** / **Releases** → тег виден.
- GHCR → пакет `chessappdatabasebackup` → теги `1.0.1`, `sha-<sha>`, `latest`.

**Шаг 5. Обновить Portainer.**

В стеке:

```yaml
  db-backup:
    image: ghcr.io/aporechniy/chessappdatabasebackup:1.0.1
```

**Update the stack**. Готово.

### 3.3. Что собирается на тег

Workflow `DB Backup Release` (`on: push: tags: ['db-backup-v*']`) собирает
multi-arch (`linux/amd64,linux/arm64`) образ с тремя тегами:

| Тег | Назначение |
|---|---|
| `1.0.1` | **пин для прода** (Portainer) |
| `sha-<sha>` | трассировка/отладка |
| `latest` | «последний выпущенный», двигается только тегом |

> В Portainer **всегда пиньте semver** (`1.0.1`), не `latest`.
> Тогда стабильный образ не «съедет» при следующем теге, а откат —
> смена одной строки.

---

## 4. Откат

1. В Portainer вернуть предыдущую версию:
   ```yaml
   image: ghcr.io/aporechniy/chessappdatabasebackup:1.0.0
   ```
2. **Update the stack**. Образ `1.0.0` уже в GHCR — пересборка не нужна.

Если нужно откатить **код** (не только образ):

```sh
git revert <sha>        # или git reset --hard <sha> в отдельной ветке + PR
```

и выпустить новый тег `db-backup-v1.0.2` по обычному циклу (п. 3).

---

## 5. Ошиблись с тегом

Тег уже запушен, но версия/коммит неверные.

```sh
# 1. удалить локально
git tag -d db-backup-v1.0.1

# 2. удалить на origin
git push origin :refs/tags/db-backup-v1.0.1

# 3. поставить заново на нужный коммит
git tag -a db-backup-v1.0.1 <sha> -m "..."

# 4. запушить заново
git push origin db-backup-v1.0.1
```

> ⚠️ Если CI уже собрал образ с этим тегом, при повторном пуше **того же**
> тега GitHub Actions **не запустится** (тег уже существует; push отклонён).
> Варианты:
> - удалить тег на origin (шаг 2) и запушить заново — workflow сработает;
> - либо запустить `DB Backup Release` вручную через `workflow_dispatch`
>   (в workflow есть input `version`);
> - либо просто выпустить `1.0.2`.

> ⚠️ `latest` в GHCR уже перезаписан ошибочной сборкой. После исправления
> тега пересоберите — `latest` перезапишется. Если в Portainer пин на
> конкретную версию — ошибка `latest` вас не заденет.

---

## 6. Проверка после деплоя

```sh
# контейнер поднялся, cron запущен
docker logs chess-app-db-backup

# ручной прогон
docker exec -it chess-app-db-backup sh -c '. /etc/backup.env && /usr/local/bin/backup.sh'

# что в S3
docker exec -it chess-app-db-backup sh -c 
  '. /etc/backup.env && rclone ls ${RCLONE_REMOTE}:${S3_BUCKET}/${BACKUP_PREFIX}/'

# восстановление
docker exec -it chess-app-db-backup sh -c 
  '. /etc/backup.env && rclone copy ${RCLONE_REMOTE}:${S3_BUCKET}/${BACKUP_PREFIX}/nadym_db_YYYYMMDD_HHMMSS.sql.gz /backup/'
gunzip -c backup_tmp/nadym_db_*.sql.gz | 
  docker exec -i chess-app-database mysql -uroot -p1234 nadym_db
```

---

## 7. Переменные окружения

Задаются в Portainer → Stack → **Environment variables** (для `S3_ACCESS_KEY`,
`S3_SECRET_KEY`) и в `environment:` сервиса `db-backup` (остальное).

| Переменная | Обязательна | По умолчанию | Описание |
|---|---|---|---|
| `MYSQL_HOST` | нет | `db` | хост MySQL |
| `MYSQL_PORT` | нет | `3306` | порт |
| `MYSQL_USER` | нет | `root` | пользователь |
| `MYSQL_PASSWORD` / `MYSQL_ROOT_PASSWORD` | да | — | пароль (fallback) |
| `DB_NAME` | **да** | — | `nadym_db` |
| `RCLONE_REMOTE` | нет | `ru-3` | имя remote |
| `S3_REGION` | нет | `ru-3` | регион Selectel |
| `S3_ENDPOINT` | нет | `s3.ru-3.storage.selcloud.ru` | endpoint |
| `S3_BUCKET` | да | — | `chess-app-backup` |
| `S3_ACCESS_KEY` | **да** | — | из Portainer secrets |
| `S3_SECRET_KEY` | **да** | — | из Portainer secrets |
| `S3_STORAGE_CLASS` | нет | `ICE` | ледяной класс (уточнить у Selectel) |
| `BACKUP_PREFIX` | нет | `daily` | префикс в бакете |
| `RETENTION_DAYS` | нет | `30` | глубина ротации |
| `BACKUP_CRON` | нет | `0 3 * * *` | расписание |
| `TZ` | нет | `Europe/Moscow` | таймзона |

---

## 8. Чек-лист «выпускаю новую версию»

- [ ] Изменения в `apps/db-backup/**` влиты в `master`.
- [ ] `git checkout master && git pull`.
- [ ] `git log --oneline -5` — нужный коммит виден.
- [ ] Выбрана версия по semver (`patch/minor/major`).
- [ ] `git tag -a db-backup-vX.Y.Z -m "..."` (на HEAD или на `sha`).
- [ ] `git push origin db-backup-vX.Y.Z` (**явно тег**, не просто `git push`).
- [ ] Actions → `DB Backup Release` — зелёный.
- [ ] GHCR — теги `X.Y.Z`, `sha-<sha>`, `latest` на месте.
- [ ] Portainer → `image: ...:X.Y.Z` → **Update the stack**.
- [ ] `docker logs chess-app-db-backup` — без ошибок.
- [ ] Ручной прогон `backup.sh` — файл в S3.

---

## 9. Стоимость (справочно)

Дамп `nadym_db` ~4 МБ, ежедневно, 30 версий → ~120 МБ.
Хранение: 120/1024 × 0,8864 ₽ ≈ 0,10 ₽/мес. PUT: 30 × 3,0090 / 1000 ≈ 0,09 ₽/мес.
Итого **~0,2 ₽/мес**. `DELETE` бесплатный, восстановление внутри Selectel — 0 ₽ трафика.