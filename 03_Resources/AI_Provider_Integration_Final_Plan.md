# AI Provider 集成最终实施方案 (修正版)

基于对代码库实际状态（无构建链、纯指令驱动）的评估，现确定以下可落地的集成方案。

## 1. 核心架构变更
我们将从“自动化适配”转向“轻量级路由 + 手动 Prompt 模板”的模式，以保持项目零编译、零侵入的特性。

### A. 配置文件：`.claude/ai_provider.json`
用于管理当前的活动引擎及各引擎的启动参数。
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

### B. 路由脚本：`.scripts/route-provider.sh`
核心分发逻辑，负责根据配置启动对应的 CLI 工具。
```bash
#!/bin/bash
# 依赖 jq 进行 JSON 解析
PROVIDER=$(jq -r '.active_provider' .claude/ai_provider.json)
CLI=$(jq -r ".providers.$PROVIDER.cli" .claude/ai_provider.json)
RESUME=$(jq -r ".providers.$PROVIDER.resume_flag" .claude/ai_provider.json)

if [ -n "$RESUME" ]; then
    $CLI $RESUME 2>/dev/null || $CLI
else
    # Gemini CLI 目前不带 resume 标志，直接启动
    $CLI
fi
```

### C. 统一入口变更
修改 [`install-claudesidian-command.md`](.claude/commands/install-claudesidian-command.md) 生成的别名：
- **旧版**：`alias claudesidian='(cd "/path" && (claude --resume || claude))'`
- **新版**：`alias claudesidian='(cd "/path" && bash .scripts/route-provider.sh)'`

---

## 2. Gemini CLI 适配方案

### A. 认证处理
- **原则**：不重复造轮子。依赖 `gemini-cli` 自身的认证机制。
- **设置**：用户需预先安装 `gemini-cli` 并运行一次 `gemini login`。项目脚本不再管理 Token。

### B. 指令适配 (Prompt 模板库)
由于 Gemini CLI 是交互式 REPL，不支持自动加载 `.claude/commands/*.md`，我们将提供纯文本模板。
- **路径**：`06_Metadata/Agents/`
- **用法**：用户在 Gemini 界面中手动复制粘贴对应的模板内容（如 `thinking-partner.md` 的纯文本版）。

---

## 3. 实施步骤

### 步骤 1：基础配置
1. 创建 `.claude/ai_provider.json`。
2. 创建 `.scripts/route-provider.sh` 并赋予执行权限。

### 步骤 2：切换命令
1. 新建 `.claude/commands/set-provider.md`，实现如下逻辑：
   - 接受参数（claude/gemini）。
   - 使用 `jq` 修改 `active_provider` 字段。

### 步骤 3：Prompt 迁移
1. 在 `06_Metadata/Agents/` 下创建：
   - `thinking-partner.md` (已去掉 YAML 和 Claude 语法)
   - `research-assistant.md`
   - `inbox-processor.md`

### 步骤 4：更新别名
1. 运行 `/install-claudesidian-command` 重新生成指向路由脚本的别名。

## 4. 方案优势
- **零风险**：不引入 TypeScript 编译链或复杂的 OAuth 实现。
- **开箱即用**：只要用户安装了对应的 CLI，即可通过 `claudesidian` 统一入口进入。
- **职责清晰**：`.claude/` 负责 Claude 专属配置，`.scripts/` 负责通用路由。