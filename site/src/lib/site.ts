/** Everything about the product that lives outside this codebase. */

export const siteUrl = 'https://qissora.app';

export const appStoreLinks = {
  googlePlay:
    'https://play.google.com/store/apps/details?id=com.imaanakhlaq.qissora',
  appStore: 'https://apps.apple.com/app/id6846158890',

  /**
   * Which store listings are live. Google Play went live in November 2026,
   * the App Store on 13 December 2026.
   */
  published: { googlePlay: true, appStore: true },
};

export const contact = {
  whatsappDisplay: '+92 333 5756028',
  whatsappUrl: 'https://wa.me/923335756028',
  email: 'imaanakhlaq44@gmail.com',
};

export const nav = [
  { href: '/', label: 'Home', labelUr: 'ہوم' },
  { href: '/stories', label: 'Stories', labelUr: 'کہانیاں' },
  { href: '/categories', label: 'Categories', labelUr: 'زمرے' },
  { href: '/about', label: 'About', labelUr: 'ہمارے بارے میں' },
  { href: '/parents', label: 'Parents', labelUr: 'والدین کے لیے' },
];
