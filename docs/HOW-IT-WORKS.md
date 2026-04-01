# ai-harness — Как это всё работает

> Один документ, который объясняет всё. Читай сверху вниз.

---

## Что это такое

ai-harness — CLI-инструмент, который за 30 секунд превращает любой проект в AI-ready. Одна команда — и у тебя настроен Claude Code (+ Cursor, Codex, Gemini, Aider) с правилами, защитой, скиллами и оркестрацией.

```bash
harness install .
```

---

## Как устроена система (3 слоя)

```
┌─────────────────────────────────────────────────────────────┐
│  СЛОЙ 1: ЗАЩИТА (работает автоматически, ты не думаешь)     │
│                                                              │
│  24 hooks: блокируют опасное, напоминают про тесты,          │
│  подсказывают workflow, сканируют на секреты                  │
│  → ты просто работаешь, система страхует                     │
├─────────────────────────────────────────────────────────────┤
│  СЛОЙ 2: НАВЫКИ (ты вызываешь когда нужно)                  │
│                                                              │
│  24 skills: /plan, /test, /commit, /review, /spec,           │
│  /api-design, /backend, /frontend, /e2e-testing и др.        │
│  → Claude знает когда какой использовать                     │
├─────────────────────────────────────────────────────────────┤
│  СЛОЙ 3: ОРКЕСТРАЦИЯ (для сложных задач)                    │
│                                                              │
│  orchestrate.sh: разбивает задачу на части, раздаёт          │
│  моделям, проверяет результат, мержит                        │
│  → используешь для задач >2 часов                            │
└─────────────────────────────────────────────────────────────┘
```

---

## Ежедневная работа (5 команд)

Ты используешь **только эти 5 команд** в 95% случаев:

| Команда | Когда | Что делает |
|---------|-------|-----------|
| `/plan` | Перед любой задачей >30 мин | Claude изучает код, предлагает подход, ты утверждаешь |
| `/test` | Перед написанием кода | Пишет тесты ПЕРВЫМ (Iron Law), потом ты реализуешь |
| `/commit` | Когда готов сохранить | Запускает quality gates, форматирует сообщение |
| `/review` | Хочешь второе мнение | Проверяет безопасность, качество, производительность |
| `/consult` | Большое решение | Анализ с нескольких точек зрения |

---

## Какой workflow выбрать (по размеру задачи)

```
Баг-фикс (< 30 мин):
  /debug → пофиксил → /test → /commit

Небольшая задача (30 мин — 2 часа):
  /plan → пишешь код → /test → /commit

Фича (2 — 8 часов):
  /spec → /plan → пишешь код → /review → /commit → /pr

Большая фича (> 8 часов):
  /consult → /spec → orchestrate.sh → /review → /pr
```

**Хук `scale-adaptive` подскажет** — если ты правишь 5+ файлов без плана, он напомнит про /plan. Если 8+ файлов — посоветует /spec.

---

## Что делает каждый skill

### Workflow skills (19 штук — процесс разработки)

| Skill | Для чего | Пример |
|-------|---------|--------|
| `/plan` | Спланировать перед кодингом | `/plan добавить авторизацию` |
| `/spec` | Написать спеку для фичи >1ч | `/spec real-time-notifications` |
| `/test` | Написать тесты (TDD) | `/test src/auth/service.ts` |
| `/commit` | Закоммитить с проверками | `/commit` |
| `/review` | Ревью кода | `/review` |
| `/audit` | Проверить что код = спека | `/audit docs/features/auth.md` |
| `/debug` | Отладка бага | `/debug TypeError in login` |
| `/refactor` | Рефакторинг без изменения поведения | `/refactor extract useAuth hook` |
| `/deploy` | Деплой (staging/prod) | `/deploy staging` |
| `/pr` | Создать Pull Request | `/pr` |
| `/docs` | Обновить документацию | `/docs` |
| `/component` | Создать UI компонент | `/component UserCard` |
| `/orchestrate` | Мульти-модельная оркестрация | `/orchestrate "big task"` |
| `/consult` | Мнение нескольких моделей | `/consult "нужен ли Redis?"` |
| `/autoresearch` | Замерить и оптимизировать | `/autoresearch bundle size` |
| `/gardener` | Фоновый скан качества | `/gardener` |
| `/learn` | Записать урок/паттерн | `/learn "Zod schemas shared"` |
| `/chub` | Загрузить API-доки перед кодингом | `/chub stripe` |
| `/codemap-updater` | Обновить карту кодовой базы | `/codemap-updater` |

### Knowledge skills (5 штук — паттерны кодирования)

Эти skills не про процесс, а про **как правильно писать код**:

| Skill | Для чего | Когда использовать |
|-------|---------|-------------------|
| `/api-design` | REST API паттерны | Проектируешь эндпоинты, pagination, error codes |
| `/backend` | Backend архитектура | Repository/Service/Controller, кэширование, N+1 |
| `/frontend` | React/Next.js паттерны | State management, data fetching, формы, перф |
| `/e2e-testing` | Playwright E2E тесты | Page Object Model, flaky tests, CI интеграция |
| `/deep-research` | Глубокое исследование | Нужен отчёт по теме с источниками |

---

## Что делают hooks (автоматическая защита)

Ты их **не вызываешь** — они работают на каждую операцию:

### Блокируют опасное (ты не можешь это сделать)
- `rm -rf`, `git push --force`, `git reset --hard`
- Секреты в коде (API ключи, пароли, токены)
- `--no-verify` на git командах
- Изменение конфигов линтера/форматтера

### Предупреждают (можешь продолжить, но подумай)
- Правишь код без тестов → "TDD Guard: нет теста для этого файла"
- 5+ файлов без плана → "Consider /plan"
- 8+ файлов → "Это feature-size задача, рекомендую /spec"
- Контекст 50%+ → "Consider /compact"
- `it.skip`, `.only` в тестах → "Test tampering detected"

### Мониторят (записывают для аналитики)
- Логируют использование инструментов
- Трекают стоимость сессии
- Сохраняют состояние сессии для следующей
- Governance audit trail для security-событий

---

## Оркестратор (для больших задач)

Когда задача слишком большая для одного сеанса:

```bash
# Базовый запуск
./scripts/orchestrate.sh --preset balanced "Рефакторинг модуля авторизации"

# Только план, без выполнения
./scripts/orchestrate.sh --dry-run "задача"

# Конкурирующие решения (3 подхода, выбрать лучший)
./scripts/orchestrate.sh --race 3 "задача"

# Принудительно один агент (для последовательных задач)
./scripts/orchestrate.sh --single-agent "задача"

# Изолированное выполнение (без сети, для untrusted кода)
./scripts/orchestrate.sh --isolated "Review PR #123"
```

### Пресеты

| Пресет | Brain | Hands | Когда |
|--------|-------|-------|-------|
| `economy` | Haiku | Ollama, Haiku | Экономия, простые задачи |
| `balanced` | Sonnet | Sonnet, Haiku | По умолчанию |
| `quality` | Opus | Sonnet, Haiku | Максимум качества |
| `inverted` | Sonnet | Opus | Сложная реализация (+31% по research) |
| `speed` | Sonnet | Sonnet, Haiku, Gemini | Максимум скорости |
| `critical` | Opus | Sonnet | Безопасность, ручная проверка |

### Авто-роутинг (сам решает как делать)

Оркестратор **автоматически** выбирает подход:
- **Последовательная задача** → single-agent (мульти-агент ухудшает на -70%)
- **Параллелизуемая** → разбивает на подзадачи (+80% прирост)
- **Неясно как решать** → race mode (3 подхода, лучший побеждает)

---

## Тиры (сколько инструментов установить)

```bash
harness install --tier L1 .    # Минимум: CLAUDE.md + конфиг
harness install .              # L2 по умолчанию: + skills, hooks, rules
harness install --tier L3 .    # + оркестратор
harness install --tier L4 .    # + все агенты, CI, линтеры
harness install --tier L5 .    # + Ruflo swarm (экспериментально)
```

**Начни с L2** (по умолчанию). Переходи на L3 когда понадобится оркестрация.

---

## Профили (какие skills ставить)

```bash
harness install --profile api .        # Backend: + api-design, backend
harness install --profile web .        # Frontend: + frontend, e2e-testing
harness install --profile fullstack .  # Всё (по умолчанию)
harness install --profile data .       # Data science: + backend, deep-research
```

Core skills (commit, test, plan, review, debug...) ставятся **всегда**. Профиль фильтрует только knowledge skills.

---

## Promptfoo (тестирование промптов)

**Зачем:** promptfoo проверяет что наши промпты (brain.txt, hand-*.txt) работают правильно. Это как unit-тесты, но для AI промптов.

**Когда использовать:**
- Изменил промпт оркестратора → запусти eval чтобы убедиться что не сломал
- Хочешь сравнить качество между моделями → promptfoo покажет таблицу
- Red-team: проверить что промпты не ведут к unsafe behavior

```bash
# Запустить все тесты промптов
npx promptfoo eval

# Открыть дашборд с результатами
npx promptfoo view

# Конфиг: promptfooconfig.yaml в корне проекта
```

**Ты НЕ обязан** это запускать каждый день. Это инструмент для тех, кто меняет промпты оркестратора.

---

## Overrides (свои расширения)

Хочешь добавить свой skill, hook или правило без форка:

```
~/Downloads/ai-harness/overrides/
├── skills/django/SKILL.md       # Свой skill → /django
├── hooks/pre-tool-use/my.sh     # Свой hook
└── rules/my-team-rules.md       # Свои правила
```

При `harness install` overrides копируются поверх стандартных файлов.

---

## Isolation (изоляция выполнения)

Для untrusted кода или race mode:

```bash
# Принудительно
./scripts/orchestrate.sh --isolated "Review PR from fork"

# Авто-активируется когда:
# - Race mode (каждый racer в sandbox)
# - HOOK_PROFILE=strict
# - Задача типа "security"
# - В описании: "untrusted", "PR review", "external code"
```

**Что изолируется:** сеть заблокирована (кроме localhost), файловая система ограничена папкой проекта + /tmp.

---

## Чего НЕ нужно делать

- **Не нужно** читать все 5 доков — этот документ покрывает всё
- **Не нужно** помнить все 24 skills — hooks подскажут когда какой нужен
- **Не нужно** настраивать hooks — они работают из коробки
- **Не нужно** запускать promptfoo — если ты не меняешь промпты оркестратора
- **Не нужно** использовать L3+ — если задачи помещаются в один сеанс Claude

---

## Быстрый старт (30 секунд)

```bash
# 1. Установи
alias harness=~/Downloads/ai-harness/harness.sh
cd ~/my-project
harness install .

# 2. Работай
# Claude сам подскажет какие skills использовать.
# Hooks автоматически защитят от ошибок.
# Когда задача большая — используй оркестратор.
```
