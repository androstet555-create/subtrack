class SubscriptionAppsList {
  static const packages = <String>{
    // Streaming
    'com.spotify.music',
    'com.netflix.mediaclient',
    'com.google.android.youtube',
    'com.amazon.avod.thirdpartyclient', // Prime Video
    'com.mxtech.videoplayer.ad',
    'com.shahid.mobile',
    'net.shahid.Shahid',
    'com.wemakestuff.anghami',

    // Productivity
    'com.microsoft.office.outlook',
    'com.microsoft.office.word',
    'com.dropbox.android',
    'com.adobe.reader',
    'com.grammarly.android.keyboard',
    'com.evernote',
    'com.todoist.android.Todoist',
    'com.notion.id',

    // Health & Fitness
    'com.headspace.android',
    'com.noom.coach.full',
    'com.calm.android',
    'com.fitbit.FitbitMobile',

    // Education
    'com.duolingo',
    'com.babbel.mobile.android.en',
    'com.linkedin.android',

    // Games / Apps with subscriptions
    'com.tinder',
    'com.bumble.app',
  };

  static const Map<String, SubscriptionInfo> knownPrices = {
    'com.spotify.music':
        SubscriptionInfo(name: 'Spotify', price: 5.99, currency: 'USD'),
    'com.netflix.mediaclient':
        SubscriptionInfo(name: 'Netflix', price: 15.49, currency: 'USD'),
    'com.headspace.android':
        SubscriptionInfo(name: 'Headspace', price: 12.99, currency: 'USD'),
    'com.duolingo':
        SubscriptionInfo(name: 'Duolingo Plus', price: 6.99, currency: 'USD'),
  };
}

class SubscriptionInfo {
  final String name;
  final double price;
  final String currency;
  const SubscriptionInfo(
      {required this.name, required this.price, required this.currency});
}
