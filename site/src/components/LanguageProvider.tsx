'use client';

import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useSyncExternalStore,
} from 'react';
import { usePathname } from 'next/navigation';

import type { Language } from '@/data/types';

const STORAGE_KEY = 'qissora-language';
const CHANGE_EVENT = 'qissora-language-change';

interface LanguageState {
  language: Language;
  setLanguage: (language: Language) => void;
}

const LanguageContext = createContext<LanguageState | null>(null);

// The choice lives in localStorage; React reads it as an external store, so
// the static (English) HTML hydrates cleanly and then follows the choice.
function readLanguage(): Language {
  try {
    return window.localStorage.getItem(STORAGE_KEY) === 'urdu'
      ? 'urdu'
      : 'english';
  } catch {
    return 'english';
  }
}

function subscribe(onChange: () => void) {
  window.addEventListener(CHANGE_EVENT, onChange);
  window.addEventListener('storage', onChange);
  return () => {
    window.removeEventListener(CHANGE_EVENT, onChange);
    window.removeEventListener('storage', onChange);
  };
}

/**
 * Which narration the visitor wants: English or Urdu. Set from the navbar
 * switch, remembered on this device, and followed by every shelf and player
 * that has the story in both languages. In Urdu the whole document turns
 * right to left, and the pages written in Urdu (see `urduPages`) show their
 * Urdu text; the rest stay in English until they are translated.
 */
export function LanguageProvider({ children }: { children: React.ReactNode }) {
  const language = useSyncExternalStore(
    subscribe,
    readLanguage,
    () => 'english' as Language,
  );

  useEffect(() => {
    const root = document.documentElement;
    root.lang = language === 'urdu' ? 'ur' : 'en';
    root.dir = language === 'urdu' ? 'rtl' : 'ltr';
  }, [language]);

  const setLanguage = useCallback((next: Language) => {
    try {
      window.localStorage.setItem(STORAGE_KEY, next);
    } catch {
      // Storage can be refused (some private modes); the site then simply
      // stays in English.
    }
    window.dispatchEvent(new Event(CHANGE_EVENT));
  }, []);

  return (
    <LanguageContext.Provider value={{ language, setLanguage }}>
      {children}
    </LanguageContext.Provider>
  );
}

export function useLanguage() {
  const ctx = useContext(LanguageContext);
  if (!ctx) throw new Error('useLanguage must be used inside LanguageProvider');
  return ctx;
}

/** The pages that have been written in Urdu as well as English. */
const urduPages = ['/', '/stories/'];

/**
 * Wraps a page's content. A page with no Urdu version keeps English and
 * left-to-right inside, even when the navbar and footer around it are Urdu.
 */
export function PageLanguage({ children }: { children: React.ReactNode }) {
  const { language } = useLanguage();
  const pathname = usePathname();
  const path = pathname.endsWith('/') ? pathname : `${pathname}/`;
  if (language !== 'urdu' || urduPages.includes(path)) return <>{children}</>;
  return (
    <div lang="en" dir="ltr">
      <p
        lang="ur"
        dir="rtl"
        className="bg-gold-soft px-5 py-2 text-center text-sm text-night"
      >
        یہ صفحہ ابھی صرف انگریزی میں ہے۔
      </p>
      {children}
    </div>
  );
}

/** A piece of text in English and Urdu, shown by the switch. */
export function T({ en, ur }: { en: React.ReactNode; ur: React.ReactNode }) {
  const { language } = useLanguage();
  return <>{language === 'urdu' ? ur : en}</>;
}

/** The same, for attributes and strings inside client components. */
export function useT() {
  const { language } = useLanguage();
  return useCallback(
    (en: string, ur: string) => (language === 'urdu' ? ur : en),
    [language],
  );
}

/** Renders the English or the Urdu version of a block, by the switch. */
export function ByLanguage({
  english,
  urdu,
}: {
  english: React.ReactNode;
  urdu: React.ReactNode;
}) {
  const { language } = useLanguage();
  return <>{language === 'urdu' ? urdu : english}</>;
}

/** The EN / اردو switch itself. */
export function LanguageSwitch({
  night = false,
  className = '',
}: {
  night?: boolean;
  className?: string;
}) {
  const { language, setLanguage } = useLanguage();
  const options: { value: Language; label: string; lang: string }[] = [
    { value: 'english', label: 'EN', lang: 'en' },
    { value: 'urdu', label: 'اردو', lang: 'ur' },
  ];

  return (
    <div
      role="group"
      aria-label="Story language"
      className={`inline-flex items-center rounded-full p-1 ${
        night ? 'bg-white/10' : 'bg-white shadow-[var(--shadow-soft)]'
      } ${className}`}
    >
      {options.map((o) => {
        const on = language === o.value;
        return (
          <button
            key={o.value}
            type="button"
            lang={o.lang}
            onClick={() => setLanguage(o.value)}
            aria-pressed={on}
            className={`rounded-full px-3.5 py-1.5 text-sm font-bold
              leading-none transition ${
                on
                  ? night
                    ? 'bg-white text-night'
                    : 'bg-pink text-white'
                  : night
                    ? 'text-night-text hover:text-white'
                    : 'text-navy hover:bg-blush'
              }`}
            // Nastaliq sits low and tall; give it room without growing the pill.
            style={o.value === 'urdu' ? { lineHeight: 1.1 } : undefined}
          >
            {o.label}
          </button>
        );
      })}
    </div>
  );
}
