#!/bin/sh
# Dump only the source files relevant to the chat page UI (input bar, message
# list items, tool-call items, chat drawer/session list, chat state and the
# shared UI/theme pieces they use). Kotlin/XML contents are included; other
# relevant files are listed by path only.
#
# Usage: ./scripts/patches/dump-chat-ui.sh <dump-file>

set -eu

if [ "$#" -ne 1 ] || [ -z "$1" ]; then
    printf 'Usage: %s <dump-file>\n' "$0" >&2
    exit 2
fi

# The project root is two levels above this script (scripts/patches/); output
# paths are resolved from the caller's current directory.
ROOT=$(CDPATH= cd "$(dirname "$0")/../.." && pwd -P)
OUTPUT=$1
OUTPUT_DIR=$(dirname "$OUTPUT")
OUTPUT_NAME=$(basename "$OUTPUT")
mkdir -p "$OUTPUT_DIR"
OUTPUT_DIR=$(CDPATH= cd "$OUTPUT_DIR" && pwd -P)
OUTPUT_PATH=$OUTPUT_DIR/$OUTPUT_NAME

if [ -d "$OUTPUT_PATH" ]; then
    printf 'Error: dump output is a directory: %s\n' "$OUTPUT_PATH" >&2
    exit 2
fi

{
    printf '# Project source dump (chat page UI scope)\n'
    printf '# Root: %s\n' "$ROOT"
    printf '# Generated: %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z' 2>/dev/null || date)"
    printf '# Scope: chat page UI — input bar, message list items, tool-call items,\n'
    printf '# chat drawer / session list, chat presentation state, shared core UI/theme\n'
    printf '# pieces they use, chat strings and referenced supporting models.\n'
    printf '# Kotlin (.kt/.kts) and XML files include contents. Other relevant files are listed by path only.\n\n'
    printf '===== CHAT PAGE UI SOURCE FILES =====\n'
} > "$OUTPUT_PATH"

dump_sources() {
    while IFS= read -r relative; do
        [ -n "$relative" ] || continue
        file=$ROOT/$relative
        if [ ! -f "$file" ]; then
            printf 'Warning: missing file skipped: %s\n' "$relative" >&2
            continue
        fi
        [ "$file" = "$OUTPUT_PATH" ] && continue
        {
            printf '\n----- FILE: %s -----\n' "$relative"
            cat "$file"
            printf '\n----- END FILE: %s -----\n' "$relative"
        } >> "$OUTPUT_PATH"
    done
}

# --- Chat presentation state (UI models + view model with message/tool loop state) ---
dump_sources >> "$OUTPUT_PATH" <<'EOF'
app/src/main/java/com/aicode/feature/agent/presentation/AgentUiModels.kt
app/src/main/java/com/aicode/feature/agent/presentation/AIAgentViewModel.kt
EOF

# --- Chat page UI components (chat panel, input bar, list items, tools, bubbles, drawer, markdown, etc.) ---
dump_sources >> "$OUTPUT_PATH" <<'EOF'
app/src/main/java/com/aicode/feature/agent/presentation/component/AIChatPanel.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/AdaptiveCardRenderer.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/AgentActionButton.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/AskUserQuestionPanel.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/ChatAttachmentUtils.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/ChatDrawer.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/ChatHeaderComponents.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/ChatImageLoader.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/ChatInputAttachments.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/ChatInputBar.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/ChatMessageStyle.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/ChatModelSheet.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/ChatSessionPicker.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/ChatToolsSheet.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/EditMessageDialog.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/FileBrowserTab.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/FileTypeIcon.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/MarkdownContent.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/MarkdownImageSupport.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/MarkdownMathSupport.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/MarkdownPreprocessor.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/MessageActionsBottomSheet.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/MessageAttachmentComponents.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/MessageBubbles.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/ProviderDashboardBar.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/RewindOptionsBottomSheet.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/StatusBubbles.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/TodoCardComponents.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/TodoDashboardBar.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/ToolMessageComponents.kt
app/src/main/java/com/aicode/feature/agent/presentation/component/WebSearchResultComponents.kt
EOF

# --- Shared core UI and theme pieces imported by the chat page ---
dump_sources >> "$OUTPUT_PATH" <<'EOF'
app/src/main/java/com/aicode/core/theme/AIEditorTheme.kt
app/src/main/java/com/aicode/core/ui/AdaptiveModalBottomSheet.kt
app/src/main/java/com/aicode/core/ui/AppTextField.kt
app/src/main/java/com/aicode/core/ui/ExpandableChevronIcon.kt
app/src/main/java/com/aicode/core/ui/GlassChrome.kt
app/src/main/java/com/aicode/core/ui/ImageDecode.kt
app/src/main/java/com/aicode/core/ui/ImageViewer.kt
app/src/main/java/com/aicode/core/ui/ImeInset.kt
app/src/main/java/com/aicode/core/ui/SegmentedTabs.kt
app/src/main/java/com/aicode/core/ui/ToolGridIcon.kt
app/src/main/java/com/aicode/core/ui/WindowSize.kt
EOF

# --- Supporting models/components imported by the chat page ---
dump_sources >> "$OUTPUT_PATH" <<'EOF'
app/src/main/java/com/aicode/feature/agent/domain/command/SlashCommand.kt
app/src/main/java/com/aicode/feature/agent/domain/model/AgentMessage.kt
app/src/main/java/com/aicode/feature/agent/domain/model/ChatSession.kt
app/src/main/java/com/aicode/feature/agent/domain/model/ReasoningEffort.kt
app/src/main/java/com/aicode/feature/agent/domain/model/TodoItem.kt
app/src/main/java/com/aicode/feature/agent/domain/permission/PermissionModels.kt
app/src/main/java/com/aicode/feature/agent/domain/provider/RetryPolicy.kt
app/src/main/java/com/aicode/feature/agent/domain/session/SessionUseCase.kt
app/src/main/java/com/aicode/feature/agent/domain/tool/AgentTool.kt
app/src/main/java/com/aicode/feature/agent/domain/tool/mode/PlanApprovalManager.kt
app/src/main/java/com/aicode/feature/agent/domain/tool/question/UserQuestionModels.kt
app/src/main/java/com/aicode/feature/settings/domain/model/AIProviderConfig.kt
app/src/main/java/com/aicode/feature/settings/domain/model/AdaptiveCardModel.kt
app/src/main/java/com/aicode/feature/settings/domain/model/ModelMetadata.kt
app/src/main/java/com/aicode/feature/settings/domain/model/ProviderDashboard.kt
app/src/main/java/com/aicode/feature/settings/data/repository/GeneralSettingsRepository.kt
app/src/main/java/com/aicode/feature/settings/presentation/component/SettingsGroupComponents.kt
app/src/main/java/com/aicode/feature/settings/presentation/component/ProviderLogo.kt
app/src/main/java/com/aicode/feature/settings/presentation/component/DefaultModelsSection.kt
app/src/main/java/com/aicode/feature/onboarding/domain/OnboardingStep.kt
app/src/main/java/com/aicode/feature/onboarding/presentation/OnboardingTargetRegistry.kt
app/src/main/java/com/aicode/feature/workspace/domain/FileAccessProvider.kt
app/src/main/java/com/aicode/feature/workspace/domain/WorkspacePathMapper.kt
app/src/main/java/com/aicode/feature/workspace/domain/project/ProjectKindDetector.kt
app/src/main/java/com/aicode/feature/workspace/presentation/WorkspaceViewModel.kt
app/src/main/java/com/aicode/feature/workspace/presentation/component/WorkspacePicker.kt
EOF

# --- Resources used by the chat UI (bilingual strings + chat drawables) ---
dump_sources >> "$OUTPUT_PATH" <<'EOF'
app/src/main/res/values/strings.xml
app/src/main/res/values-en/strings.xml
app/src/main/res/drawable/ic_thinking.xml
EOF

# --- Project conventions the AI must follow when patching UI ---
{
    printf '\n\n===== PROJECT CONVENTIONS (CLAUDE.md) =====\n'
} >> "$OUTPUT_PATH"

dump_sources >> "$OUTPUT_PATH" <<'EOF'
CLAUDE.md
EOF

# --- Other relevant files: paths only (binary assets, large/downstream files, docs, build config) ---
{
    printf '\n\n===== OTHER RELEVANT FILES (PATHS ONLY; NO CONTENT) =====\n'
} >> "$OUTPUT_PATH"

while IFS= read -r relative; do
    [ -n "$relative" ] || continue
    file=$ROOT/$relative
    if [ ! -f "$file" ]; then
        printf 'Warning: missing file skipped: %s\n' "$relative" >&2
        continue
    fi
    [ "$file" = "$OUTPUT_PATH" ] && continue
    printf '%s\n' "$relative" >> "$OUTPUT_PATH"
done <<'EOF'
app/src/main/res/font/jetbrains_mono_nl.ttf
app/src/main/java/com/aicode/feature/settings/presentation/SettingsViewModel.kt
app/src/main/java/com/aicode/feature/settings/domain/model/ModelContextPolicy.kt
app/src/main/java/com/aicode/MainActivity.kt
app/src/main/java/com/aicode/AIEditorApp.kt
app/build.gradle.kts
build.gradle.kts
app/src/main/AndroidManifest.xml
docs-site/docs/guide/chat.md
docs-site/docs/guide/modes.md
docs-site/docs/guide/permissions.md
docs-site/docs/guide/overview.md
docs-site/docs/en/guide/overview.md
EOF

printf 'Dump created: %s\n' "$OUTPUT_PATH"
