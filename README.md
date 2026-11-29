# Global AI Development Toolkit for Trae

Набор **Skills**, **Agents**, **Commands** и **MCP-серверов** для [Trae IDE](https://trae.ai),
который превращает IDE в управляемую команду разработки: единый главный агент **Lead Developer**
ведёт задачу от уточнения до готового результата, привлекая 7 специализированных агентов и
19 скиллов, с обязательным независимым аудитом кода, автотестами, генерацией документации и
профессиональными презентациями.

> **Одной командой.** Вызовите `/aidt`, выберите режим, опишите задачу — дальше система пошагово,
> с уточнениями на реальных точках принятия решений, выполнит всю работу.

Вдохновлено и адаптировано по мотивам открытых проектов **Superpowers**, **Matt Pocock Skills**,
**Addy Osmani Agent Skills**, **Graphify**, **Ponytail**, **UI UX Pro Max**, **Vercel Agent Skills**
(React, Next.js), **Trail of Bits Skills**, **Claude BugHunter**, **Anthropic Skills**
(PPTX/DOCX/PDF/XLSX) и **Diagram Design**. Провенанс и лицензии — в
[references/sources.md](skills/ai-dev-toolkit/references/sources.md).

---

## Быстрый старт

### 1. Установка

```powershell
# Windows (PowerShell)
powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1
```

```bash
# macOS / Linux / WSL
bash scripts/install.sh
```

Скрипты копируют `agents/`, `commands/` и `skills/` в глобальную конфигурацию Trae (`~/.trae`),
поэтому инструменты доступны в любом рабочем пространстве. Подробно — в [INSTALL.md](INSTALL.md).

### 2. Запуск

Перезагрузите окно Trae и вызовите единую точку входа:

```text
/aidt
```

или сразу с режимом:

```text
/aidt development сделай модуль экспорта заказов в CSV
/aidt deep-audit оцени весь проект
/aidt hunt кнопка «Сохранить» не срабатывает
/aidt optimize список грузится медленно
/aidt present сделай презентацию по README
```

Дальше Lead Developer: загрузит память проекта → задаст 1–3 уточняющих вопроса → составит план →
**остановится на подтверждении плана (GATE 1)** → выполнит пайплайн режима → прогонит обязательные
гейты качества → сохранит состояние в память.

---

## Режимы работы

| Режим | Алиасы | Команда | Что делает | Итоговый артефакт |
| --- | --- | --- | --- | --- |
| **Development** | `dev`, `development` | `/aidt-dev` | Разрабатывает функцию от начала до конца | рабочий код + тесты + аудит |
| **Deep Audit** | `audit`, `deep-audit` | `/aidt-audit` | Глубокий аудит проекта (только чтение) | приоритизированный отчёт `AUDIT.md` |
| **Bug Hunting** | `hunt`, `bug` | `/aidt-hunt` | Воспроизводит, локализует и чинит баг | первопричина + верифицированный фикс + регрессионный тест |
| **Optimization** | `optimize`, `optimization` | `/aidt-optimize` | Ускоряет/облегчает код без регрессий | метрики «до/после» |
| **Presentation** | `present`, `presentation` | `/aidt-present` | Собирает источники и строит презентацию | `.pptx` + структура + схемы |

Полное описание пайплайнов (фазы, порядок диспетчеризации, критерии выхода, примеры) —
в [modes.md](skills/ai-dev-toolkit/references/modes.md).

---

## 8 специализированных агентов

| Агент | Модель | Роль |
| --- | --- | --- |
| [`lead-developer`](agents/lead-developer.md) | opus | **Главный оркестратор.** Принимает задачу, выбирает режим, уточняет, планирует, диспетчеризует агентов, держит гейты, ведёт память. Единственная точка входа `/aidt`. |
| [`senior-software-engineer`](agents/senior-software-engineer.md) | sonnet | **Разработка.** Реализует функциональность, чинит баги, рефакторит, работает по TDD, переиспользует существующее. |
| [`software-architect`](agents/software-architect.md) | opus | **Архитектура.** Проектирует системы и карты существующих, анализирует компромиссы, находит узкие места. |
| [`code-auditor`](agents/code-auditor.md) | opus | **Независимый аудит.** Ревью корректности и качества по принципу Fresh-Eyes, находки с severity и file:line. |
| [`qa-test-engineer`](agents/qa-test-engineer.md) | sonnet | **QA / тесты.** Воспроизводит баги, пишет и расширяет тесты, снимает baseline, бенчмарки, регрессии. |
| [`ui-ux-designer`](agents/ui-ux-designer.md) | sonnet | **UI/UX.** Взаимодействие, сетка, отступы, контраст, доступность для интерфейсов и слайдов. |
| [`technical-writer`](agents/technical-writer.md) | sonnet | **Документация.** README, инструкции, спецификации, changelog, синхронизация доков с поведением. |
| [`presentation-designer`](agents/presentation-designer.md) | sonnet | **Презентации.** Структура деки, визуальная система, графики и схемы, подготовка PPTX. |

Матрица агентов с правами инструментов и матрицей диспетчеризации —
в [agent-matrix.md](skills/ai-dev-toolkit/references/agent-matrix.md).

---

## Skills

`ai-dev-toolkit` — мастер-оркестратор, который связывает режимы, агентов и гейты.

| Скилл | Назначение |
| --- | --- |
| [`ai-dev-toolkit`](skills/ai-dev-toolkit/SKILL.md) | Оркестратор (Lead Developer): 5 режимов, диспетчеризация агентов, обязательные гейты, протокол памяти. |
| [`toolkit-memory`](skills/toolkit-memory/SKILL.md) | Протокол памяти `.aidt/` и экономии токенов: загрузка/сохранение ограниченного контекста проекта. |

**Методология**

| Скилл | Назначение |
| --- | --- |
| [`superpowers-brainstorm`](skills/superpowers-brainstorm/SKILL.md) | Коллаборативный брейншторм: превращает идею в утверждённый дизайн-док до кода (один вопрос за ход). |
| [`superpowers-tdd`](skills/superpowers-tdd/SKILL.md) | Строгий цикл RED → GREEN → REFACTOR. |
| [`superpowers-code-review`](skills/superpowers-code-review/SKILL.md) | Код-ревью по 5 осям с таксономией серьёзности и вердиктом approve/block. |
| [`spec-driven-development`](skills/spec-driven-development/SKILL.md) | Жизненный цикл /spec → /plan → /build → /test → /review → /ship. |
| [`grill-me`](skills/grill-me/SKILL.md) | «Допрос» плана/идеи: вскрывает слабые допущения и сценарии отказа. |

**Аудит и анализ**

| Скилл | Назначение |
| --- | --- |
| [`reuse-first`](skills/reuse-first/SKILL.md) | Перед новым кодом проверяет, нет ли готового решения — против дублирования. |
| [`security-audit`](skills/security-audit/SKILL.md) | Исследование безопасности по OWASP Top 10 / CWE Top 25, оценка серьёзности, фикс и верификация. |
| [`bug-hunting`](skills/bug-hunting/SKILL.md) | Систематическая охота на баги: repro → isolate → hypothesis → fix → regression → verify. |
| [`codebase-graph`](skills/codebase-graph/SKILL.md) | Лёгкий граф знаний по кодовой базе (кто вызывает, где используется, зависимости), экономит токены. |

**Фронтенд и дизайн**

| Скилл | Назначение |
| --- | --- |
| [`ui-design-intelligence`](skills/ui-design-intelligence/SKILL.md) | Цельная UI-дизайн-система: стиль, палитра, типографика, токены, UX/a11y-чеклист. |
| [`vercel-react-patterns`](skills/vercel-react-patterns/SKILL.md) | 58 правил React: хуки, реконсиляция, data fetching, виртуализация, бандл, a11y. |
| [`vercel-nextjs-patterns`](skills/vercel-nextjs-patterns/SKILL.md) | Next.js App Router: server/client, кэш и ревалидация, стриминг, CWV, edge/node. |
| [`diagram-design`](skills/diagram-design/SKILL.md) | Диаграммы редакционного качества как HTML+SVG с экспортом в PNG/SVG. |

**Офисные документы**

| Скилл | Назначение |
| --- | --- |
| [`docs-pptx`](skills/docs-pptx/SKILL.md) | PowerPoint (.pptx) через python-pptx и правку OOXML: мастер-темы, заметки, диаграммы. |
| [`docs-docx`](skills/docs-docx/SKILL.md) | Word (.docx): стили, списки, таблицы, изображения, TOC, колонтитулы. |
| [`docs-pdf`](skills/docs-pdf/SKILL.md) | PDF: извлечение текста/таблиц, заполнение форм, генерация, объединение, водяные знаки. |
| [`docs-xlsx`](skills/docs-xlsx/SKILL.md) | Excel (.xlsx): листы, формулы, форматирование, диаграммы, чтение и анализ. |

---

## Commands

| Команда | Описание |
| --- | --- |
| `/aidt` | Единая точка входа. Без режима — спросит его через диалог. |
| `/aidt-dev` | Development mode. |
| `/aidt-audit` | Deep Audit mode. |
| `/aidt-hunt` | Bug Hunting mode. |
| `/aidt-optimize` | Optimization mode. |
| `/aidt-present` | Presentation mode. |

---

## Обязательные гейты качества

Эти проверки применяются автоматически в каждом режиме, изменяющем код:

- **Запись памяти перед «done»** (MEMORY PERSIST gate). Задача не считается завершённой, пока
  не записан `.aidt/`: на первом запуске создаётся `PROJECT-CONTEXT.md`, далее обновляется `STATE.md`,
  дописываются решения и changelog. Это защищает от повторного изучения проекта и лишних токенов.
  Analysis-only режимы не трогают исходники проекта, но `.aidt/` всё равно пишется (или в fallback).
- **Независимый аудит** (`code-auditor`) после каждого крупного изменения. Действует правило
  **Fresh-Eyes**: аудитор никогда не является автором кода.
- **Security-аудит** (`security-audit`) для диффов, затрагивающих auth, пользовательский ввод,
  запросы, файловые пути, внешние вызовы, криптографию или секреты.
- **Автотестирование** (`qa-test-engineer`) после каждого фикса; репро-тест остаётся как постоянный
  регрессионный тест.
- **Синхронизация документации** (`technical-writer`) — фича без обновлённых доков не считается готовой.
- **Проверка презентации** — дека собирается только после утверждения структуры.

Находки уровней Critical/High блокируют статус «готово» до устранения и повторного аудита.

---

## Память и экономия токенов

Скилл `toolkit-memory` хранит **ограниченный** контекст проекта в папке `.aidt/` в корне репозитория.
Запись памяти — **обязательный блокирующий гейт**: задача не завершается, пока `.aidt/` не записан.
На первом запуске в проекте память создаётся автоматически (bootstrap `PROJECT-CONTEXT.md` + `STATE.md`),
поэтому проект никогда не изучается с нуля дважды.

| Файл | Назначение | Лимит |
| --- | --- | --- |
| `PROJECT-CONTEXT.md` | Брифинг проекта: имя, цель, стек, фаза, ограничения | ≤200 слов |
| `STATE.md` | Текущая задача, сделано/дальше, вопросы, режим | ≤200 слов |
| `DECISIONS.md` | Append-only лог решений (ADR-lite) | 1 запись ≤80 слов |
| `AUDIT.md` | Последние находки аудита/безопасности | только последний прогон |
| `CHANGELOG-AI.md` | Видимые пользователю изменения | 1 строка на изменение |
| `sessions/` | Заметки по сессиям | ≤1 страница |

Принципы: загружается **bounded summary ≤150 слов**, а не исходники; один агент — один **bounded brief
≤150 слов**; секреты не сохраняются; факты живут в одном файле. Если репозиторий read-only — запись
идёт в `~/.trae/memory/<project-slug>/` и в Memory MCP. Подробно — в
[toolkit-memory/SKILL.md](skills/toolkit-memory/SKILL.md).

---

## MCP-серверы

Рекомендованные серверы (фрагмент — [mcp/mcp.fragment.json](mcp/mcp.fragment.json)):

| Сервер | Назначение | Требует |
| --- | --- | --- |
| `sequential-thinking` | Пошаговое структурированное рассуждение для сложных задач | `npx` (Node.js) |
| `fetch` | Загрузка веб-страниц как markdown | `uvx` (uv/Python) |
| `git` | Операции с git-репозиторием | `uvx` (uv/Python) |

Опционально полезны: **Memory** (durable-граф фактов), **File Context Server** (кэш файлов для
экономии токенов), **Filesystem**, **context7**, **Chrome DevTools**. Как объединить — в [INSTALL.md](INSTALL.md).

---

## Структура репозитория

```text
Automation/
├── README.md              # этот файл
├── INSTALL.md             # инструкция по установке
├── CHANGELOG.md           # история изменений
├── LICENSE                # лицензия (MIT)
├── agents/                # 8 специализированных агентов
├── commands/              # /aidt и 5 режимных обёрток
├── skills/                # 19 скиллов (каждый в своей папке с SKILL.md)
│   └── ai-dev-toolkit/
│       └── references/    # modes.md, workflows.md, agent-matrix.md, sources.md
├── mcp/
│   └── mcp.fragment.json  # рекомендованные MCP-серверы
└── scripts/
    ├── install.ps1        # установщик для Windows
    └── install.sh         # установщик для macOS/Linux/WSL
```

---

## Лицензия и атрибуция

Код и текст этого тулкита распространяются по лицензии **MIT** (см. [LICENSE](LICENSE)).
Идеи и паттерны адаптированы из открытых проектов; полный провенанс, что именно заимствовано и
условия лицензий — в [references/sources.md](skills/ai-dev-toolkit/references/sources.md).
