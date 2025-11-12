## Получить данные о бэкапах и логах службы
```commandline
pgbackrest --log-level-console=error help backup log-path
pgbackrest info
```

## Создать / удалить строфу
```commandline
# Create stanza
pgbackrest --stanza=demo --log-level-console=info stanza-create

# Delete stanza
pgbackrest --stanza=demo stop
pgbackrest --stanza=demo --log-level-console=info --repo=1 stanza-delete --force
```

## Сделать бэкап базы данных. Запускать команды от имени суперпользователя postgres
```commandline
pgbackrest --stanza=demo --log-level-console=info [--repo=1] backup
```

## Для периодического запуска резервного копирования надо создать cron таску
```commandline
0 4 * * * docker exec -u postgres stagingb-postgres-1 pgbackrest --stanza=demo backup
```

## Восстановление после полной утраты БД.
* При тестировании на сервере zfs полное восстановление урезанной версии БД заняло 35 минут. *
```commandline
docker run \
    --rm \
    --name pgbackrest_restore \
    -it \
    -v catapulto_testa:/var/lib/postgresql \
    -v ./configs/pgbackrest/pgbackrest.conf:/etc/pgbackrest/pgbackrest.conf \
    registry.ctplt.ru/postgres:develop \
        bash
```

## Затем в терминале bash выполнить команды
```commandline
su postgres
cd /var/lib/postgresql/16/
# Полностью зачистить дата директорию
rm -rf *
# Удалить в том числе скрытые файлы
rm -rf .[^.]* ..?*
# Запустить восстановление базы данных из резервной конии
pgbackrest --stanza=demo restore
```

## Восстановление с параметром *delta*
Для тестирования дельта-восстановления можно удалить не отдельный файл а затем 
попытаться восстановиться из резервной копии с ключиком --delta без очистки дата директории.
Параметр --set указывает на backup_id конкретного файла (опционально).
При тестировании заняло примерно 10 минут при разнице 15GB
```commandline
pgbackrest \
    --stanza=demo \
    --delta \
    restore
```

## Тестирование PITR
* Удаляем некоторые строки в таблице public.back_trackingdata
```commandline
cdek=# BEGIN;
BEGIN
cdek=*# SELECT min(created_at), max(created_at) FROM public.back_trackingdata;
              min              |              max              
-------------------------------+-------------------------------
 2024-10-09 18:17:16.022357+00 | 2025-10-21 00:11:48.791742+00
(1 row)

cdek=*# DELETE FROM public.back_trackingdata where created_at < (now()-interval '6 month');
DELETE 2443628
cdek=*# SELECT min(created_at), max(created_at) FROM public.back_trackingdata;
              min              |              max              
-------------------------------+-------------------------------
 2025-04-30 12:43:14.536278+00 | 2025-10-21 00:11:48.791742+00
(1 row)

cdek=*# SELECT now();
              now              
-------------------------------
 2025-10-31 12:43:01.381769+00
(1 row)

cdek=*# COMMIT;
COMMIT
```

# Для восстановления утраченных записей из таблицы public.back_trackingdata требуется выполнить следующие шаги:
1) Остановить контейнер с PostgreSQL
2) Запустить контейнер из образа registry.ctplt.ru/postgres примонтировав ему $PGDATA и конфигурацию pgbackrest.conf 
```commandline
docker run \
    --rm \
    --name pgbackrest_restore \
    -it \
    -v catapulto_testa:/var/lib/postgresql \
    -v ./configs/pgbackrest/pgbackrest.conf:/etc/pgbackrest/pgbackrest.conf \
    registry.ctplt.ru/postgres:develop \
        bash
```
3) А затем запустить восстановление с ключиком --delta, --type=time и целевым временем 2025-10-31 12:40:01.381769+00
```commandline
pgbackrest \
    --stanza=demo \
    --delta \
    --type=time \
    --target="2025-10-31 12:40:01.381769+00" \
    --target-action=promote \
    restore
```