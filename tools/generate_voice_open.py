"""Makes Doel's Bangla lines with a free, offline Bangla voice (no API key).

Voice: Coqui TTS bn/custom/vits-female (Apache 2.0, by @mobassir94), run through
sherpa-onnx. Writes assets/Audio/voice_bn/<id>.ogg for every line in
docs/voice-lines-bn.tsv. See assets/Audio/voice_bn/VOICE_LICENSE.md.

  pip install sherpa-onnx
  # model: vits-coqui-bn-custom_female.tar.bz2 from the sherpa-onnx "tts-models" release
  python tools/generate_voice_open.py --model <unpacked folder> [--only id1,id2] [--noise 0.667]

Needs ffmpeg on PATH (pitch +8 %, trim, loudness to about -17 LUFS, ogg vorbis).
"""
import argparse, array, os, re, subprocess, tempfile, wave

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FILTER = ("asetrate=22050*1.08,aresample=44100,atempo=0.926,"
          "silenceremove=start_periods=1:start_threshold=-45dB:stop_periods=-1:stop_duration=0.35:stop_threshold=-45dB,"
          "highpass=f=80,equalizer=f=3000:t=q:w=1:g=2,loudnorm=I=-16:TP=-1.5:LRA=11,apad=pad_dur=0.15")


def loudness(path):
    out = subprocess.run(["ffmpeg", "-hide_banner", "-i", path, "-af", "ebur128", "-f", "null", "-"],
                         capture_output=True, text=True).stderr
    found = re.findall(r"^\s+I:\s+(-?[\d.]+) LUFS", out, re.M)
    return float(found[-1]) if found else -17.0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--model", required=True)
    ap.add_argument("--only", default="")
    ap.add_argument("--speed", type=float, default=0.92)
    ap.add_argument("--noise", type=float, default=0.667)
    ap.add_argument("--noise-w", type=float, default=0.8)
    args = ap.parse_args()
    import sherpa_onnx
    cfg = sherpa_onnx.OfflineTtsConfig(model=sherpa_onnx.OfflineTtsModelConfig(
        vits=sherpa_onnx.OfflineTtsVitsModelConfig(
            model=os.path.join(args.model, "model.onnx"), tokens=os.path.join(args.model, "tokens.txt"),
            noise_scale=args.noise, noise_scale_w=args.noise_w),
        num_threads=4), max_num_sentences=2)
    tts = sherpa_onnx.OfflineTts(cfg)
    only = set(filter(None, args.only.split(",")))
    out_dir = os.path.join(ROOT, "assets", "Audio", "voice_bn")
    os.makedirs(out_dir, exist_ok=True)
    with open(os.path.join(ROOT, "docs", "voice-lines-bn.tsv"), encoding="utf-8") as f:
        rows = [l.rstrip("\n").split("\t", 1) for l in f if l.strip()]
    with tempfile.TemporaryDirectory() as tmp:
        for line_id, text in rows:
            if only and line_id not in only:
                continue
            audio = tts.generate(text, sid=0, speed=args.speed)
            raw = os.path.join(tmp, line_id + ".wav")
            pcm = array.array("h", [max(-32767, min(32767, int(x * 32767))) for x in audio.samples])
            with wave.open(raw, "wb") as w:
                w.setnchannels(1); w.setsampwidth(2); w.setframerate(audio.sample_rate); w.writeframes(pcm.tobytes())
            first = os.path.join(tmp, line_id + ".ogg")
            subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", raw, "-af", FILTER, "-ac", "1", "-ar", "44100",
                            "-c:a", "libvorbis", "-q:a", "5", first], check=True)
            gain = round(-17.0 - loudness(first), 2)
            subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", first, "-af",
                            f"volume={gain}dB,alimiter=limit=0.89:level=false", "-c:a", "libvorbis", "-q:a", "5",
                            os.path.join(out_dir, line_id + ".ogg")], check=True)
            print(line_id)


if __name__ == "__main__":
    main()
