const String kMapboxPublicToken = String.fromEnvironment(
  'MAPBOX_PUBLIC_TOKEN',
  defaultValue: '',
);

const String kUsersCollection = 'users';
const String kDestinationsCollection = 'destinations';
const String kCheckinsCollection = 'checkins';
const String kFriendRequestsCollection = 'friendRequests';
const String kChallengesCollection = 'challenges';
const String kLeaderboardsCollection = 'leaderboards';
const String kNotesCollection = 'notes';

const double kCheckinDistanceThreshold = 100.0; // meters

const Set<String> kFylkeTags = {
  'agder',
  'innlandet',
  'more og romsdal',
  'm\u00f8re og romsdal',
  'nordland',
  'oslo',
  'rogaland',
  'troms',
  'troms og finnmark',
  'tr\u00f8ndelag',
  'vestfold og telemark',
  'vestfold',
  'telemark',
  'vestland',
  'viken',
  'akershus',
  'buskerud',
  'ostfold',
  '\u00f8stfold',
};
