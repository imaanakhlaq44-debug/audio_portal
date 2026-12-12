'use client';

import Image from 'next/image';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { useState, useSyncExternalStore } from 'react';

import { AppCta } from '@/components/AppCta';
import { LanguageSwitch, T, useT } from '@/components/LanguageProvider';
import { nav } from '@/lib/site';

const noSubscribe = () => () => {};

export function Navbar() {
  const [open, setOpen] = useState(false);
  const pathname = usePathname();
  const t = useT();
  // The top button sends Apple devices (iPadOS reports itself as a Mac) to
  // the App Store and everyone else to Google Play. The static HTML starts
  // on Google Play; the browser corrects it after it loads.
  const apple = useSyncExternalStore(
    noSubscribe,
    () => /iPhone|iPad|iPod|Macintosh/.test(navigator.userAgent),
    () => false,
  );
  const store = apple ? 'appStore' : 'googlePlay';
  // The home page opens on a night sky, so its bar is navy to match.
  const night = pathname === '/';

  return (
    <header
      className={`sticky top-0 z-40 border-b backdrop-blur-md ${
        night
          ? 'border-white/10 bg-night/95 text-white'
          : 'border-outline-soft/40 bg-cream'
      }`}
    >
      <div className="section flex h-18 items-center gap-4 py-3">
        <Link href="/" className="flex items-center gap-3">
          <Image
            src="/brand/qissora-icon.webp"
            alt=""
            width={44}
            height={44}
            className="rounded-full"
            priority
          />
          <span
            className={`font-display text-2xl font-bold ${
              night ? 'text-white' : 'text-pink-deep'
            }`}
          >
            Qissora
          </span>
        </Link>

        <nav aria-label="Main" className="ml-auto hidden lg:block">
          <ul className="flex items-center gap-1">
            {nav.map((item) => {
              const active =
                item.href === '/'
                  ? pathname === '/'
                  : pathname.startsWith(item.href);
              return (
                <li key={item.href}>
                  <Link
                    href={item.href}
                    aria-current={active ? 'page' : undefined}
                    className={`rounded-full px-4 py-2 text-sm font-semibold
                      transition ${
                        night
                          ? active
                            ? 'bg-white/12 text-white'
                            : 'text-night-text hover:bg-white/10 hover:text-white'
                          : active
                            ? 'bg-pink-tint text-pink-deep'
                            : 'text-navy hover:bg-blush'
                      }`}
                  >
                    <T en={item.label} ur={item.labelUr} />
                  </Link>
                </li>
              );
            })}
          </ul>
        </nav>

        <LanguageSwitch
          night={night}
          className="ml-auto lg:ml-4"
        />

        <AppCta
          store={store}
          className={`${night ? 'btn-gold' : 'btn-primary'} hidden
            px-5 py-2.5 text-sm lg:inline-flex`}
        >
          <T en="Download App" ur="ایپ ڈاؤن لوڈ کریں" />
        </AppCta>

        <button
          type="button"
          onClick={() => setOpen((v) => !v)}
          aria-expanded={open}
          aria-controls="mobile-menu"
          aria-label={
            open ? t('Close menu', 'مینو بند کریں') : t('Open menu', 'مینو کھولیں')
          }
          className={`flex size-11 flex-none items-center justify-center
            rounded-full border lg:hidden ${
              night
                ? 'border-white/20 bg-white/10 text-white'
                : 'border-outline-soft/60 bg-white text-navy'
            }`}
        >
          <svg
            width="22"
            height="22"
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            strokeWidth="2.2"
            strokeLinecap="round"
            aria-hidden="true"
          >
            {open ? (
              <>
                <path d="M6 6l12 12" />
                <path d="M18 6L6 18" />
              </>
            ) : (
              <>
                <path d="M4 7h16" />
                <path d="M4 12h16" />
                <path d="M4 17h16" />
              </>
            )}
          </svg>
        </button>
      </div>

      {open && (
        <div
          id="mobile-menu"
          className={`border-t lg:hidden ${
            night ? 'border-white/10' : 'border-outline-soft/40'
          }`}
        >
          <nav aria-label="Main" className="section py-4">
            <ul className="flex flex-col gap-1">
              {nav.map((item) => (
                <li key={item.href}>
                  <Link
                    href={item.href}
                    onClick={() => setOpen(false)}
                    className={`block rounded-2xl px-4 py-3 text-base
                      font-semibold ${
                        night
                          ? 'text-white hover:bg-white/10'
                          : 'text-navy hover:bg-blush'
                      }`}
                  >
                    <T en={item.label} ur={item.labelUr} />
                  </Link>
                </li>
              ))}
            </ul>
            <div className="mt-3 grid gap-2 sm:grid-cols-2">
              <AppCta
                store="googlePlay"
                className={`${night ? 'btn-gold' : 'btn-primary'} w-full`}
              >
                <T en="Get it on Google Play" ur="گوگل پلے سے حاصل کریں" />
              </AppCta>
              <AppCta
                store="appStore"
                className={`${night ? 'btn-gold' : 'btn-primary'} w-full`}
              >
                <T en="Download on the App Store" ur="ایپ اسٹور سے ڈاؤن لوڈ کریں" />
              </AppCta>
            </div>
          </nav>
        </div>
      )}
    </header>
  );
}
