"use client";

// 제주 소리: 파도 · 숲 바람 · 빗소리 중 하나를 틀고, 소리 크기를 조절합니다. (소리는 lib/sound.ts 가 만듦)
// 브라우저는 사람이 직접 누르기 전에는 소리를 못 내게 하므로, 버튼을 눌렀을 때 처음으로 오디오를 만듭니다.
import { useEffect, useRef, useState } from "react";
import { CloudRain, VolumeX, Waves, Wind } from "lucide-react";
import { playSound, SOUND_KINDS, type SoundKind } from "@/lib/sound";
import { useI18n } from "../I18nProvider";

const ICON = { wave: Waves, wind: Wind, rain: CloudRain } as const;

export function SoundScape() {
  const { t } = useI18n();
  const [playing, setPlaying] = useState<SoundKind | null>(null);
  const [volume, setVolume] = useState(0.7);
  const [unsupported, setUnsupported] = useState(false);
  const ctxRef = useRef<AudioContext | null>(null);
  const masterRef = useRef<GainNode | null>(null);
  const stopRef = useRef<(() => void) | null>(null);

  // 화면을 떠나면 소리를 끄고 오디오를 닫습니다
  useEffect(() => {
    return () => {
      stopRef.current?.();
      ctxRef.current?.close();
    };
  }, []);

  useEffect(() => {
    if (masterRef.current) masterRef.current.gain.value = volume;
  }, [volume]);

  function choose(kind: SoundKind | null) {
    stopRef.current?.();
    stopRef.current = null;
    if (!kind) {
      setPlaying(null);
      return;
    }
    if (!ctxRef.current) {
      const Ctx = window.AudioContext ?? (window as unknown as { webkitAudioContext?: typeof AudioContext }).webkitAudioContext;
      if (!Ctx) {
        setUnsupported(true);
        return;
      }
      ctxRef.current = new Ctx();
      masterRef.current = ctxRef.current.createGain();
      masterRef.current.gain.value = volume;
      // 리미터: 소리를 충분히 키우되, 갑자기 커지는 순간은 눌러서 귀가 놀라지 않게(찢어지는 소리 없이)
      const limiter = ctxRef.current.createDynamicsCompressor();
      limiter.threshold.value = -3;
      limiter.knee.value = 0;
      limiter.ratio.value = 20;
      limiter.attack.value = 0.003;
      masterRef.current.connect(limiter).connect(ctxRef.current.destination);
    }
    void ctxRef.current.resume();
    stopRef.current = playSound(ctxRef.current, masterRef.current as GainNode, kind).stop;
    setPlaying(kind);
  }

  if (unsupported) return <p className="text-sm text-muted">{t("rest.sound.unsupported")}</p>;

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap justify-center gap-2" role="group" aria-label={t("rest.sound.title")}>
        {SOUND_KINDS.map((kind) => {
          const Icon = ICON[kind];
          const on = playing === kind;
          return (
            <button
              key={kind}
              type="button"
              aria-pressed={on}
              onClick={() => choose(on ? null : kind)}
              className={`inline-flex items-center gap-1.5 rounded-pill px-4 py-2 text-sm font-semibold transition-colors ${
                on ? "bg-secondary text-white" : "border border-line bg-surface text-ink hover:bg-sand"
              }`}
            >
              <Icon size={16} aria-hidden="true" />
              {t(`rest.sound.${kind}`)}
            </button>
          );
        })}
        <button
          type="button"
          onClick={() => choose(null)}
          disabled={!playing}
          className="inline-flex items-center gap-1.5 rounded-pill border border-line bg-surface px-4 py-2 text-sm font-semibold text-muted hover:bg-sand disabled:opacity-40"
        >
          <VolumeX size={16} aria-hidden="true" />
          {t("rest.sound.off")}
        </button>
      </div>
      <label className="mx-auto flex max-w-xs items-center gap-3 text-sm text-muted">
        <span className="shrink-0">{t("rest.sound.volume")}</span>
        <input type="range" min={0} max={1} step={0.05} value={volume} onChange={(e) => setVolume(Number(e.target.value))} className="w-full accent-secondary" />
      </label>
      <p className="text-center text-xs text-muted">{t("rest.sound.hint")}</p>
    </div>
  );
}
