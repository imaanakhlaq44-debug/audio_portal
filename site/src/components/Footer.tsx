import Image from 'next/image';
import Link from 'next/link';

import { AppCta } from '@/components/AppCta';
import { T } from '@/components/LanguageProvider';
import { contact, nav } from '@/lib/site';

const legal = [
  { href: '/privacy', label: 'Privacy Policy', labelUr: 'رازداری کی پالیسی' },
  { href: '/app-privacy', label: 'App Privacy Policy', labelUr: 'ایپ کی رازداری کی پالیسی' },
  { href: '/delete-data', label: 'Delete your data', labelUr: 'اپنا ڈیٹا حذف کریں' },
  { href: '/terms', label: 'Terms of Use', labelUr: 'استعمال کی شرائط' },
  { href: '/contact', label: 'Contact', labelUr: 'رابطہ' },
];

export function Footer() {
  return (
    <footer className="mt-24 bg-navy text-white/80">
      <div className="section grid gap-10 py-14 sm:grid-cols-2 lg:grid-cols-4">
        <div className="lg:col-span-2">
          <div className="flex items-center gap-3">
            <Image
              src="/brand/qissora-icon.webp"
              alt=""
              width={44}
              height={44}
              className="rounded-full"
            />
            <span className="font-display text-2xl font-bold text-white">
              Qissora
            </span>
          </div>
          <p className="mt-4 max-w-sm text-sm leading-relaxed">
            <T
              en="Kids Islamic audio stories by Imaan & Akhlaq. Every story carries a beautiful lesson — listen, learn and grow up with good values."
              ur="ایمان اور اخلاق کی طرف سے بچوں کے لیے اسلامی آڈیو کہانیاں۔ ہر کہانی میں ایک خوبصورت سبق ہے — سنیں، سیکھیں اور اچھے اخلاق کے ساتھ بڑے ہوں۔"
            />
          </p>
          <div className="mt-6 flex flex-wrap gap-3">
            <AppCta className="btn-secondary text-sm">
              <T en="Get it on Google Play" ur="گوگل پلے سے حاصل کریں" />
            </AppCta>
            <AppCta store="appStore" className="btn-secondary text-sm">
              <T en="Download on the App Store" ur="ایپ اسٹور سے ڈاؤن لوڈ کریں" />
            </AppCta>
          </div>
        </div>

        <nav aria-label="Footer">
          <h2 className="font-display text-sm font-bold tracking-wider
            text-white uppercase">
            <T en="Explore" ur="دیکھیں" />
          </h2>
          <ul className="mt-4 space-y-2 text-sm">
            {[
              ...nav,
              { href: '/imaan-akhlaq', label: 'Imaan & Akhlaq', labelUr: 'ایمان اور اخلاق' },
            ].map(
              (item) => (
                <li key={item.href}>
                  <Link href={item.href} className="hover:text-white">
                    <T en={item.label} ur={item.labelUr} />
                  </Link>
                </li>
              ),
            )}
          </ul>
        </nav>

        <div>
          <h2 className="font-display text-sm font-bold tracking-wider
            text-white uppercase">
            <T en="Get in touch" ur="رابطہ کریں" />
          </h2>
          <ul className="mt-4 space-y-2 text-sm">
            {legal.map((item) => (
              <li key={item.href}>
                <Link href={item.href} className="hover:text-white">
                  <T en={item.label} ur={item.labelUr} />
                </Link>
              </li>
            ))}
            <li>
              <a href={contact.whatsappUrl} className="hover:text-white">
                <T en="WhatsApp" ur="واٹس ایپ" />{' '}
                <bdi dir="ltr">{contact.whatsappDisplay}</bdi>
              </a>
            </li>
            <li>
              <a href={`mailto:${contact.email}`} className="hover:text-white">
                {contact.email}
              </a>
            </li>
          </ul>
        </div>
      </div>

      <div className="border-t border-white/10">
        <div className="section flex flex-col items-center justify-between
          gap-2 py-6 text-xs sm:flex-row">
          <p>
            © {new Date().getFullYear()}{' '}
            <T
              en="Imaan & Akhlaq. All rights reserved."
              ur="ایمان اور اخلاق۔ جملہ حقوق محفوظ ہیں۔"
            />
          </p>
          <p>
            <T en="Nurturing Faith & Character" ur="ایمان اور کردار کی پرورش" />
          </p>
        </div>
      </div>
    </footer>
  );
}
