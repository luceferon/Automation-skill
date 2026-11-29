# Установка — Global AI Development Toolkit for Trae

Тулкит состоит из четырёх частей: **agents** (8), **commands** (6), **skills** (19) и
опциональных **MCP-серверов** (3). Устанавливается в глобальную конфигурацию Trae, поэтому
доступен в каждом рабочем пространстве.

- [Требования](#требования)
- [Установка на Windows](#установка-на-windows)
- [Установка на macOS / Linux / WSL](#установка-на-macos--linux--wsl)
- [Ручная установка](#ручная-установка)
- [Настройка MCP](#настройка-mcp)
- [Проверка установки](#проверка-установки)
- [Обновление](#обновление)
- [Удаление](#удаление)
- [Решение проблем](#решение-проблем)

---

## Требования

| Компонент | Нужен для | Проверка |
| --- | --- | --- |
| **Trae IDE** | самого тулкита | — |
| **PowerShell 5+** (Windows) или **bash** (macOS/Linux) | установочного скрипта | — |
| **Node.js ≥ 18** (`npx`) | MCP `sequential-thinking` | `npx --version` |
| **uv** (`uvx`) | MCP `fetch`, `git` | `uvx --version` |

Сами агенты, команды и скиллы — это обычные markdown-файлы, для них ничего кроме Trae не нужно.
`npx` и `uvx` требуются **только** для опциональных MCP-серверов.

Пути по умолчанию:

| Что | Где |
| --- | --- |
| Глобальная конфигурация Trae | `~/.trae/` (`%USERPROFILE%\.trae` на Windows) |
| Данные пользователя Trae (MCP) | `%APPDATA%\Trae\User\mcp.json` (Windows) / `~/.config/Trae/User/mcp.json` (Linux) / `~/Library/Application Support/Trae/User/mcp.json` (macOS) |

---

## Установка на Windows

Из корня репозитория (папка, где лежат `agents/`, `commands/`, `skills/`):

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1
```

Установить в другое место или перезаписать существующие файлы:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1 -TraeHome "C:\Users\me\.trae" -Force
```

Параметры скрипта:

| Параметр | По умолчанию | Описание |
| --- | --- | --- |
| `-TraeHome` | `%USERPROFILE%\.trae` | Каталог глобальной конфигурации Trae |
| `-Force` | выключено | Перезаписывать уже существующие файлы |

По умолчанию существующие файлы **не** перезаписываются — они помечаются как `skip`.

---

## Установка на macOS / Linux / WSL

Из корня репозитория:

```bash
bash scripts/install.sh
```

Свои путь и режим перезаписи — через переменные окружения:

```bash
TRAE_HOME="$HOME/.trae" FORCE=1 bash scripts/install.sh
```

Сделать скрипт исполняемым (по желанию):

```bash
chmod +x scripts/install.sh
./scripts/install.sh
```

---

## Ручная установка

Если не хотите запускать скрипты, скопируйте папки вручную:

1. **Агенты** — `agents/*.md` → `~/.trae/agents/`
2. **Команды** — `commands/*.md` → `~/.trae/commands/`
3. **Скиллы** — целиком папки `skills/<name>/` (включая `references/`) → `~/.trae/skills/<name>/`

Пример для Windows PowerShell:

```powershell
Copy-Item .\agents\*.md  "$env:USERPROFILE\.trae\agents\"  -Force
Copy-Item .\commands\*.md "$env:USERPROFILE\.trae\commands\" -Force
Copy-Item .\skills\*      "$env:USERPROFILE\.trae\skills\"  -Recurse -Force
```

Пример для bash:

```bash
cp -R agents/.   "$HOME/.trae/agents/"
cp -R commands/. "$HOME/.trae/commands/"
cp -R skills/.   "$HOME/.trae/skills/"
```

---

## Настройка MCP

Файл [mcp/mcp.fragment.json](mcp/mcp.fragment.json) содержит три рекомендованных сервера.
Их нужно **влить** в секцию `mcpServers` вашего файла `mcp.json` Trae.

1. Найдите файл конфигурации MCP:
   - Windows: `%APPDATA%\Trae\User\mcp.json`
   - macOS: `~/Library/Application Support/Trae/User/mcp.json`
   - Linux: `~/.config/Trae/User/mcp.json`

2. Откройте его и добавьте содержимое `mcpServers` из фрагмента к существующему объекту
   `mcpServers` (не заменяйте файл целиком — там уже могут быть ваши серверы).

Результат — три новые записи:

```json
{
  "mcpServers": {
    "sequential-thinking": {
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-sequential-thinking"],
      "env": {}
    },
    "fetch": {
      "command": "uvx",
      "args": ["mcp-server-fetch"],
      "env": {}
    },
    "git": {
      "command": "uvx",
      "args": ["mcp-server-git", "--repository", "D:/project"],
      "env": {}
    }
  }
}
```

> Замените `D:/project` в сервере `git` на путь к вашему репозиторию. Либо удалите MCP `git`,
> если он не нужен.

3. Перезапустите Trae (или перезагрузите окно). MCP-серверы подключатся автоматически.

**Необязательно, но полезно:** держите подключёнными **Memory** (durable-граф фактов между
сессиями), **File Context Server** (кэш файлов — экономия токенов) и **Filesystem**. Их можно
добавить через галерею MCP в Trae.

---

## Проверка установки

1. **Файлы на месте.** Убедитесь, что появились каталоги:

   ```text
   ~/.trae/agents/     -> lead-developer.md и ещё 7 агентов
   ~/.trae/commands/   -> aidt.md и aidt-*.md (6 файлов)
   ~/.trae/skills/     -> 19 папок, у каждой SKILL.md
   ```

   Быстрая проверка (PowerShell):

   ```powershell
   Get-ChildItem "$env:USERPROFILE\.trae\skills" -Directory | Select-Object Name
   Get-ChildItem "$env:USERPROFILE\.trae\agents" -Filter *.md | Where-Object Name -in @(
     'lead-developer.md','senior-software-engineer.md','software-architect.md','code-auditor.md',
     'qa-test-engineer.md','ui-ux-designer.md','technical-writer.md','presentation-designer.md')
   ```

2. **Команда видна.** Перезагрузите окно Trae и в палитре команд введите `/aidt` — она должна
   появиться в списке.

3. **Запуск.** Выполните `/aidt` и опишите тестовую задачу. Lead Developer должен: загрузить
   память → задать уточняющие вопросы → выдать план.

---

## Обновление

Повторите установку с флагом перезаписи:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install.ps1 -Force
```

```bash
FORCE=1 bash scripts/install.sh
```

Затем перезагрузите окно Trae.

---

## Удаление

Удалите установленные файлы из глобальной конфигурации:

```powershell
# Windows PowerShell
$t = "$env:USERPROFILE\.trae"
Remove-Item "$t\agents\lead-developer.md","$t\agents\senior-software-engineer.md",`
  "$t\agents\software-architect.md","$t\agents\code-auditor.md","$t\agents\qa-test-engineer.md",`
  "$t\agents\ui-ux-designer.md","$t\agents\technical-writer.md","$t\agents\presentation-designer.md" -ErrorAction SilentlyContinue
Remove-Item "$t\commands\aidt.md","$t\commands\aidt-dev.md","$t\commands\aidt-audit.md",`
  "$t\commands\aidt-hunt.md","$t\commands\aidt-optimize.md","$t\commands\aidt-present.md" -ErrorAction SilentlyContinue
```

```bash
# bash
T="$HOME/.trae"
rm -f "$T"/agents/{lead-developer,senior-software-engineer,software-architect,code-auditor,qa-test-engineer,ui-ux-designer,technical-writer,presentation-designer}.md
rm -f "$T"/commands/{aidt,aidt-dev,aidt-audit,aidt-hunt,aidt-optimize,aidt-present}.md
rm -rf "$T"/skills/{toolkit-memory,ai-dev-toolkit,superpowers-brainstorm,superpowers-tdd,superpowers-code-review,spec-driven-development,grill-me,reuse-first,security-audit,bug-hunting,codebase-graph,ui-design-intelligence,vercel-react-patterns,vercel-nextjs-patterns,diagram-design,docs-pptx,docs-docx,docs-pdf,docs-xlsx}
```

Опционально удалите MCP-записи `sequential-thinking`, `fetch`, `git` из `mcp.json`.

Папку `.aidt/` в ваших проектах удаляйте отдельно — она содержит память тулкита по конкретному проекту.

---

## Решение проблем

| Симптом | Причина / решение |
| --- | --- |
| Команда `/aidt` не появляется | Перезагрузите окно Trae. Проверьте, что `aidt.md` лежит в `~/.trae/commands/`. |
| Скилл не активируется | Убедитесь, что это папка с файлом `SKILL.md` внутри: `~/.trae/skills/<name>/SKILL.md`. |
| MCP-сервер не поднимается | Проверьте `npx --version` и `uvx --version`. Перезапустите Trae. Посмотрите логи MCP. |
| Установщик пишет `skip` | Файлы уже есть. Запустите с `-Force` / `FORCE=1`, чтобы перезаписать. |
| Скилл `git` указывает не туда | Замените `D:/project` в `mcp.json` на путь к вашему репозиторию. |
| Trae не видит глобальные скиллы | Проверьте, что путь `~/.trae` совпадает с настройкой `dataFolderName` вашей сборки Trae. |
