package com.aicode.feature.agent.presentation.component

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.graphics.vector.PathBuilder
import androidx.compose.ui.graphics.vector.path
import androidx.compose.ui.unit.dp

/** Thin header icons. Change strokeLineWidth in [light] to adjust their weight. */
private fun light(name: String, block: PathBuilder.() -> Unit): ImageVector =
    ImageVector.Builder(name, 24.dp, 24.dp, 24f, 24f).apply {
        path(
            stroke = SolidColor(Color.Black),
            strokeLineWidth = 1.5f,
            strokeLineCap = StrokeCap.Round,
            strokeLineJoin = StrokeJoin.Round,
            pathBuilder = block
        )
    }.build()

internal val LightMenu = light("LightMenu") {
    moveTo(4f, 7f); lineTo(20f, 7f)
    moveTo(4f, 12f); lineTo(20f, 12f)
    moveTo(4f, 17f); lineTo(20f, 17f)
}

internal val LightCompose = light("LightCompose") {
    moveTo(11f, 4f); lineTo(6f, 4f)
    quadTo(4f, 4f, 4f, 6f); lineTo(4f, 18f)
    quadTo(4f, 20f, 6f, 20f); lineTo(18f, 20f)
    quadTo(20f, 20f, 20f, 18f); lineTo(20f, 13f)
    moveTo(17.5f, 3.5f)
    quadTo(19f, 2f, 20.5f, 3.5f)
    quadTo(22f, 5f, 20.5f, 6.5f)
    lineTo(12f, 15f); lineTo(8f, 16f); lineTo(9f, 12f); close()
}

internal val LightMore: ImageVector =
    ImageVector.Builder("LightMore", 24.dp, 24.dp, 24f, 24f).apply {
        listOf(5.5f, 12f, 18.5f).forEach { x ->
            path(fill = SolidColor(Color.Black)) {
                moveTo(x - 1.4f, 12f)
                arcTo(1.4f, 1.4f, 0f, true, true, x + 1.4f, 12f)
                arcTo(1.4f, 1.4f, 0f, true, true, x - 1.4f, 12f)
                close()
            }
        }
    }.build()
