# Changelog

Формат основан на [Keep a Changelog](https://keepachangelog.com/ru/1.1.0/),
версии — по [Semantic Versioning](https://semver.org/lang/ru/).

## [1.0.1] — 2026-11-29

### Исправлено

- **Память проекта не создавалась по завершении задачи** — из-за этого следующая сессия
  заново изучала проект и расходовала токены. Запись памяти переведена в **обязательный
  блокирующий гейт** (MEMORY PERSIST gate): задача не считается завершённой, пока не записан
  `.aidt/` (`PROJECT-CONTEXT.md`, `STATE.md`, `DECISIONS.md`, `AUDIT.md`, `CHANGELOG-AI.md`, `sessions/`).
- **Добавлен авто-бутстрап памяти** на первом запуске в проекте: `.aidt/PROJECT-CONTEXT.md` и
  `.aidt/STATE.md` создаются автоматически, без ожидания подтверждения и без второго запуска.
- Уточнено соотношение режима «analysis-only» и записи памяти: read-only защищает **исходники
  проекта**, но `.aidt/` всё равно пишется (либо в fallback `~/.trae/memory/<project-slug>/`).

### Изменено

- `commands/aidt.md`:persist-шаг стал обязательным финальным гейтом; в отчёт добавлена строка `Memory:`.
- `skills/ai-dev-toolkit/SKILL.md` и `references/workflows.md`: гейт памяти добавлен в обязательные,
  обновлены workflow, output format и anti-patterns.
- `skills/toolkit-memory/SKILL.md`: убрано «создаётся лениво / по подтверждению», добавлен
  end-of-task чек-лист и раздел про write scope.
- `README.md`: гейт памяти и авто-бутстрап вынесены в раздел о памяти.

## [1.0.0] — 2026-11-29

Первый публичный релиз **Global AI Development Toolkit for Trae**.

### Добавлено

- **Единый главный агент** `lead-developer` (opus) — оркестратор: выбирает режим, уточняет,
  планирует, диспетчеризует агентов, держит гейты и ведёт память. Единственная точка входа.
- **7 специализированных агентов:**
  - `senior-software-engineer` — разработка, фиксы, рефакторинг, TDD.
  - `software-architect` — архитектура, структура, взаимосвязи, узкие места.
  - `code-auditor` — независимый аудит кода (Fresh-Eyes), находки с severity и file:line.
  - `qa-test-engineer` — тесты, воспроизведение багов, baseline и бенчмарки.
  - `ui-ux-designer` — интерфейс, адаптивность, доступность.
  - `technical-writer` — README, инструкции, спецификации, changelog.
  - `presentation-designer` — структура и визуальная система презентаций.
- **5 рабочих режимов:** Development, Deep Audit, Bug Hunting, Optimization, Presentation.
- **Единая команда** `/aidt` и 5 режимных обёрток: `/aidt-dev`, `/aidt-audit`, `/aidt-hunt`,
  `/aidt-optimize`, `/aidt-present`.
- **19 скиллов:**
  - Оркестрация: `ai-dev-toolkit`, `toolkit-memory`.
  - Методология: `superpowers-brainstorm`, `superpowers-tdd`, `superpowers-code-review`,
    `spec-driven-development`, `grill-me`.
  - Аудит и анализ: `reuse-first`, `security-audit`, `bug-hunting`, `codebase-graph`.
  - Фронтенд и дизайн: `ui-design-intelligence`, `vercel-react-patterns`,
    `vercel-nextjs-patterns`, `diagram-design`.
  - Офисные документы: `docs-pptx`, `docs-docx`, `docs-pdf`, `docs-xlsx`.
- **Справочники оркестратора:** `modes.md`, `workflows.md`, `agent-matrix.md`, `sources.md`
  (провенанс и лицензии всех исходных проектов).
- **Протокол памяти `.aidt/`** с ограниченными по размеру файлами для экономии токенов
  (`PROJECT-CONTEXT.md`, `STATE.md`, `DECISIONS.md`, `AUDIT.md`, `CHANGELOG-AI.md`, `sessions/`).
- **Обязательные гейты качества:** независимый аудит после каждого крупного изменения,
  security-аудит для чувствительных диффов, автотесты после каждого фикса, синхронизация доков,
  проверка презентации.
- **Рекомендованные MCP-серверы:** `sequential-thinking`, `fetch`, `git`
  (фрагмент `mcp/mcp.fragment.json`).
- **Установочные скрипты:** `scripts/install.ps1` (Windows), `scripts/install.sh` (macOS/Linux/WSL).
- **Документация:** `README.md`, `INSTALL.md`, `CHANGELOG.md`, `LICENSE` (MIT).

### Источники вдохновения

Идеи и паттерны адаптированы (в виде оригинальной переработки, без дословного копирования) из:
obra/superpowers (MIT), DietrichGebert/ponytail, nextlevelbuilder/ui-ux-pro-max-skill,
trailofbits/skills (CC BY-SA 4.0), addyosmani/agent-skills, anthropics/skills (Apache-2.0),
mattpocock/skills, Graphify-Labs/graphify, elementalsouls/Claude-BugHunter,
vercel-labs/agent-skills, cathrynlavery/diagram-design. Полные детали — в
[skills/ai-dev-toolkit/references/sources.md](skills/ai-dev-toolkit/references/sources.md).
