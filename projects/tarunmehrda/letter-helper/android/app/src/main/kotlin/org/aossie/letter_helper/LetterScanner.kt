package org.aossie.letter_helper

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Matrix
import android.graphics.Paint
import android.graphics.RectF
import android.media.ExifInterface
import com.googlecode.leptonica.android.Binarize
import com.googlecode.leptonica.android.Convert
import com.googlecode.leptonica.android.ReadFile
import com.googlecode.leptonica.android.Skew
import com.googlecode.tesseract.android.TessBaseAPI
import com.googlecode.tesseract.android.TessBaseAPI.PageIteratorLevel
import java.io.File
import java.io.IOException
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

data class ScanRequest(
    val imagePath: String,
    val outputPath: String,
    val dataPath: String,
    val attempts: List<String>,
    val goodConfidence: Int,
    val maxSide: Int,
    val jpegQuality: Int,
)

/**
 * Reads the text of a letter, line by line, with the position of every line.
 *
 * The photo is first turned upright, scaled down and straightened. That version
 * is saved to [ScanRequest.outputPath], and the positions refer to it.
 */
object LetterScanner {
    /** A smaller tilt than this does not matter. */
    private const val MIN_TILT_DEGREES = 0.1f
    private const val MAX_TILT_DEGREES = 15f

    /** Lines below this are stains and paper edges, not text. */
    private const val MIN_LINE_CONFIDENCE = 30f

    /** Text that lies on its side or upside down stays well below this. */
    private const val MIN_UPRIGHT_CONFIDENCE = 60

    /** Large enough to tell which way up the text is, and quick to read. */
    private const val PREVIEW_SIDE = 1000

    fun scan(request: ScanRequest): Map<String, Any> {
        val upright = loadUpright(request.imagePath, request.maxSide)
        var photo = straighten(upright)
        var best = read(photo, request.dataPath, request.attempts.first())
        if (best.confidence < MIN_UPRIGHT_CONFIDENCE) {
            // Phones often get the direction wrong when held flat above a table.
            val degrees = degreesToUpright(upright, request)
            if (degrees != 0f) {
                photo = straighten(turn(upright, degrees))
                best = read(photo, request.dataPath, request.attempts.first())
            }
        }
        for (languages in request.attempts.drop(1)) {
            if (best.confidence >= request.goodConfidence) break
            val reading = read(photo, request.dataPath, languages)
            if (reading.confidence > best.confidence) best = reading
        }
        File(request.outputPath).outputStream().use {
            if (!photo.compress(Bitmap.CompressFormat.JPEG, request.jpegQuality, it)) {
                throw IOException("The photo could not be saved")
            }
        }
        return mapOf("width" to photo.width, "height" to photo.height, "lines" to best.lines)
    }

    /** What one attempt read, and how sure Tesseract is of it, from 0 to 100. */
    private class Reading(
        val lines: List<Map<String, Any>>,
        val confidence: Int,
    )

    /** The first direction, clockwise, in which the text is readable. 0 when none is. */
    private fun degreesToUpright(
        photo: Bitmap,
        request: ScanRequest,
    ): Float {
        val scale = min(1f, PREVIEW_SIDE.toFloat() / max(photo.width, photo.height))
        val preview =
            Bitmap.createScaledBitmap(
                photo,
                (photo.width * scale).roundToInt(),
                (photo.height * scale).roundToInt(),
                true,
            )
        return listOf(0f, 90f, 270f, 180f).firstOrNull {
            val reading = read(turn(preview, it), request.dataPath, request.attempts.last())
            reading.confidence >= MIN_UPRIGHT_CONFIDENCE
        } ?: 0f
    }

    private fun turn(
        photo: Bitmap,
        degrees: Float,
    ): Bitmap {
        val matrix = Matrix().apply { postRotate(degrees) }
        return Bitmap.createBitmap(photo, 0, 0, photo.width, photo.height, matrix, true)
    }

    private fun read(
        photo: Bitmap,
        dataPath: String,
        languages: String,
    ): Reading {
        val tesseract = TessBaseAPI()
        try {
            if (!tesseract.init(dataPath, languages)) {
                throw IOException("The language files could not be loaded")
            }
            // Sauvola. The default finds no text at all in dark photos.
            tesseract.setVariable("thresholding_method", "2")
            tesseract.setImage(photo)
            tesseract.getUTF8Text() // Runs the recognition; the lines are read below.
            val lines = mutableListOf<Map<String, Any>>()
            val iterator = tesseract.resultIterator ?: return Reading(lines, 0)
            val level = PageIteratorLevel.RIL_TEXTLINE
            iterator.begin()
            do {
                val text = iterator.getUTF8Text(level)?.trim()
                if (text.isNullOrEmpty() || iterator.confidence(level) < MIN_LINE_CONFIDENCE) continue
                val box = iterator.getBoundingRect(level)
                lines.add(
                    mapOf(
                        "text" to text,
                        "left" to box.left,
                        "top" to box.top,
                        "right" to box.right,
                        "bottom" to box.bottom,
                    ),
                )
            } while (iterator.next(level))
            iterator.delete()
            return Reading(lines, tesseract.meanConfidence())
        } finally {
            tesseract.recycle()
        }
    }

    private fun loadUpright(
        path: String,
        maxSide: Int,
    ): Bitmap {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(path, bounds)
        val longest = max(bounds.outWidth, bounds.outHeight)
        if (longest <= 0) throw IOException("The file is not a photo")

        // Decode at a reduced size first, to keep memory use low.
        val options = BitmapFactory.Options().apply { inSampleSize = 1 }
        while (longest / (options.inSampleSize * 2) >= maxSide) options.inSampleSize *= 2
        val decoded =
            BitmapFactory.decodeFile(path, options) ?: throw IOException("The photo could not be opened")

        val scale = min(1f, maxSide.toFloat() / max(decoded.width, decoded.height))
        val matrix =
            Matrix().apply {
                postScale(scale, scale)
                postRotate(rotationOf(path))
            }
        val upright = Bitmap.createBitmap(decoded, 0, 0, decoded.width, decoded.height, matrix, true)
        if (upright !== decoded) decoded.recycle()
        return upright
    }

    /**
     * Photos are nearly always a little tilted. Without this, a label and its
     * value at the other side of the page would not be at the same height.
     */
    private fun straighten(photo: Bitmap): Bitmap {
        val tilt = tiltOf(photo)
        if (abs(tilt) < MIN_TILT_DEGREES) return photo
        val matrix = Matrix().apply { postRotate(tilt) }
        val area = RectF(0f, 0f, photo.width.toFloat(), photo.height.toFloat())
        matrix.mapRect(area)
        matrix.postTranslate(-area.left, -area.top)
        val straight =
            Bitmap.createBitmap(area.width().roundToInt(), area.height().roundToInt(), Bitmap.Config.ARGB_8888)
        Canvas(straight).apply {
            drawColor(Color.WHITE)
            drawBitmap(photo, matrix, Paint(Paint.FILTER_BITMAP_FLAG))
        }
        return straight
    }

    /** Degrees to turn the photo clockwise so that its text is level. 0 when unsure. */
    private fun tiltOf(photo: Bitmap): Float {
        val color = ReadFile.readBitmap(photo) ?: return 0f
        val gray = Convert.convertTo8(color)
        color.recycle()
        if (gray == null) return 0f
        // Copes with shadows, and unlike Otsu does not turn blank paper into noise.
        val blackAndWhite = Binarize.sauvolaBinarizeTiled(gray)
        gray.recycle()
        if (blackAndWhite == null) return 0f
        return Skew.findSkew(blackAndWhite, MAX_TILT_DEGREES, 1f, 4, 2, 0.01f)
            .also { blackAndWhite.recycle() }
    }

    private fun rotationOf(path: String): Float =
        when (ExifInterface(path).getAttributeInt(ExifInterface.TAG_ORIENTATION, ExifInterface.ORIENTATION_NORMAL)) {
            ExifInterface.ORIENTATION_ROTATE_90 -> 90f
            ExifInterface.ORIENTATION_ROTATE_180 -> 180f
            ExifInterface.ORIENTATION_ROTATE_270 -> 270f
            else -> 0f
        }
}
