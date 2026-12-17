package com.aicode.feature.agent.presentation.component

import android.os.Build
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.snap
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Canvas
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.luminance
import compose.icons.feathericons.Edit
import compose.icons.feathericons.MoreVertical
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.aicode.R
import com.aicode.core.theme.Radius
import com.aicode.core.theme.Spacing
import com.aicode.core.theme.chatChromeColor
import com.aicode.feature.agent.domain.model.AgentMode
import com.aicode.feature.onboarding.domain.OnboardingStep
import com.aicode.feature.onboarding.presentation.onboardingTarget
import com.aicode.core.ui.ToolGridIcon
import com.aicode.feature.settings.presentation.component.ModelLogoIcon
import compose.icons.FeatherIcons
import compose.icons.feathericons.Menu
import compose.icons.feathericons.Plus

/** Header content height excluding the status bar: one title line, one model line, 48dp icons. */
internal const val CHAT_HEADER_HEIGHT_DP = 68

internal val CHAT_TOP_BAR_DARK = Color(0xFF0B0B0B)
internal val CHAT_PAGE_DARK = Color(0xFF151515)
private val CHAT_CIRCLE_DARK = Color(0xFF2A2A2A)
private val CHAT_TOP_CURVE = 24.dp

@Composable
internal fun isChatDark(): Boolean = MaterialTheme.colorScheme.background.luminance() < 0.5f

@Composable
internal fun chatPageColor(): Color =
    if (isChatDark()) CHAT_PAGE_DARK else MaterialTheme.colorScheme.background

/** Extra height in remote mode for the connection status + token stats row. */
internal const val CHAT_HEADER_CONNECTION_ROW_DP = 28

/** Collapsed todo bar reserve under the header: ~40dp summary + 8dp gap. */
internal const val CHAT_TODO_BAR_RESERVE_DP = 48

/**
 * Floating top bar over the chat list. It does not consume layout height:
 * the caller overlays it with Box.align(TopCenter) and the message list only
 * reserves first-screen space via contentPadding.
 *
 * Height is fixed at [CHAT_HEADER_HEIGHT_DP] (plus [CHAT_HEADER_CONNECTION_ROW_DP]
 * in remote mode) so it does not jump while messages stream. Status-bar inset
 * is handled by statusBarsPadding.
 */
@Composable
internal fun ChatHeader(
    sessionTitle: String,
    modelName: String?,
    inputTokens: Int,
    outputTokens: Int,
    onOpenDrawer: () -> Unit,
    onNewChat: () -> Unit,
    onOpenTools: () -> Unit = {},
    currentMode: AgentMode,
    onToggleMode: (AgentMode) -> Unit,
    connectionState: com.aicode.feature.agent.domain.container.ConnectionState? = null,
    showMenuButton: Boolean = true,
    toolsActive: Boolean = false,
    modifier: Modifier = Modifier,
    @Suppress("UNUSED_PARAMETER")
    glassBackdrop: com.styropyr0.prismal.sources.PrismalGlassLayer? = null,
    @Suppress("UNUSED_PARAMETER")
    glassLuminance: () -> Float = { 0.5f },
    @Suppress("UNUSED_PARAMETER")
    glassContentColor: androidx.compose.ui.graphics.Color = androidx.compose.ui.graphics.Color.Unspecified
) {
    val titleColor = MaterialTheme.colorScheme.onBackground
    val subtitleColor = MaterialTheme.colorScheme.onSurfaceVariant
    val headerHeight = (CHAT_HEADER_HEIGHT_DP + if (connectionState != null) CHAT_HEADER_CONNECTION_ROW_DP else 0).dp
    val barColor = if (isChatDark()) CHAT_TOP_BAR_DARK else chatChromeColor()
    val circleColor = if (isChatDark()) CHAT_CIRCLE_DARK else MaterialTheme.colorScheme.surfaceVariant
    val edgeColor = if (isChatDark()) Color(0xFF313131) else MaterialTheme.colorScheme.outlineVariant

    val headerContent: @Composable androidx.compose.foundation.layout.BoxScope.() -> Unit = {
        Column(modifier = Modifier.fillMaxSize()) {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .height(CHAT_HEADER_HEIGHT_DP.dp)
                    .padding(bottom = 8.dp),
                verticalAlignment = Alignment.CenterVertically
            ) {
                // Hide the hamburger on large screens: the sidebar is already visible.
                if (showMenuButton) {
                    Spacer(Modifier.width(Spacing.md))
                    Box(modifier = Modifier.onboardingTarget(OnboardingStep.OPEN_SIDEBAR)) {
                        HeaderButton(
                            icon = LightMenu,
                            contentDescription = stringResource(R.string.chat_open_sidebar),
                            shape = CircleShape,
                            width = 36.dp,
                            color = circleColor,
                            tint = titleColor,
                            onClick = onOpenDrawer
                        )
                    }
                }
                Text(
                    text = sessionTitle,
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = androidx.compose.ui.text.font.FontWeight.SemiBold,
                    color = titleColor,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                    modifier = Modifier.weight(1f).padding(horizontal = Spacing.md)
                )
                HeaderButton(
                    icon = LightCompose,
                    contentDescription = stringResource(R.string.chat_new_session),
                    shape = RoundedCornerShape(topStart = 18.dp, bottomStart = 18.dp, topEnd = 6.dp, bottomEnd = 6.dp),
                    width = 42.dp,
                    color = circleColor,
                    tint = titleColor,
                    onClick = onNewChat
                )
                Spacer(Modifier.width(2.dp))
                HeaderButton(
                    icon = LightMore,
                    contentDescription = stringResource(R.string.chat_open_tools),
                    shape = RoundedCornerShape(topStart = 6.dp, bottomStart = 6.dp, topEnd = 18.dp, bottomEnd = 18.dp),
                    width = 42.dp,
                    color = circleColor,
                    tint = if (toolsActive) MaterialTheme.colorScheme.primary else titleColor,
                    onClick = onOpenTools
                )
                Spacer(Modifier.width(Spacing.md))
            }
            // Remote mode only: connection status + token stats.
            if (connectionState != null) {
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(CHAT_HEADER_CONNECTION_ROW_DP.dp)
                        .padding(horizontal = Spacing.md),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    ConnectionIndicator(state = connectionState)
                    TokenStats(
                        inputTokens = inputTokens,
                        outputTokens = outputTokens
                    )
                }
            }
        }
    }

    Column(modifier = modifier.fillMaxWidth()) {
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .background(barColor)
                .statusBarsPadding()
                .height(headerHeight),
            content = headerContent
        )
        ChatTopCurve(barColor, edgeColor)
    }
}

/** Compact filled header button. */
@Composable
private fun HeaderButton(
    icon: ImageVector,
    contentDescription: String,
    shape: androidx.compose.ui.graphics.Shape,
    width: Dp,
    color: Color,
    tint: Color,
    onClick: () -> Unit
) {
    Box(
        modifier = Modifier
            .size(width = width, height = 36.dp)
            .clip(shape)
            .background(color)
            .clickable(onClick = onClick),
        contentAlignment = Alignment.Center
    ) {
        Icon(
            icon,
            contentDescription = contentDescription,
            modifier = Modifier.size(20.dp),
            tint = tint
        )
    }
}

/** Rounded, bordered top edge of the chat area; the middle stays clear so messages scroll under it. */
@Composable
private fun ChatTopCurve(barColor: Color, edgeColor: Color) {
    Canvas(modifier = Modifier.fillMaxWidth().height(CHAT_TOP_CURVE)) {
        val r = size.height
        val w = size.width
        val line = 1.dp.toPx()
        val h = line / 2f
        val corners = Path().apply {
            moveTo(0f, 0f)
            lineTo(r, 0f)
            arcTo(Rect(0f, 0f, 2 * r, 2 * r), 270f, -90f, false)
            close()
            moveTo(w, 0f)
            lineTo(w - r, 0f)
            arcTo(Rect(w - 2 * r, 0f, w, 2 * r), 270f, 90f, false)
            close()
        }
        drawPath(corners, barColor)
        val edge = Path().apply {
            moveTo(h, r)
            arcTo(Rect(h, h, 2 * r - h, 2 * r - h), 180f, 90f, false)
            lineTo(w - r, h)
            arcTo(Rect(w - 2 * r + h, h, w - h, 2 * r - h), 270f, 90f, false)
        }
        drawPath(edge, edgeColor, style = Stroke(width = line))
    }
}

@Composable
private fun ConnectionIndicator(
    state: com.aicode.feature.agent.domain.container.ConnectionState
) {
    val (dotColor, text) = when (state) {
        com.aicode.feature.agent.domain.container.ConnectionState.CONNECTED ->
            MaterialTheme.colorScheme.primary to stringResource(R.string.chat_ssh_connected)
        com.aicode.feature.agent.domain.container.ConnectionState.CONNECTING ->
            MaterialTheme.colorScheme.tertiary to stringResource(R.string.chat_ssh_connecting)
        com.aicode.feature.agent.domain.container.ConnectionState.FAILED ->
            MaterialTheme.colorScheme.error to stringResource(R.string.chat_ssh_failed)
        com.aicode.feature.agent.domain.container.ConnectionState.DISCONNECTED ->
            MaterialTheme.colorScheme.outline to stringResource(R.string.chat_ssh_disconnected)
    }
    Row(
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(Spacing.xs)
    ) {
        Box(
            modifier = Modifier
                .size(6.dp)
                .clip(CircleShape)
                .background(dotColor)
        )
        Text(
            text = text,
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis
        )
    }
}

@Composable
private fun TokenStats(inputTokens: Int, outputTokens: Int) {
    val inStr = formatTokenCount(inputTokens.toLong())
    val outStr = formatTokenCount(outputTokens.toLong())
    Text(
        text = "↑$inStr ↓$outStr",
        style = MaterialTheme.typography.bodySmall,
        color = MaterialTheme.colorScheme.onSurfaceVariant
    )
}

@Composable
internal fun RemoteConnectingPlaceholder(
    state: com.aicode.feature.agent.domain.container.ConnectionState
) {
    val text = when (state) {
        com.aicode.feature.agent.domain.container.ConnectionState.CONNECTING -> stringResource(R.string.chat_connecting_remote)
        com.aicode.feature.agent.domain.container.ConnectionState.FAILED -> stringResource(R.string.chat_remote_connect_failed)
        com.aicode.feature.agent.domain.container.ConnectionState.DISCONNECTED -> stringResource(R.string.chat_no_remote_connection)
        com.aicode.feature.agent.domain.container.ConnectionState.CONNECTED -> ""
    }
    Box(
        modifier = Modifier.fillMaxSize(),
        contentAlignment = Alignment.Center
    ) {
        Column(
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(Spacing.sm)
        ) {
            if (state == com.aicode.feature.agent.domain.container.ConnectionState.CONNECTING) {
                CircularProgressIndicator(
                    modifier = Modifier.size(28.dp),
                    strokeWidth = 2.dp,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
            Text(
                text = text,
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
        }
    }
}

@Composable
internal fun WelcomeState(bottomReserve: Dp, modifier: Modifier = Modifier) {
    BoxWithConstraints(
        modifier = modifier.padding(Spacing.xl),
        contentAlignment = Alignment.Center
    ) {
        val targetOffset = minOf(-(maxHeight * 0.13f), -(bottomReserve / 2))
        val animatedOffset by animateDpAsState(
            targetValue = targetOffset,
            animationSpec = if (Build.VERSION.SDK_INT >= 30) snap() else tween(durationMillis = 220),
            label = "welcome-offset"
        )
        Column(
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(Spacing.sm),
            modifier = Modifier.offset(y = animatedOffset)
        ) {
            Text(
                text = stringResource(R.string.chat_placeholder),
                style = MaterialTheme.typography.headlineSmall,
                color = MaterialTheme.colorScheme.onBackground
            )
            Spacer(Modifier.height(Spacing.sm))
            Text(
                text = stringResource(R.string.chat_input_hint),
                style = MaterialTheme.typography.bodyMedium,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
        }
    }
}