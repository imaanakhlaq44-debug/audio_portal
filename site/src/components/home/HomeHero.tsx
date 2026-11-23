import Image from 'next/image';
import Link from 'next/link';

import { PlayFreeButton } from '@/components/home/PlayFreeButton';
import { T } from '@/components/LanguageProvider';
import type { Series } from '@/data/types';

const trust = [
  {
    label: 'No ads, ever',
    labelUr: 'کوئی اشتہار نہیں',
    icon: <path d="M12 3l8 4v5c0 5-3.5 8-8 9-4.5-1-8-4-8-9V7z" />,
  },
  {
    label: 'App works offline',
    labelUr: 'ایپ آف لائن بھی چلتی ہے',
    icon: <path d="M12 3v12m0 0l-4-4m4 4l4-4M5 21h14" />,
  },
  {
    label: 'English & اردو',
    labelUr: 'اردو اور English',
    icon: (
      <>
        <circle cx="12" cy="12" r="9" />
        <path d="M3 12h18M12 3c3 3 3 15 0 18M12 3c-3 3-3 15 0 18" />
      </>
    ),
  },
];

/**
 * The night-sky hero. The words take the left, Imaan & Akhlaq sit in an
 * arch on the right, and nothing floats over either of them: one headline,
 * one line of copy, and one clear thing to do.
 */
export function HomeHero({
  featured,
  featuredUrdu,
  seriesCount,
}: {
  featured: Series;
  featuredUrdu?: Series;
  seriesCount: number;
}) {
  return (
    <section className="night-sky relative isolate overflow-hidden pb-28
      text-white sm:pb-36">
      <div aria-hidden="true" className="stars absolute inset-0 -z-10" />
      <div aria-hidden="true" className="star-pattern absolute inset-0 -z-10" />

      <div className="section grid items-center gap-12 pt-12 sm:pt-16
        lg:grid-cols-[1fr_28rem] lg:gap-10 lg:pt-20 xl:grid-cols-[1fr_32rem]">
        <div className="text-center lg:text-start">
          <h1 className="text-5xl leading-[1.02] tracking-tight text-white
            sm:text-6xl xl:text-7xl">
            <T
              en={
                <>
                  Bedtime stories that grow{' '}
                  <span className="text-gold">good hearts.</span>
                </>
              }
              ur={
                <>
                  سوتے وقت کی وہ کہانیاں جو{' '}
                  <span className="text-gold">دلوں میں اچھائی بوئیں۔</span>
                </>
              }
            />
          </h1>
          <p className="mx-auto mt-6 max-w-xl text-lg leading-relaxed
            text-night-text sm:text-xl lg:mx-0">
            <T
              en="Listen with Imaan & Akhlaq to stories of the Prophets and everyday values — gently narrated in English and Urdu."
              ur="ایمان اور اخلاق کے ساتھ انبیاء کرام کے قصے اور روزمرہ کی اچھی باتیں سنیں — اردو اور انگریزی میں، نرم اور پیاری آواز میں۔"
            />
          </p>

          <div className="mt-10 flex flex-col justify-center gap-3
            sm:flex-row lg:justify-start">
            <PlayFreeButton english={featured} urdu={featuredUrdu} />
            <Link href="/stories" className="btn-ghost-night">
              <T
                en={`Browse ${seriesCount} series`}
                ur={`تمام ${seriesCount} سلسلے دیکھیں`}
              />
            </Link>
          </div>

          <ul className="mt-10 flex flex-wrap justify-center gap-x-7 gap-y-3
            text-sm font-semibold text-night-text lg:justify-start">
            {trust.map((t) => (
              <li key={t.label} className="flex items-center gap-2">
                <svg
                  width="18"
                  height="18"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="2"
                  strokeLinecap="round"
                  strokeLinejoin="round"
                  className="text-gold"
                  aria-hidden="true"
                >
                  {t.icon}
                </svg>
                <T en={t.label} ur={t.labelUr} />
              </li>
            ))}
          </ul>
        </div>

        {/* The splash art is tall and carries the logo at the bottom; the
            arch shows its upper part, where the characters are. */}
        <div className="arch relative mx-auto aspect-[23/32] w-full max-w-sm
          border-[6px] border-white/12 shadow-[0_40px_80px_rgba(0,0,0,0.45),0_0_0_14px_rgba(242,181,68,0.08)]
          sm:max-w-md lg:max-w-none">
          <Image
            src="/brand/imaan-akhlaq-splash.webp"
            alt="Imaan and Akhlaq sitting on a cloud under the moon, beside a mosque"
            fill
            priority
            sizes="(min-width: 1280px) 32rem, (min-width: 1024px) 28rem, 28rem"
            className="origin-[50%_6%] scale-[1.3] object-cover object-top"
          />
        </div>
      </div>

      <svg
        aria-hidden="true"
        viewBox="0 0 1440 120"
        preserveAspectRatio="none"
        className="absolute inset-x-0 -bottom-px h-16 w-full sm:h-28"
      >
        <path
          d="M0 60 C 360 130 1080 -10 1440 60 L1440 120 L0 120Z"
          className="fill-cream"
        />
      </svg>
    </section>
  );
}
