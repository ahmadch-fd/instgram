import '../Models/reel.dart';

const demoProfileUsername = 'regitmatrix';

const demoProfileReels = <Reel>[
  Reel(
    id: 'big-buck-bunny-trailer',
    videoUrl: 'https://media.w3.org/2010/05/bunny/trailer.mp4',
    thumbnailUrl: 'https://media.w3.org/2010/05/bunny/poster.png',
    viewCount: 805000,
    username: demoProfileUsername,
    audioTitle: 'Big Buck Bunny · Demo audio',
    caption: 'A little mischief from the Big Buck Bunny trailer.',
    metrics: ReelMetrics(
      likes: 9152,
      comments: 26,
      reposts: 64,
      shares: 2388,
      saves: 366,
    ),
  ),
  Reel(
    id: 'sintel-trailer',
    videoUrl: 'https://media.w3.org/2010/05/sintel/trailer.mp4',
    thumbnailUrl: 'https://media.w3.org/2010/05/sintel/poster.png',
    viewCount: 937000,
    username: demoProfileUsername,
    audioTitle: 'Sintel · Demo audio',
    caption: 'A quiet moment in the mountains from the Sintel trailer.',
    metrics: ReelMetrics(
      likes: 10482,
      comments: 43,
      reposts: 79,
      shares: 2716,
      saves: 512,
    ),
  ),
  Reel(
    id: 'w3c-sample-clip',
    videoUrl: 'https://media.w3.org/2010/05/video/movie_300.mp4',
    thumbnailUrl: 'https://media.w3.org/2010/05/video/poster.png',
    viewCount: 1100000,
    username: demoProfileUsername,
    audioTitle: 'W3C sample · Demo audio',
    caption: 'A sample clip from the W3C media collection.',
    metrics: ReelMetrics(
      likes: 12906,
      comments: 58,
      reposts: 101,
      shares: 3124,
      saves: 608,
    ),
  ),
];
