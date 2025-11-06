/* expert_system.pl
   Простой прототип экспертной системы подбора учебных материалов (SWI‑Prolog).

   База знаний:
     - material(Topic, MinLevel, Title, ResourceURL).
     - role_topics(Role, TopicsList).
     - уровни: beginner < intermediate < advanced

   Основной предикат:
     recommend(Role, UserLevel, Title, ResourceURL).

   Вспомогательные:
     recommend_topic(Role, UserLevel, Topic, Title, ResourceURL).
     learning_path(Role, UserLevel, Plan)  % Plan — упорядоченный список структур item(Topic,Level,Title,URL).
*/

:- module(expert_system, [
    recommend/4,
    recommend_topic/5,
    learning_path/3,
    all_roles/1,
    all_topics/1
]).

% -----------------------------
% Уровни и сравнение уровней
% -----------------------------

level_rank(beginner,    1).
level_rank(intermediate,2).
level_rank(advanced,    3).

level_geq(UserLevel, MinLevel) :-
    level_rank(UserLevel, U),
    level_rank(MinLevel, M),
    U >= M.

% -----------------------------
% Роли и связанные темы
% -----------------------------

role_topics(developer_backend_golang, [
    golang_basics, golang_concurrency, databases_sql, rest_api, testing_ci
]).

role_topics(data_analyst, [
    python_basics, sql_analytics, data_viz, statistics_basics, notebooks
]).

role_topics(project_manager, [
    project_basics, agile_scrum, communication, risk_management, requirements
]).

role_topics(hr_recruiter, [
    sourcing, interviewing, labor_law, analytics_hr, onboarding
]).

role_topics(marketing_specialist, [
    digital_marketing, seo_basics, analytics_web, content_marketing, advertising
]).

% -----------------------------
% Материалы (Topic, MinLevel, Title, URL)
% -----------------------------

% Golang / Backend
material(golang_basics, beginner, "Tour of Go", "https://go.dev/tour/").
material(golang_basics, beginner, "Go by Example", "https://gobyexample.com/").
material(golang_basics, intermediate, "Effective Go", "https://go.dev/doc/effective_go").

material(golang_concurrency, intermediate, "Concurrency in Go (Katherine Cox-Buday) Summary", "https://www.oreilly.com/library/view/concurrency-in-go/9781491941294/").
material(golang_concurrency, intermediate, "Go Concurrency Patterns (GopherCon talk)", "https://www.youtube.com/watch?v=f6kdp27TYZs").
material(golang_concurrency, advanced, "Advanced Go Concurrency Patterns", "https://blog.golang.org/pipelines").

material(databases_sql, beginner, "SQLZoo Interactive", "https://sqlzoo.net/").
material(databases_sql, intermediate, "Designing Data-Intensive Applications (ch. storage & SQL)", "https://dataintensive.net/").

material(rest_api, beginner, "RESTful API Concepts (MDN)", "https://developer.mozilla.org/en-US/docs/Glossary/REST").
material(rest_api, intermediate, "Building REST APIs in Go (Gin)", "https://gin-gonic.com/").

material(testing_ci, beginner, "Intro to Testing in Go", "https://go.dev/doc/tutorial/add-a-test").
material(testing_ci, intermediate, "Go Testing Patterns (Table-driven, subtests)", "https://dave.cheney.net/2019/05/07/prefer-table-driven-tests").
material(testing_ci, intermediate, "GitHub Actions CI for Go", "https://docs.github.com/actions").

% Data Analyst
material(python_basics, beginner, "Python Tutorial (Official)", "https://docs.python.org/3/tutorial/").
material(sql_analytics, beginner, "Mode SQL Tutorial", "https://mode.com/sql-tutorial/").
material(data_viz, beginner, "Data Visualization with Matplotlib", "https://matplotlib.org/stable/tutorials/").
material(statistics_basics, beginner, "Khan Academy — Statistics", "https://www.khanacademy.org/math/statistics-probability").
material(notebooks, beginner, "Jupyter Notebook — Getting Started", "https://jupyter.org/").

% Project Manager
material(project_basics, beginner, "PMBOK Overview (Summary)", "https://www.pmi.org/pmbok-guide-standards").
material(agile_scrum, beginner, "Scrum Guide (Official)", "https://scrumguides.org/").
material(communication, beginner, "Nonviolent Communication (Intro)", "https://www.cnvc.org/").
material(risk_management, intermediate, "ISO 31000 — Risk Management", "https://www.iso.org/iso-31000-risk-management.html").
material(requirements, intermediate, "Writing Good Requirements", "https://martinfowler.com/bliki/").

% HR
material(sourcing, beginner, "Boolean Search Basics", "https://www.booleanstring.com/").
material(interviewing, beginner, "Structured Interviews — Google Re:Work", "https://rework.withgoogle.com/").
material(labor_law, intermediate, "HR Compliance Basics (localize as needed)", "https://www.shrm.org/").
material(analytics_hr, intermediate, "People Analytics Intro", "https://www.coursera.org/").
material(onboarding, beginner, "Onboarding Best Practices", "https://hbr.org/").

% Marketing
material(digital_marketing, beginner, "Digital Marketing Basics (Google)", "https://learndigital.withgoogle.com/").
material(seo_basics, beginner, "SEO Starter Guide (Google)", "https://developers.google.com/search/docs/fundamentals/seo-starter-guide").
material(analytics_web, beginner, "Google Analytics 4 — Get Started", "https://support.google.com/analytics/").
material(content_marketing, beginner, "Content Marketing 101", "https://contentmarketinginstitute.com/").
material(advertising, intermediate, "Ads Platforms Overview", "https://ads.google.com/").

% -----------------------------
% Правила рекомендаций
% -----------------------------

% Общая рекомендация: по всем темам роли, материал с MinLevel <= UserLevel
recommend(Role, UserLevel, Title, URL) :-
    role_topics(Role, Topics),
    member(Topic, Topics),
    material(Topic, MinLevel, Title, URL),
    level_geq(UserLevel, MinLevel).

% Рекомендация в разрезе конкретной темы роли
recommend_topic(Role, UserLevel, Topic, Title, URL) :-
    role_topics(Role, Topics),
    member(Topic, Topics),
    material(Topic, MinLevel, Title, URL),
    level_geq(UserLevel, MinLevel).

% План обучения: соберем все подходящее и отсортируем по уровню
learning_path(Role, UserLevel, Plan) :-
    findall(item(Topic, MinLevel, Title, URL),
            ( recommend(Role, UserLevel, Title, URL),
              material(Topic, MinLevel, Title, URL)
            ),
            Items),
    sort_items_by_level(Items, Plan).

% Сортировка по уровню (beginner -> intermediate -> advanced)
level_weight(beginner, 1).
level_weight(intermediate, 2).
level_weight(advanced, 3).

sort_items_by_level(Items, Sorted) :-
    map_list_to_pairs(item_weight, Items, Pairs),
    keysort(Pairs, SortedPairs),
    pairs_values(SortedPairs, Sorted).

item_weight(item(_Topic, Level, _Title, _URL), Weight) :-
    level_weight(Level, Weight).

% Утилиты
all_roles(Roles) :- setof(Role, Topics^role_topics(Role, Topics), Roles).
all_topics(Topics) :- setof(Topic, L^T^U^Title^URL^(material(Topic, L, Title, URL)), Topics).
