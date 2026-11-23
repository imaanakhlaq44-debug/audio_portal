'use client';

import { useLanguage, useT } from '@/components/LanguageProvider';
import { usePlayer } from '@/components/player/PlayerProvider';
import type { Series } from '@/data/types';

/**
 * The hero's one big action: play the first episode's free preview straight
 * away. Playback carries on in the mini player while the page is browsed.
 */
export function PlayFreeButton({
  english,
  urdu,
}: {
  english: Series;
  urdu?: Series;
}) {
  const { language } = useLanguage();
  const t = useT();
  const series = language === 'urdu' && urdu ? urdu : english;
  const { play, current, isPlaying, toggle } = usePlayer();
  const episode = series.episodes[0];
  const active = current?.episode.id === episode.id;
  const playing = active && isPlaying;

  return (
    <button
      type="button"
      onClick={() => (active ? toggle() : play(series, episode))}
      className="btn-gold"
    >
      <svg width="20" height="20" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
        {playing ? (
          <path d="M8 5h3v14H8zM13 5h3v14h-3z" />
        ) : (
          <path d="M7 4v16l13-8z" />
        )}
      </svg>
      {playing
        ? t('Pause the story', 'کہانی روکیں')
        : t('Play a free story', 'مفت کہانی سنیں')}
    </button>
  );
}
