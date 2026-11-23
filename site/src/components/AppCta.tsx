import { T } from '@/components/LanguageProvider';
import { appStoreLinks } from '@/lib/site';

/**
 * A "get the app" button that tells the truth before a store listing exists.
 *
 * A store whose listing is not live yet (see `appStoreLinks.published`)
 * renders as a plain "coming soon" label instead of a link that throws a
 * parent onto a store error page. Google Play is live; the App Store is not.
 */
export function AppCta({
  store = 'googlePlay',
  className = 'btn-primary',
  children,
}: {
  store?: 'googlePlay' | 'appStore';
  className?: string;
  children: React.ReactNode;
}) {
  if (!appStoreLinks.published[store]) {
    return (
      <span
        className={`${className} cursor-default opacity-70 hover:translate-y-0`}
        aria-disabled="true"
      >
        {store === 'appStore' ? (
          <T en="Coming soon on the App Store" ur="جلد ایپ اسٹور پر" />
        ) : (
          <T en="Coming soon on Google Play" ur="جلد گوگل پلے پر" />
        )}
      </span>
    );
  }

  return (
    <a
      href={appStoreLinks[store]}
      className={className}
      target="_blank"
      rel="noopener noreferrer"
    >
      {children}
    </a>
  );
}
