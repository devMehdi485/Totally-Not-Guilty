package com.totallynotguilty.app

import android.media.Image
import android.media.MediaCodec
import android.media.MediaCodecInfo
import android.media.MediaFormat
import android.media.MediaMuxer
import java.io.File
import java.nio.ByteBuffer

/** Fabrique un MP4 (H.264 + AAC) à partir d'images RGBA et d'un son PCM 16 bits mono. */
class ClipEncoder(
    private val path: String,
    private val width: Int,
    private val height: Int,
    private val fps: Int,
    private val rate: Int,
    pcm: ByteArray,
) {
    private class Sample(val data: ByteArray, val timeUs: Long, val flags: Int)

    private val info = MediaCodec.BufferInfo()
    private val video: MediaCodec
    private val muxer: MediaMuxer
    private val sound = ArrayDeque<Sample>()
    private lateinit var soundFormat: MediaFormat
    private var videoTrack = -1
    private var soundTrack = -1
    private var closed = false

    init {
        encodeSound(pcm)
        val format = MediaFormat.createVideoFormat(MediaFormat.MIMETYPE_VIDEO_AVC, width, height).apply {
            setInteger(MediaFormat.KEY_COLOR_FORMAT, MediaCodecInfo.CodecCapabilities.COLOR_FormatYUV420Flexible)
            setInteger(MediaFormat.KEY_BIT_RATE, 5_000_000)
            setInteger(MediaFormat.KEY_FRAME_RATE, fps)
            setInteger(MediaFormat.KEY_I_FRAME_INTERVAL, 1)
            setInteger(MediaFormat.KEY_COLOR_STANDARD, MediaFormat.COLOR_STANDARD_BT601_NTSC)
            setInteger(MediaFormat.KEY_COLOR_RANGE, MediaFormat.COLOR_RANGE_LIMITED)
            setInteger(MediaFormat.KEY_COLOR_TRANSFER, MediaFormat.COLOR_TRANSFER_SDR_VIDEO)
        }
        video = MediaCodec.createEncoderByType(MediaFormat.MIMETYPE_VIDEO_AVC)
        video.configure(format, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE)
        video.start()
        File(path).delete()
        muxer = MediaMuxer(path, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
    }

    fun frame(index: Int, rgba: ByteArray) {
        val slot = waitInput(video)
        fillYuv(video.getInputImage(slot)!!, rgba)
        video.queueInputBuffer(slot, 0, width * height * 3 / 2, index * 1_000_000L / fps, 0)
        drainVideo(false)
    }

    fun finish() {
        val slot = waitInput(video)
        video.queueInputBuffer(slot, 0, 0, 0, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
        drainVideo(true)
        writeSound(Long.MAX_VALUE)
        closed = true
        muxer.stop()
        muxer.release()
        video.stop()
        video.release()
    }

    fun cancel() {
        if (closed) return
        closed = true
        runCatching { video.stop() }
        runCatching { video.release() }
        runCatching { muxer.release() }
        File(path).delete()
    }

    private fun waitInput(codec: MediaCodec): Int {
        repeat(200) {
            val slot = codec.dequeueInputBuffer(10_000)
            if (slot >= 0) return slot
            if (codec === video) drainVideo(false)
        }
        error("encodeur bloqué")
    }

    private fun drainVideo(toEnd: Boolean) {
        var idle = 0
        while (true) {
            val slot = video.dequeueOutputBuffer(info, if (toEnd) 10_000 else 0)
            when {
                slot == MediaCodec.INFO_TRY_AGAIN_LATER -> {
                    if (!toEnd) return
                    check(++idle < 300) { "encodeur bloqué" }
                }
                slot == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> {
                    videoTrack = muxer.addTrack(video.outputFormat)
                    soundTrack = muxer.addTrack(soundFormat)
                    muxer.start()
                }
                slot >= 0 -> {
                    idle = 0
                    val config = info.flags and MediaCodec.BUFFER_FLAG_CODEC_CONFIG != 0
                    if (!config && info.size > 0) {
                        writeSound(info.presentationTimeUs)
                        muxer.writeSampleData(videoTrack, video.getOutputBuffer(slot)!!, info)
                    }
                    val end = info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0
                    video.releaseOutputBuffer(slot, false)
                    if (end) return
                }
            }
        }
    }

    /** Écrit le son au fur et à mesure de l'image, pour que le fichier se lise bien partout. */
    private fun writeSound(untilUs: Long) {
        val meta = MediaCodec.BufferInfo()
        while (sound.isNotEmpty() && sound.first().timeUs <= untilUs) {
            val s = sound.removeFirst()
            meta.set(0, s.data.size, s.timeUs, s.flags)
            muxer.writeSampleData(soundTrack, ByteBuffer.wrap(s.data), meta)
        }
    }

    private fun encodeSound(pcm: ByteArray) {
        val format = MediaFormat.createAudioFormat(MediaFormat.MIMETYPE_AUDIO_AAC, rate, 1).apply {
            setInteger(MediaFormat.KEY_AAC_PROFILE, MediaCodecInfo.CodecProfileLevel.AACObjectLC)
            setInteger(MediaFormat.KEY_BIT_RATE, 96_000)
            setInteger(MediaFormat.KEY_MAX_INPUT_SIZE, 8192)
        }
        val codec = MediaCodec.createEncoderByType(MediaFormat.MIMETYPE_AUDIO_AAC)
        try {
            codec.configure(format, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE)
            codec.start()
            var at = 0
            var fed = false
            var idle = 0
            while (true) {
                if (!fed) {
                    val slot = codec.dequeueInputBuffer(10_000)
                    if (slot >= 0) {
                        val buffer = codec.getInputBuffer(slot)!!
                        val n = minOf(buffer.remaining(), pcm.size - at, 4096)
                        buffer.put(pcm, at, n)
                        val time = at / 2 * 1_000_000L / rate
                        at += n
                        fed = at >= pcm.size
                        codec.queueInputBuffer(slot, 0, n, time, if (fed) MediaCodec.BUFFER_FLAG_END_OF_STREAM else 0)
                    }
                }
                val slot = codec.dequeueOutputBuffer(info, 10_000)
                if (slot == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED) {
                    soundFormat = codec.outputFormat
                } else if (slot >= 0) {
                    idle = 0
                    val out = codec.getOutputBuffer(slot)!!
                    if (info.size > 0 && info.flags and MediaCodec.BUFFER_FLAG_CODEC_CONFIG == 0) {
                        val data = ByteArray(info.size)
                        out.position(info.offset)
                        out.get(data)
                        sound.addLast(Sample(data, info.presentationTimeUs, info.flags and MediaCodec.BUFFER_FLAG_KEY_FRAME))
                    }
                    val end = info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0
                    codec.releaseOutputBuffer(slot, false)
                    if (end) return
                } else {
                    check(++idle < 500) { "encodeur audio bloqué" }
                }
            }
        } finally {
            runCatching { codec.stop() }
            codec.release()
        }
    }

    /** RGBA vers YUV 4:2:0 (BT.601), quel que soit le rangement mémoire choisi par le téléphone. */
    private fun fillYuv(image: Image, rgba: ByteArray) {
        val (yp, up, vp) = image.planes
        val row = ByteArray(width)
        for (y in 0 until height) {
            var i = y * width * 4
            for (x in 0 until width) {
                val r = rgba[i].toInt() and 255
                val g = rgba[i + 1].toInt() and 255
                val b = rgba[i + 2].toInt() and 255
                row[x] = (((66 * r + 129 * g + 25 * b + 128) shr 8) + 16).toByte()
                i += 4
            }
            if (yp.pixelStride == 1) {
                yp.buffer.position(y * yp.rowStride)
                yp.buffer.put(row, 0, width)
            } else {
                for (x in 0 until width) yp.buffer.put(y * yp.rowStride + x * yp.pixelStride, row[x])
            }
        }
        val stride = width * 4
        for (y in 0 until height / 2) {
            for (x in 0 until width / 2) {
                val i = y * 2 * stride + x * 8
                // Moyenne des quatre pixels : les aplats de couleur gardent des bords propres.
                val r = mean(rgba, i, stride)
                val g = mean(rgba, i + 1, stride)
                val b = mean(rgba, i + 2, stride)
                up.buffer.put(y * up.rowStride + x * up.pixelStride, (((-38 * r - 74 * g + 112 * b + 128) shr 8) + 128).toByte())
                vp.buffer.put(y * vp.rowStride + x * vp.pixelStride, (((112 * r - 94 * g - 18 * b + 128) shr 8) + 128).toByte())
            }
        }
    }

    private fun mean(p: ByteArray, i: Int, stride: Int): Int =
        ((p[i].toInt() and 255) + (p[i + 4].toInt() and 255) + (p[i + stride].toInt() and 255) + (p[i + stride + 4].toInt() and 255)) shr 2
}
