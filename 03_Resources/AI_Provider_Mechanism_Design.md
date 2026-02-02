# AI Provider 机制设计方案 (修正版)

本方案旨在为 Claudesidian 引入多 AI 引擎支持，允许用户在 Claude Code、Gemini CLI 等工具之间切换。

## 1. 核心目标
- **解耦 AI 引擎**：将上层工作流与底层 AI CLI 工具解耦。
- **轻量级实现**：无需构建链，基于 Shell 脚本和 JSON 配置实现。
- **职责清晰**：依赖各 CLI 自身的认证机制，项目仅负责路由和 Prompt 模板提供。

## 2. 配置规范 (`.claude/ai_provider.json`)

```json
{
  "active_provider": "claude",
  "providers": {
    "claude": {
      "cli": "claude",
      "resume_flag": "--resume"
    },
    "gemini": {
      "cli": "gemini",
      "resume_flag": ""
    }
  }
}
```

## 3. 架构组件设计

### A. 路由脚本 (`.scripts/route-provider.sh`)
负责根据配置启动对应的 CLI。
```bash
PROVIDER=$(jq -r '.active_provider' .claude/ai_provider.json)
CLI=$(jq -r ".providers.$PROVIDER.cli" .claude/ai_provider.json)
RESUME=$(jq -r ".providers.$PROVIDER.resume_flag" .claude/ai_provider.json)

if [ -n "$RESUME" ]; then
    $CLI $RESUME 2>/dev/null || $CLI
else
    $CLI
fi
```

### B. 统一入口变更
修改别名，从硬编码 `claude` 转向调用路由脚本。依赖 `jq` 进行配置解析。

### C. 通用 Prompt 模板库 (`06_Metadata/Agents/`)
由于非 Claude 引擎无法自动加载斜杠命令，提供一组纯文本 Markdown 模板供用户手动粘贴使用。
- 去掉 YAML Header。
- 去掉 Claude Code 专属语法。

## 4. 实施路线图

1. **第一阶段：配置与路由**
   - 创建 `.claude/ai_provider.json`。
   - 实现 `.scripts/route-provider.sh`。

2. **第二阶段：指令库建立**
   - 在 `06_Metadata/Agents/` 建立纯文本 Prompt 库。

3. **第三阶段：入口更新**
   - 更新 `/install-claudesidian-command` 指向路由脚本。