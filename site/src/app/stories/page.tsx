import type { Metadata } from 'next';

import { CtaSection } from '@/components/CtaSection';
import { T } from '@/components/LanguageProvider';
import { PageHeader } from '@/components/PageHeader';
import { StoryBrowser } from '@/components/StoryBrowser';
import { allSeries, listing, seriesInLanguage } from '@/data/stories';

// Every series is told in both languages, so count it once.
const seriesCount = seriesInLanguage('english').length;

export const metadata: Metadata = {
  title: 'Stories',
  description:
    'Every Qissora story: series about the Prophets and about everyday ' +
    'values, in English and Urdu. The first episode of each is free.',
  alternates: { canonical: '/stories' },
};

export default function StoriesPage() {
  return (
    <>
      <PageHeader
        eyebrow={<T en="Explore stories" ur="کہانیاں دیکھیں" />}
        title={<T en="Every story in one place" ur="تمام کہانیاں ایک جگہ" />}
        lead={
          <T
            en={`${seriesCount} series, each in English and Urdu. Pick a language and start listening — the first episode of every series is free.`}
            ur={`${seriesCount} سلسلے، ہر ایک اردو اور انگریزی میں۔ زبان چنیں اور سننا شروع کریں — ہر سلسلے کی پہلی قسط مفت ہے۔`}
          />
        }
      />
      <section className="section pb-10">
        <StoryBrowser series={listing(allSeries)} />
      </section>
      <CtaSection />
    </>
  );
}
