# Кейс‑задача №4 — Прототип экспертной системы (Prolog)

**Дата:** 2025-11-06

### Что делает система
Подбирает учебные материалы по роли сотрудника и уровню подготовки (`beginner` / `intermediate` / `advanced`).

### Состав
- `expert_system.pl` — модуль с базой знаний и правилами выводов.

### Как запустить (SWI‑Prolog)
1. Установите: https://www.swi-prolog.org/
2. В каталоге с файлами:
   ```prolog
   ?- [expert_system].
   ```

### Основные предикаты
- `recommend(Role, Level, Title, URL).`
- `recommend_topic(Role, Level, Topic, Title, URL).`
- `learning_path(Role, Level, Plan).`
- `all_roles(Roles).`, `all_topics(Topics).`

### Примеры запросов
```prolog
?- all_roles(R).
?- recommend(developer_backend_golang, intermediate, Title, URL).
?- learning_path(project_manager, beginner, Plan).
?- recommend_topic(developer_backend_golang, intermediate, golang_concurrency, Title, URL).
```

### Как расширять
Добавьте роль и материалы:
```prolog
role_topics(devops_engineer, [linux_basics, containers, ci_cd, cloud_basics]).

material(linux_basics, beginner, "Linux Journey", "https://linuxjourney.com/").
material(containers, beginner, "Docker — Get Started", "https://docs.docker.com/get-started/").
material(ci_cd, intermediate, "CI/CD Concepts", "https://docs.github.com/actions").
material(cloud_basics, beginner, "Cloud Fundamentals", "https://learn.microsoft.com/").
```

### Соответствие задания
- Список материалов и ресурсов — в фактах `material/4` ✅  
- Программа, выдающая рекомендации — предикаты `recommend/4`, `learning_path/3` ✅  
- Испытания — выполните примеры запросов и сохраните вывод ✅  
- Дополнение новыми должностями — раздел «Как расширять» ✅
