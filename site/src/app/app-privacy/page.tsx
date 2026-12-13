import type { Metadata } from 'next';
import Link from 'next/link';

import { PageHeader } from '@/components/PageHeader';
import { Prose } from '@/components/Prose';
import { contact } from '@/lib/site';

export const metadata: Metadata = {
  title: 'App Privacy Policy',
  description:
    'The Qissora app privacy policy: nothing about your child leaves the ' +
    'phone, ads are child-directed and non-personalised, and our server ' +
    'stores nothing about your family beyond a redeemed VIP or school code.',
  alternates: { canonical: '/app-privacy' },
};

export default function AppPrivacyPage() {
  return (
    <>
      <PageHeader
        eyebrow="Privacy"
        title="App Privacy Policy"
        lead="This policy covers the Qissora app on your phone. The website has its own, shorter policy."
      />
      <Prose>
        <p>
          <strong>App:</strong> Qissora — Kids Islamic Audio Stories
          <br />
          <strong>Publisher:</strong> Imaan and Akhlaq Talks (Private) Limited,
          Islamabad, Pakistan
          <br />
          <strong>Effective date:</strong> 24 November 2026
        </p>

        <h2>The short version</h2>
        <p>
          Every story in Qissora is free. The app is supported by a banner ad
          from Google AdMob, set up for children: ads are child-directed,
          rated G and never personalised, and the app does not use the
          Android advertising ID. A parent can remove the ads with the
          &ldquo;Remove ads&rdquo; subscription. Qissora has no analytics, no
          crash reporting and no tracking of its own. The only thing our own
          server stores is which VIP and school codes have been redeemed, and
          then only if a parent redeems one.
        </p>
        <p>
          The app uses the internet for five things: it streams the stories
          from our own audio host, it shows a banner ad from Google AdMob, it
          lets a parent sign in with Google, it sells the &ldquo;Remove
          ads&rdquo; subscription through Google Play, and it checks VIP and
          school codes with our own server. Each is described below.
        </p>
        <p>
          Everything the app remembers about your family — the child&rsquo;s
          name, favourites, listening progress, the parents PIN — stays on the
          phone.
        </p>

        <h2>What the app sends over the internet</h2>
        <ul>
          <li>
            <strong>A request for a story&rsquo;s audio,</strong> to{' '}
            <code>audio.qissora.app</code>, our own host. The stories are not
            bundled inside the app; they are fetched when played.
          </li>
          <li>
            <strong>A request for a banner ad,</strong> to Google AdMob, unless
            the family has removed the ads. See &ldquo;About the ads&rdquo;
            below.
          </li>
          <li>
            <strong>A Google sign-in,</strong> to Google, if a parent chooses to
            sign in. It is used to find a &ldquo;Remove ads&rdquo; subscription
            belonging to that Google account.
          </li>
          <li>
            <strong>A subscription purchase or restore,</strong> to Google Play,
            to sell and check the &ldquo;Remove ads&rdquo; subscription.
          </li>
          <li>
            <strong>A VIP or school code and a Google sign-in token,</strong> to{' '}
            <code>api.qissora.app</code>, our own server, if a parent redeems a
            code. It is used to check the code and tie it to that Google
            account.
          </li>
        </ul>

        <h3>About the audio requests</h3>
        <p>
          Like any request to any website, a request for a story carries the
          device&rsquo;s IP address and reaches our host&rsquo;s standard server
          logs. We do not attach a name, an account or an identifier of our own
          to those requests, we do not build a profile from them, and the app
          sends nothing about the child with them. A story is kept on the phone
          the first time it plays, so it is not fetched again on later listens
          and it plays offline afterwards.
        </p>

        <h3>About the ads</h3>
        <p>
          A single banner sits above the tab bar. It never appears on the
          full-screen player or in Bedtime mode, so it does not interrupt a
          story. The ads come from Google AdMob, a Google Play
          &ldquo;Families&rdquo;-certified ad network, and every ad request
          the app makes is marked as directed at children. That tells Google
          to show only ads rated G, never to personalise them or use them for
          remarketing, and to limit what it collects to what is needed to
          serve the ad, measure it and stop fraud.
        </p>
        <p>
          The app removes the Android advertising ID permission, so it cannot
          read or send that ID. To show an ad, the Google Mobile Ads SDK
          sends Google the device&rsquo;s IP address (from which a rough,
          country-level location can be inferred), basic device and app
          information such as the model, operating system and language, an
          app-scoped identifier, and whether an ad was shown or tapped. The
          app sends nothing about the child with it. What Google does with
          this is covered by{' '}
          <a href="https://policies.google.com/technologies/partner-sites">
            how Google uses information from apps that use its services
          </a>
          .
        </p>
        <p>
          The &ldquo;Remove ads&rdquo; subscription, or a VIP or school code,
          turns the ads off completely: no ad is requested and nothing is sent
          to AdMob.
        </p>

        <h3>About signing in</h3>
        <p>
          Signing in with Google is optional, and is only needed to buy or
          restore &ldquo;Remove ads&rdquo; or to redeem a VIP or school code. It asks Google for the
          account&rsquo;s email address, which the app shows in the Parents area
          and keeps on the phone so a subscriber is recognised on the next
          launch. <strong>We do not store that email anywhere</strong> — there
          is no Qissora account. Signing out in the Parents area removes it from
          the phone. What Google does with a sign-in is covered by{' '}
          <a href="https://policies.google.com/privacy">
            Google&rsquo;s Privacy Policy
          </a>
          .
        </p>

        <h3>About VIP and school codes</h3>
        <p>
          A VIP code is a free year without ads that we give by hand; a school
          code is a free month without ads that a school hands to its
          families. When a
          parent redeems one, the app sends our server the code and the sign-in
          token Google issued for that parent&rsquo;s account, so that the
          redemption belongs to that one family. Our server asks Google whether the token
          is genuine and then keeps only: a one-way hash of the Google
          account&rsquo;s ID (not the email, name or token), which code it
          redeemed, and when it ends. That lets the same
          family get it back on a new phone, lets a school code give each
          family only one trial, and lets the app check now
          and then that the code still stands. A parent who never redeems a
          code never sends our server anything.
        </p>

        <h3>About payments</h3>
        <p>
          Google Play handles the entire purchase. The app never sees or stores
          a card number, billing address or any other payment detail; it only
          learns from Google Play whether a subscription is currently active.
        </p>

        <h2>What the app stores on the phone</h2>
        <p>
          All of this is written to the app&rsquo;s own private storage. None of
          it is sent to us, and we never see it:
        </p>
        <ul>
          <li>
            The child&rsquo;s first name, as typed by a parent, to greet them on
            the home screen.
          </li>
          <li>Which stories are marked favourite or saved.</li>
          <li>
            Playback position and play counts per story, for &ldquo;Continue
            listening&rdquo; and the listening stats in the Parents area.
          </li>
          <li>Story audio, kept after the first play so it works offline.</li>
          <li>
            The parents PIN, stored only as a salted PBKDF2 hash — never the PIN
            itself.
          </li>
          <li>
            The count of incorrect PIN entries and any lockout deadline, to
            rate-limit wrong entries.
          </li>
          <li>
            The signed-in parent&rsquo;s email address, if a parent signed in.
          </li>
          <li>
            Whether &ldquo;Remove ads&rdquo; is active, as last reported by
            Google Play, so a subscriber stays ad-free while offline.
          </li>
          <li>
            When a redeemed VIP or school code ends, and a random number our
            server knows it by, so it works offline and ends on time.
          </li>
          <li>
            Theme choice, story language and the last sleep-timer length.
          </li>
        </ul>

        <h3>Deleting it</h3>
        <p>
          Clearing the app&rsquo;s data or uninstalling the app removes all of
          it permanently. Inside the app, the Parents area can clear favourites,
          saved stories and listening history individually, and signing out
          removes the stored email address. None of this has a copy on any
          server of ours, so there is nothing for us to delete on request — and
          no way for us to restore it.
        </p>
        <p>
          The only thing we hold is the code record described above.
          &ldquo;Delete account&rdquo; in the Parents area deletes it from our
          server straight away; the{' '}
          <Link href="/delete-data">delete your data</Link> page has the steps,
          and how to ask by email instead.
        </p>
        <p>
          To cancel &ldquo;Remove ads&rdquo; or delete what Google holds about
          your purchase or the ads, use
          your Google account and Google Play; that data is theirs, not ours.
        </p>

        <h3>Device backups</h3>
        <p>
          If the device owner has turned on the operating system&rsquo;s own
          backup — Android Backup or iCloud — the app&rsquo;s data may be
          included in that backup under the device owner&rsquo;s account. That
          backup is handled by Google or Apple under their own privacy policies,
          not by us.
        </p>

        <h2>What the app does not do</h2>
        <ul>
          <li>
            No Qissora account. Our server holds nothing about you beyond a
            redeemed code&rsquo;s record.
          </li>
          <li>
            No personalised ads, no remarketing, and no Android advertising
            ID.
          </li>
          <li>No analytics, crash reporting or usage telemetry of our own.</li>
          <li>No location, contacts, camera, microphone or photo access.</li>
          <li>No social features, no sharing, no user-generated content.</li>
          <li>
            Nothing sold. The only data shared is what Google AdMob needs to
            show a banner ad, described above.
          </li>
        </ul>

        <h2>Permissions the app asks for</h2>
        <ul>
          <li>
            <strong>Internet and network state</strong> — to stream the stories,
            and to notice when the phone is offline.
          </li>
          <li>
            <strong>Foreground service, media playback and wake lock</strong> —
            to keep a story playing when the screen is locked or the app is in
            the background.
          </li>
          <li>
            <strong>Notifications</strong> — to show the playback notification
            with pause and skip controls.
          </li>
          <li>
            <strong>Billing</strong> — to sell the &ldquo;Remove ads&rdquo;
            subscription through Google Play.
          </li>
          <li>
            <strong>Biometric and fingerprint</strong> — added by Google&rsquo;s
            own sign-in libraries, which can offer a fingerprint instead of a
            password on the Google sign-in screen. Qissora itself never asks for
            a fingerprint and never receives one.
          </li>
        </ul>

        <h2>Children</h2>
        <p>
          This app is made for children and is meant to be used with a parent or
          guardian, and we have designed it so that{' '}
          <strong>nothing about the child is ever transmitted</strong>. The
          child&rsquo;s first name, their favourites and their listening history
          are entered and kept on the phone and never leave it. The app&rsquo;s
          only ads are child-directed, G-rated and non-personalised, as
          described above; it contains no analytics or tracking of its own,
          and has no social or sharing features.
        </p>
        <p>
          The parts that use the internet are streaming the stories, requesting
          a banner ad from Google AdMob, and — only if a parent chooses —
          signing in with Google to buy or restore &ldquo;Remove ads&rdquo; or
          to redeem a VIP or school code. A parent who never signs in sends us
          nothing but requests for story files, and sends Google only the ad
          requests described above, which stop once the ads are removed.
        </p>
        <p>
          We believe this meets the US Children&rsquo;s Online Privacy
          Protection Act (COPPA) and the EU GDPR&rsquo;s provisions on
          children&rsquo;s data. We do not knowingly collect personal
          information from children.
        </p>

        <h2>Changes to this policy</h2>
        <p>
          If the app begins collecting or transmitting anything beyond what is
          described above, this policy will be updated and the effective date
          changed before that version is released.
        </p>

        <h2>Contact</h2>
        <p>
          Questions about this policy: write to{' '}
          <a href={`mailto:${contact.email}`}>{contact.email}</a> or message{' '}
          <a href={contact.whatsappUrl}>WhatsApp {contact.whatsappDisplay}</a>.
        </p>
        <p>
          The <Link href="/privacy">website privacy policy</Link> covers
          qissora.app itself.
        </p>
      </Prose>
    </>
  );
}
