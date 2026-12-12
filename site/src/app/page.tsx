import { HomeHero } from '@/components/home/HomeHero';
import { ByLanguage } from '@/components/LanguageProvider';
import {
  BedtimeBand,
  HomeCta,
  ParentsPromise,
  PathTiles,
  ProphetShelf,
  StatsStrip,
  ValuesGrid,
} from '@/components/home/HomeSections';
import {
  seriesById,
  seriesInCategory,
  seriesInLanguage,
} from '@/data/stories';

// Every story exists in English and in Urdu, so the home page counts the
// English catalogue: "13 series", not 26 copies of them.
const english = seriesInLanguage('english');
const prophets = seriesInCategory('prophets', 'english');
const values = seriesInCategory('moral', 'english');
const prophetsUrdu = seriesInCategory('prophets', 'urdu');
const valuesUrdu = seriesInCategory('moral', 'urdu');

const showcase = seriesById('nuh_en') ?? prophets[0];
const missionFrom = seriesById('adam_en') ?? prophets[0];
const showcaseUrdu = seriesById('nuh_ur') ?? showcase;
const missionFromUrdu = seriesById('adam_ur') ?? missionFrom;

export default function HomePage() {
  return (
    <>
      <HomeHero />
      <StatsStrip
        series={english.length}
        episodeCount={english.reduce((n, s) => n + s.episodes.length, 0)}
      />
      <PathTiles prophets={prophets} values={values} />
      <ByLanguage
        english={<ProphetShelf series={prophets} />}
        urdu={<ProphetShelf series={prophetsUrdu} />}
      />
      <ByLanguage
        english={<ValuesGrid series={values} />}
        urdu={<ValuesGrid series={valuesUrdu} />}
      />
      <ByLanguage
        english={<BedtimeBand showcase={showcase} />}
        urdu={<BedtimeBand showcase={showcaseUrdu} />}
      />
      <ByLanguage
        english={<ParentsPromise missionFrom={missionFrom} />}
        urdu={<ParentsPromise missionFrom={missionFromUrdu} />}
      />
      <HomeCta />
    </>
  );
}
