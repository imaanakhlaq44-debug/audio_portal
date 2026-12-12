import Image from 'next/image';
import Link from 'next/link';

import { AppCta } from '@/components/AppCta';
import { T } from '@/components/LanguageProvider';
import { coverUrl, dirOf, episodeCountLabel, langAttr } from '@/data/stories';
import type { Series } from '@/data/types';

/**
 * The home page sections. Every line of copy is written twice — English and
 * Urdu — and `<T>` shows the one the navbar switch asks for. Spacing uses
 * start/end rather than left/right, so the layout mirrors itself in Urdu.
 */

/* ------------------------------------------------------------------------ */
/* Shared bits                                                               */
/* ------------------------------------------------------------------------ */

function SectionHead({
  kicker,
  title,
  aside,
}: {
  kicker: React.ReactNode;
  title: React.ReactNode;
  aside?: React.ReactNode;
}) {
  return (
    <div className="mb-10 flex flex-col gap-4 sm:flex-row sm:items-end
      sm:justify-between">
      <div>
        <p className="kicker">{kicker}</p>
        <h2 className="mt-3 text-4xl leading-[1.05] tracking-tight sm:text-5xl">
          {title}
        </h2>
      </div>
      {aside}
    </div>
  );
}

function MoreLink({ href, children }: { href: string; children: React.ReactNode }) {
  return (
    <Link
      href={href}
      className="inline-flex items-center gap-2 text-sm font-bold text-pink
        hover:text-pink-deep"
    >
      {children}
      <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
        strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true"
        className="rtl:-scale-x-100">
        <path d="M5 12h14m-6-6l6 6-6 6" />
      </svg>
    </Link>
  );
}

const Arrow = () => (
  <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor"
    strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true"
    className="rtl:-scale-x-100">
    <path d="M7 17L17 7M8 7h9v9" />
  </svg>
);

const episodes = (list: Series[]) =>
  list.reduce((n, s) => n + s.episodes.length, 0);

/** "Ep 1 · The Boy on the Bench" / "قسط 1 · …" -> just the episode's name. */
const episodeName = (title: string) =>
  title.replace(/^(Ep|قسط)\s*\d+\s*·\s*/, '');

/* ------------------------------------------------------------------------ */
/* Numbers                                                                   */
/* ------------------------------------------------------------------------ */

export function StatsStrip({
  series,
  episodeCount,
}: {
  series: number;
  episodeCount: number;
}) {
  const stats = [
    { value: series, en: 'story series', ur: 'کہانیوں کے سلسلے' },
    { value: episodeCount, en: 'episodes', ur: 'اقساط' },
    { value: 2, en: 'languages, one tap', ur: 'زبانیں، ایک ٹیپ پر' },
    { value: 0, en: 'personalised ads', ur: 'ذاتی نوعیت کے اشتہار' },
  ];
  return (
    <div className="section relative z-10 -mt-14 sm:-mt-20">
      <dl className="grid grid-cols-2 gap-y-6 rounded-[28px] bg-white px-4 py-7
        shadow-[0_30px_60px_rgba(13,27,58,0.10)] sm:grid-cols-4 sm:py-9">
        {stats.map((s, i) => (
          <div
            key={s.en}
            className={`flex flex-col-reverse items-center text-center ${
              i < stats.length - 1 ? 'sm:border-e sm:border-outline-soft/50' : ''
            }`}
          >
            <dt className="text-sm font-medium text-ink-soft sm:text-base">
              <T en={s.en} ur={s.ur} />
            </dt>
            <dd className="font-display text-4xl font-bold tracking-tight
              text-navy">
              {s.value}
            </dd>
          </div>
        ))}
      </dl>
    </div>
  );
}

/* ------------------------------------------------------------------------ */
/* Three ways in                                                             */
/* ------------------------------------------------------------------------ */

export function PathTiles({
  prophets,
  values,
}: {
  prophets: Series[];
  values: Series[];
}) {
  const pick = (list: Series[], covers: string[]) =>
    covers
      .map((c) => list.find((s) => s.cover === c))
      .filter((s): s is Series => Boolean(s));

  return (
    <section className="section pt-24 sm:pt-32">
      <SectionHead
        kicker={<T en="Where to begin" ur="کہاں سے شروع کریں" />}
        title={<T en="Pick a path for tonight" ur="آج رات کی کہانی چنیں" />}
        aside={
          <p className="max-w-md text-lg leading-relaxed text-ink-soft">
            <T
              en="Three doors into Qissora. Each one opens onto stories your child can finish before sleep."
              ur="Qissora کے تین دروازے۔ ہر ایک ایسی کہانیوں تک لے جاتا ہے جو بچہ سونے سے پہلے مکمل سن سکے۔"
            />
          </p>
        }
      />
      <div className="grid gap-5 md:grid-cols-2 lg:grid-cols-[1.25fr_1fr_1fr]">
        <Link
          href="/categories"
          className="group relative h-80 overflow-hidden rounded-[32px]
            bg-gradient-to-br from-[#1d3672] to-night p-8 text-white
            transition hover:-translate-y-1 sm:h-96"
        >
          <span className="absolute end-7 top-7 grid size-12 place-items-center
            rounded-full bg-white/15"><Arrow /></span>
          <p className="text-xs font-bold tracking-[0.12em] uppercase opacity-80">
            <T
              en={`${prophets.length} series · ${episodes(prophets)} episodes`}
              ur={`${prophets.length} سلسلے · ${episodes(prophets)} اقساط`}
            />
          </p>
          <h3 className="mt-3 text-3xl leading-tight text-white">
            <T
              en={<>Stories of<br />the Prophets</>}
              ur={<>انبیاء کرام<br />کے قصے</>}
            />
          </h3>
          <p className="mt-3 max-w-xs text-sm leading-relaxed opacity-85">
            <T
              en="From Hazrat Adam to Hazrat Ibrahim (A.S.), told with warmth and care."
              ur="حضرت آدم سے حضرت ابراہیم علیہم السلام تک، محبت اور احتیاط سے سنائے گئے۔"
            />
          </p>
          <div className="absolute end-7 -bottom-8 flex items-end gap-3">
            {pick(prophets, ['nuh', 'ibrahim', 'adam']).map((s, i) => (
              <Image
                key={s.id}
                src={coverUrl(s)}
                alt=""
                width={110}
                height={190}
                className={`arch w-24 border-4 border-white/25 object-cover
                  sm:w-28 ${i === 1 ? 'h-48' : 'h-36'}`}
              />
            ))}
          </div>
        </Link>

        <Link
          href="/categories"
          className="group relative h-80 overflow-hidden rounded-[32px]
            bg-gradient-to-br from-[#e0447a] to-pink-deep p-8 text-white
            transition hover:-translate-y-1 sm:h-96"
        >
          <span className="absolute end-7 top-7 grid size-12 place-items-center
            rounded-full bg-white/15"><Arrow /></span>
          <p className="text-xs font-bold tracking-[0.12em] uppercase opacity-80">
            <T
              en={`${values.length} series · ${episodes(values)} episodes`}
              ur={`${values.length} سلسلے · ${episodes(values)} اقساط`}
            />
          </p>
          <h3 className="mt-3 text-3xl leading-tight text-white">
            <T
              en={<>Values to<br />grow up with</>}
              ur={<>اچھی عادتیں،<br />اچھے اخلاق</>}
            />
          </h3>
          <p className="mt-3 max-w-xs text-sm leading-relaxed opacity-85">
            <T
              en="Honesty, kindness, patience, gratitude, respect and fairness."
              ur="سچائی، مہربانی، صبر، شکر، احترام اور انصاف۔"
            />
          </p>
          <div className="absolute end-7 -bottom-8 flex items-end gap-3">
            {pick(values, ['kindness', 'honesty']).map((s, i) => (
              <Image
                key={s.id}
                src={coverUrl(s)}
                alt=""
                width={110}
                height={190}
                className={`arch w-24 border-4 border-white/25 object-cover
                  sm:w-28 ${i === 1 ? 'h-48' : 'h-36'}`}
              />
            ))}
          </div>
        </Link>

        {/* The third door is the other language: Urdu for English visitors,
            English for Urdu ones. */}
        <Link
          href="/stories"
          className="group relative h-80 overflow-hidden rounded-[32px]
            bg-gradient-to-br from-[#f4c260] to-orange p-8 text-night
            transition hover:-translate-y-1 md:col-span-2 lg:col-span-1 sm:h-96"
        >
          <span className="absolute end-7 top-7 grid size-12 place-items-center
            rounded-full bg-night/10"><Arrow /></span>
          <p className="text-xs font-bold tracking-[0.12em] uppercase opacity-80">
            <T en="Every story" ur="ہر کہانی" />
          </p>
          <h3 className="mt-3 text-3xl leading-tight text-night">
            <T
              en={<>Listen in<br />Urdu</>}
              ur={<>انگریزی میں<br />بھی سنیں</>}
            />
          </h3>
          <p className="mt-3 max-w-xs text-sm leading-relaxed opacity-85">
            <T
              en="The same stories, narrated in Urdu for grandparents and little ones."
              ur="یہی کہانیاں انگریزی میں بھی، اسکول جانے والے بچوں کے لیے۔"
            />
          </p>
          <T
            en={
              <p lang="ur" dir="rtl" className="absolute end-9 bottom-6 text-5xl
                opacity-90">
                کہانیاں
              </p>
            }
            ur={
              <p lang="en" dir="ltr" className="absolute end-9 bottom-8
                font-display text-5xl font-bold opacity-90">
                Stories
              </p>
            }
          />
        </Link>
      </div>
    </section>
  );
}

/* ------------------------------------------------------------------------ */
/* Stories of the Prophets                                                   */
/* ------------------------------------------------------------------------ */

export function ProphetShelf({ series }: { series: Series[] }) {
  return (
    <section className="section pt-24 sm:pt-32">
      <SectionHead
        kicker={<T en="Stories of the Prophets" ur="انبیاء کرام کے قصے" />}
        title={
          <T en="The greatest stories ever told" ur="سب سے بہترین قصے" />
        }
        aside={
          <MoreLink href="/categories">
            <T
              en={`See all ${series.length} series`}
              ur={`تمام ${series.length} سلسلے دیکھیں`}
            />
          </MoreLink>
        }
      />
      <ul className="-mx-5 flex snap-x gap-5 overflow-x-auto px-5 pb-2
        sm:-mx-8 sm:px-8 lg:mx-0 lg:grid lg:grid-cols-7 lg:overflow-visible
        lg:px-0">
        {series.map((s) => (
          <li key={s.id} className="w-40 flex-none snap-start lg:w-auto">
            <Link href={`/stories/${s.id}`} className="group block">
              <div className="arch relative aspect-[3/4]">
                <Image
                  src={coverUrl(s)}
                  alt={s.title}
                  fill
                  sizes="(min-width: 1024px) 160px, 160px"
                  className="object-cover transition duration-300
                    group-hover:scale-105"
                />
                <span
                  lang={langAttr(s)}
                  className="absolute start-3 bottom-3 rounded-full
                    bg-night/75 px-2.5 py-1 text-[11px] font-bold text-white
                    backdrop-blur"
                >
                  {episodeCountLabel(s)}
                </span>
              </div>
              <h3
                dir={dirOf(s)}
                lang={langAttr(s)}
                className="mt-4 text-base leading-snug group-hover:text-pink-deep"
              >
                {s.title}
              </h3>
            </Link>
          </li>
        ))}
      </ul>
    </section>
  );
}

/* ------------------------------------------------------------------------ */
/* Values                                                                    */
/* ------------------------------------------------------------------------ */

const valueTone: Record<string, { en: string; ur: string; pill: string }> = {
  honesty: { en: 'Honesty', ur: 'سچائی', pill: 'bg-sky-tint text-[#2a4a8a]' },
  kindness: { en: 'Kindness', ur: 'مہربانی', pill: 'bg-pink-tint text-pink-deep' },
  patience: { en: 'Patience', ur: 'صبر', pill: 'bg-mint text-[#2c7a4b]' },
  gratitude: { en: 'Gratitude', ur: 'شکر', pill: 'bg-gold-soft text-[#8a5a00]' },
  respect: { en: 'Respect', ur: 'احترام', pill: 'bg-lilac text-[#5a3fa0]' },
  fairness: { en: 'Fairness', ur: 'انصاف', pill: 'bg-peach-tint text-[#9a4a00]' },
};

export function ValuesGrid({ series }: { series: Series[] }) {
  return (
    <section className="section pt-24 sm:pt-32">
      <SectionHead
        kicker={<T en="Little lessons" ur="چھوٹے سبق" />}
        title={
          <T
            en="One value, ten small adventures"
            ur="ایک خوبی، دس ننھی مہمات"
          />
        }
        aside={
          <MoreLink href="/categories">
            <T en="Explore values" ur="سب خوبیاں دیکھیں" />
          </MoreLink>
        }
      />
      <ul className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
        {series.map((s) => {
          const tone = valueTone[s.cover];
          return (
            <li key={s.id}>
              <Link
                href={`/stories/${s.id}`}
                className="group flex items-center gap-4 rounded-3xl border
                  border-outline-soft/40 bg-white p-3.5 transition
                  hover:-translate-y-0.5 hover:shadow-[var(--shadow-lift)]"
              >
                <Image
                  src={coverUrl(s)}
                  alt=""
                  width={96}
                  height={96}
                  className="size-24 flex-none rounded-2xl object-cover"
                />
                <div className="min-w-0">
                  {tone && (
                    <span className={`inline-block rounded-full px-2.5 py-1
                      text-[11px] font-bold tracking-wider uppercase ${tone.pill}`}>
                      <T en={tone.en} ur={tone.ur} />
                    </span>
                  )}
                  <h3
                    dir={dirOf(s)}
                    lang={langAttr(s)}
                    className="mt-2 text-lg leading-snug group-hover:text-pink-deep"
                  >
                    {s.title}
                  </h3>
                  <p
                    lang={langAttr(s)}
                    className="mt-0.5 text-sm font-medium text-ink-soft"
                  >
                    {episodeCountLabel(s)}
                  </p>
                </div>
              </Link>
            </li>
          );
        })}
      </ul>
    </section>
  );
}

/* ------------------------------------------------------------------------ */
/* Bedtime                                                                   */
/* ------------------------------------------------------------------------ */

export function BedtimeBand({ showcase }: { showcase: Series }) {
  const episode = showcase.episodes[0];
  const steps = [
    {
      en: ['Choose a story together', 'Every episode is short enough to finish in one sitting.'],
      ur: ['مل کر کہانی چنیں', 'ہر قسط اتنی مختصر ہے کہ ایک ہی نشست میں ختم ہو جائے۔'],
    },
    {
      en: ['Read along, or just listen', 'Gentle captions follow the narration for early readers.'],
      ur: ['ساتھ پڑھیں، یا بس سنیں', 'نئے پڑھنے والے بچوں کے لیے آواز کے ساتھ ساتھ متن چلتا ہے۔'],
    },
    {
      en: ['A small mission for tomorrow', 'Episodes end with a kind act your child can try the next day.'],
      ur: ['کل کے لیے ایک چھوٹا مشن', 'قسطیں ایک نیک کام پر ختم ہوتی ہیں جو بچہ اگلے دن کر سکے۔'],
    },
  ];
  const appFeatures = [
    { en: '🌙 Sleep timer', ur: '🌙 سلیپ ٹائمر' },
    { en: '📖 Read-along captions', ur: '📖 ساتھ پڑھنے کے لیے متن' },
    { en: '⬇️ Saved for offline', ur: '⬇️ آف لائن کے لیے محفوظ' },
  ];

  return (
    <section className="section pt-24 sm:pt-32">
      <div className="night-sky relative isolate grid gap-12 overflow-hidden
        rounded-[40px] px-6 py-14 text-white sm:px-12 sm:py-16
        lg:grid-cols-[1fr_22rem] lg:gap-16 lg:px-16 lg:py-20">
        <div aria-hidden="true" className="stars absolute inset-0 -z-10 opacity-60" />
        <div>
          <p className="kicker text-gold">
            <T en="Made for bedtime" ur="سونے کے وقت کے لیے" />
          </p>
          <h2 className="mt-3 text-4xl leading-[1.05] tracking-tight text-white
            sm:text-5xl">
            <T
              en={<>Lights off. Story on.<br />Sleep comes softly.</>}
              ur={<>بتی بجھائیں، کہانی چلائیں۔<br />نیند آہستہ سے آ جائے گی۔</>}
            />
          </h2>
          <ol className="mt-10 grid gap-6">
            {steps.map((s, i) => (
              <li key={s.en[0]} className="flex gap-4">
                <span className="grid size-11 flex-none place-items-center
                  rounded-2xl bg-gold/15 font-display text-xl font-bold text-gold">
                  {i + 1}
                </span>
                <div>
                  <h3 className="text-lg text-white">
                    <T en={s.en[0]} ur={s.ur[0]} />
                  </h3>
                  <p className="mt-1 text-[15px] leading-relaxed text-night-text">
                    <T en={s.en[1]} ur={s.ur[1]} />
                  </p>
                </div>
              </li>
            ))}
          </ol>
          <p className="mt-10 text-xs font-bold tracking-[0.12em] text-night-text
            uppercase">
            <T en="In the app" ur="ایپ میں" />
          </p>
          <ul className="mt-3 flex flex-wrap gap-2.5">
            {appFeatures.map((f) => (
              <li
                key={f.en}
                className="rounded-full border border-white/15 bg-white/8 px-4
                  py-2.5 text-sm font-semibold"
              >
                <T en={f.en} ur={f.ur} />
              </li>
            ))}
          </ul>
        </div>

        {/* A phone showing a story in progress. */}
        <div className="relative mx-auto h-[36rem] w-72 overflow-hidden
          rounded-[48px] border-[10px] border-[#22345f] bg-night
          shadow-[0_40px_80px_rgba(0,0,0,0.5)] sm:w-80">
          <Image
            src={coverUrl(showcase)}
            alt={showcase.title}
            fill
            sizes="320px"
            className="object-cover"
          />
          <div className="absolute inset-x-3.5 bottom-3.5 rounded-[22px]
            bg-white/95 p-4 text-ink">
            <p
              lang={langAttr(showcase)}
              className="text-[11px] font-bold tracking-[0.1em] text-pink uppercase"
            >
              <T en="Episode 1" ur="قسط 1" /> · {showcase.title}
            </p>
            <p
              dir={dirOf(showcase)}
              lang={langAttr(showcase)}
              className="mt-1 font-display text-[15px] font-bold text-navy"
            >
              {episodeName(episode.title)}
            </p>
            <div className="mt-3 h-1.5 overflow-hidden rounded-full bg-[#f0e6e2]">
              <div className="h-full w-[62%] rounded-full bg-gradient-to-r
                from-pink to-orange rtl:bg-gradient-to-l" />
            </div>
            <div className="mt-3 flex items-center justify-between">
              <span className="text-xs font-bold text-ink-soft">
                <T en="🌙 Sleep timer on" ur="🌙 سلیپ ٹائمر آن" />
              </span>
              <span className="grid size-10 place-items-center rounded-full
                bg-pink text-white">
                <svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor"
                  aria-hidden="true">
                  <path d="M6 4h4v16H6zM14 4h4v16h-4z" />
                </svg>
              </span>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}

/* ------------------------------------------------------------------------ */
/* Parents                                                                   */
/* ------------------------------------------------------------------------ */

export function ParentsPromise({ missionFrom }: { missionFrom: Series }) {
  const challenge = missionFrom.episodes[0].challenge;
  const promises = [
    { en: ['Only child-safe ads,', 'and a subscription removes them. No analytics.'], ur: ['صرف بچوں کے لیے محفوظ اشتہار،', 'جو سبسکرپشن سے ہٹ جاتے ہیں۔ کوئی تجزیہ نہیں۔'] },
    { en: ['No child accounts.', 'Kids just tap and listen.'], ur: ['بچوں کا کوئی اکاؤنٹ نہیں۔', 'بچے بس ٹیپ کریں اور سنیں۔'] },
    {
      en: ['A locked parents’ corner', 'in the app, with progress and favourites.'],
      ur: ['والدین کا تالا بند حصہ', 'ایپ میں، جہاں پیش رفت اور پسندیدہ کہانیاں دیکھیں۔'],
    },
    {
      en: ['Plays offline', 'in the app after the first listen — perfect for car rides.'],
      ur: ['آف لائن چلتی ہے', 'ایپ میں پہلی بار سننے کے بعد — سفر کے لیے بہترین۔'],
    },
  ];

  return (
    <section className="section pt-24 sm:pt-32">
      <SectionHead
        kicker={<T en="For parents" ur="والدین کے لیے" />}
        title={<T en="Peace of mind, built in" ur="شروع سے ہی اطمینان" />}
        aside={
          <MoreLink href="/parents">
            <T en="More for parents" ur="والدین کے لیے مزید" />
          </MoreLink>
        }
      />
      <div className="grid gap-5 lg:grid-cols-2">
        <div className="rounded-[32px] border border-outline-soft/40 bg-white
          p-8 sm:p-11">
          <p className="text-lg leading-relaxed text-ink-soft">
            <T
              en="Qissora was made by parents, for parents. Nothing about your child ever leaves the device."
              ur="Qissora والدین نے والدین کے لیے بنایا ہے۔ آپ کے بچے کی کوئی معلومات اس ڈیوائس سے باہر نہیں جاتی۔"
            />
          </p>
          <ul className="mt-7 grid gap-4">
            {promises.map((p) => (
              <li key={p.en[0]} className="flex gap-3.5 leading-relaxed">
                <span className="mt-0.5 grid size-7 flex-none place-items-center
                  rounded-full bg-mint text-[#2c7a4b]">
                  <svg width="15" height="15" viewBox="0 0 24 24" fill="none"
                    stroke="currentColor" strokeWidth="3" strokeLinecap="round"
                    strokeLinejoin="round" aria-hidden="true">
                    <path d="M5 12l5 5 9-10" />
                  </svg>
                </span>
                <span>
                  <strong className="text-navy">
                    <T en={p.en[0]} ur={p.ur[0]} />
                  </strong>{' '}
                  <T en={p.en[1]} ur={p.ur[1]} />
                </span>
              </li>
            ))}
          </ul>
        </div>

        <div className="rounded-[32px] bg-pink-tint p-8 sm:p-11">
          <p className="font-display text-2xl leading-snug font-semibold
            text-pink-deep sm:text-3xl">
            <T
              en="“Episodes end with a small mission — so the lesson doesn’t stay in the story.”"
              ur="”قسطیں ایک چھوٹے سے مشن پر ختم ہوتی ہیں — تاکہ سبق صرف کہانی تک نہ رہے۔“"
            />
          </p>
          {challenge && (
            <div className="mt-7 flex gap-4 rounded-3xl bg-white p-5">
              <span className="grid size-11 flex-none place-items-center
                rounded-2xl bg-gold-soft text-orange">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none"
                  stroke="currentColor" strokeWidth="2" strokeLinejoin="round"
                  aria-hidden="true">
                  <path d="M12 3l2.6 5.6 6.1.7-4.5 4.2 1.2 6L12 16.6 6.6 19.5l1.2-6L3.3 9.3l6.1-.7z" />
                </svg>
              </span>
              <div dir={dirOf(missionFrom)} lang={langAttr(missionFrom)}>
                <p className="text-[11px] font-bold tracking-[0.1em] text-orange
                  uppercase">
                  <T
                    en={`A mission from ${missionFrom.title}`}
                    ur={`${missionFrom.title} سے ایک مشن`}
                  />
                </p>
                <p className="mt-1 font-display text-lg font-bold text-navy">
                  {challenge.title}
                </p>
                <p className="mt-1 text-sm leading-relaxed text-ink-soft">
                  {challenge.mission}
                </p>
              </div>
            </div>
          )}
        </div>
      </div>
    </section>
  );
}

/* ------------------------------------------------------------------------ */
/* Closing call to action                                                    */
/* ------------------------------------------------------------------------ */

export function HomeCta() {
  return (
    <section className="section pt-24 sm:pt-32">
      <div className="relative isolate flex flex-col items-start gap-8
        overflow-hidden rounded-[40px] bg-gradient-to-r from-pink to-orange
        px-8 py-14 text-white sm:px-14 lg:flex-row lg:items-center
        lg:justify-between lg:px-16 lg:py-16 rtl:bg-gradient-to-l">
        <div aria-hidden="true" className="stars absolute inset-0 -z-10 opacity-50" />
        <div>
          <h2 className="max-w-xl text-4xl leading-[1.05] tracking-tight
            text-white sm:text-5xl">
            <T
              en="Give tonight’s bedtime a beautiful lesson."
              ur="آج رات سونے سے پہلے ایک خوبصورت سبق۔"
            />
          </h2>
          <p className="mt-4 text-lg opacity-90">
            <T
              en="Start free. No sign-up needed for your child."
              ur="مفت شروع کریں۔ بچے کے لیے کسی سائن اپ کی ضرورت نہیں۔"
            />
          </p>
        </div>
        <div className="flex flex-col gap-3 sm:flex-row">
          <AppCta className="flex items-center gap-3 rounded-2xl bg-night
            px-6 py-3.5 text-white transition hover:-translate-y-0.5">
            <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor"
              aria-hidden="true">
              <path d="M4 3l10 9-10 9z" opacity=".9" />
              <path d="M14 12l3-3 4 2.3c.8.5.8 1 0 1.4L17 15z" />
            </svg>
            <span className="text-start leading-tight">
              <span className="block text-[11px] opacity-70">
                <T en="Get it on" ur="ڈاؤن لوڈ کریں" />
              </span>
              <span lang="en" className="text-lg font-bold">Google Play</span>
            </span>
          </AppCta>
          <AppCta store="appStore" className="flex items-center gap-3 rounded-2xl
            bg-night px-6 py-3.5 text-white transition hover:-translate-y-0.5">
            <svg width="24" height="24" viewBox="0 0 24 24" fill="currentColor"
              aria-hidden="true">
              <path d="M16.4 12.6c0-2.5 2-3.7 2.1-3.8-1.2-1.7-3-1.9-3.6-1.9-1.5-.2-3 .9-3.8.9-.8 0-2-.9-3.3-.9-1.7 0-3.3 1-4.2 2.5-1.8 3.1-.5 7.7 1.3 10.2.9 1.2 1.9 2.6 3.2 2.6 1.3-.1 1.8-.8 3.3-.8s2 .8 3.3.8c1.4 0 2.3-1.3 3.1-2.5 1-1.4 1.4-2.8 1.4-2.9 0 0-2.8-1.1-2.8-4.2zM14 5.2c.7-.8 1.2-2 1-3.2-1 0-2.2.7-2.9 1.5-.6.7-1.2 1.9-1 3.1 1.1.1 2.2-.6 2.9-1.4z" />
            </svg>
            <span className="text-start leading-tight">
              <span className="block text-[11px] opacity-70">
                <T en="Download on the" ur="ڈاؤن لوڈ کریں" />
              </span>
              <span lang="en" className="text-lg font-bold">App Store</span>
            </span>
          </AppCta>
          <Link
            href="/stories"
            className="flex items-center gap-3 rounded-2xl bg-white px-6 py-3.5
              text-night transition hover:-translate-y-0.5"
          >
            <svg width="22" height="22" viewBox="0 0 24 24" aria-hidden="true"
              className="rtl:-scale-x-100">
              <path d="M7 4v16l13-8z" className="fill-pink" />
            </svg>
            <span className="leading-tight">
              <span className="block text-[11px] opacity-70">
                <T en="Or right now" ur="یا ابھی" />
              </span>
              <span className="text-lg font-bold">
                <T en="Listen on the web" ur="ویب پر سنیں" />
              </span>
            </span>
          </Link>
        </div>
      </div>
    </section>
  );
}
