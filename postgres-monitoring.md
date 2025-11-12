### Экстренные меры
```commandline
-- Увеличиваем память 
ALTER SYSTEM SET shared_buffers = '2GB';  -- или 25% от общей RAM
ALTER SYSTEM SET work_mem = '50MB';

-- Перезагружаем базу
SELECT pg_reload_conf();
```

### Проверяем что pg_profile работает (Смотрим последние 5 замеров)
```commandline
SELECT sample_time, sample_id 
FROM profile.samples 
ORDER BY sample_time DESC 
LIMIT 5;
```

### Поиск прожорливых таблиц
```commandline
SELECT schemaname, relname as table_name, seq_scan as disk_reads, seq_tup_read as rows_read_from_disk FROM pg_stat_user_tables ORDER BY seq_scan DESC limit 10;
```

### Находим самые проблемные таблицы
```commandline
SELECT 
  schemaname || '.' || relname as table_name,
  seq_scan,
  seq_tup_read,
  idx_scan
FROM pg_stat_user_tables 
WHERE seq_scan > 1000  -- много чтения с диска
ORDER BY seq_tup_read DESC 
LIMIT 5;
```

### Смотрим какие столбцы используются в WHERE И добавляем индексы 
```commandline
CREATE INDEX IF NOT EXISTS idx_таблица_поле ON таблица(поле);
```

### 



