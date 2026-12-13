import { AppCta } from '@/components/AppCta';
import { T } from '@/components/LanguageProvider';

const badge =
  'flex items-center justify-center gap-3 rounded-2xl bg-white px-6 py-3.5 ' +
  'text-night shadow-lg transition hover:-translate-y-0.5';

/** Google Play and App Store side by side, as store-style badges. */
export function StoreBadges() {
  return (
    <>
      <AppCta className={badge}>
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
      <AppCta store="appStore" className={badge}>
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
    </>
  );
}
