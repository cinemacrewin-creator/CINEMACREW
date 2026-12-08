import '../models/reel.dart';
import 'sample_media.dart';

// Sample reels stream from public test-video hosts (the Reels tab needs an
// internet connection for these). Reels uploaded from the phone play from
// the device instead.
const _samplelib = 'https://download.samplelib.com/mp4';
const _testVideos = 'https://test-videos.co.uk/vids';

DateTime _ago(int h) => DateTime.now().subtract(Duration(hours: h));

List<Reel> buildMockReels() => [
      Reel(
        id: 'reel_001',
        professionalId: 'pro_001',
        source: '$_samplelib/sample-15s.mp4',
        poster: SampleMedia.profile(1),
        caption: 'Monologue cut from “Monsoon Ledger” — one take, no edits.',
        postedAt: _ago(3),
        likes: 1284,
        views: 22400,
      ),
      Reel(
        id: 'reel_002',
        professionalId: 'pro_002',
        source: '$_samplelib/sample-10s.mp4',
        poster: SampleMedia.profile(2),
        caption: 'Telugu–Tamil bilingual audition tape 🎭',
        postedAt: _ago(7),
        likes: 2310,
        views: 41800,
      ),
      Reel(
        id: 'reel_003',
        professionalId: 'pro_004',
        source: '$_testVideos/jellyfish/mp4/h264/720/Jellyfish_720_10s_1MB.mp4',
        poster: SampleMedia.work('lake'),
        caption: 'Available light only. Testing a vintage anamorphic for the next feature.',
        postedAt: _ago(12),
        likes: 954,
        views: 15200,
      ),
      Reel(
        id: 'reel_004',
        professionalId: 'pro_003',
        source: '$_samplelib/sample-30s.mp4',
        poster: SampleMedia.work('street'),
        caption: 'Director’s reel 2025 — thrillers, ads and one very long take.',
        postedAt: _ago(20),
        likes: 1730,
        views: 30900,
      ),
      Reel(
        id: 'reel_005',
        professionalId: 'pro_009',
        source: '$_samplelib/sample-20s.mp4',
        poster: SampleMedia.work('street_dance'),
        caption: 'Rehearsal for a 40-dancer single-take song 💃',
        postedAt: _ago(26),
        likes: 3120,
        views: 58000,
      ),
      Reel(
        id: 'reel_006',
        professionalId: 'pro_014',
        source: '$_testVideos/sintel/mp4/h264/720/Sintel_720_10s_1MB.mp4',
        poster: SampleMedia.work('city_aerial'),
        caption: 'Comp breakdown: set extension + sky replacement.',
        postedAt: _ago(30),
        likes: 812,
        views: 11900,
      ),
      Reel(
        id: 'reel_007',
        professionalId: 'pro_022',
        source: 'https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4',
        poster: SampleMedia.work('ballet'),
        caption: 'Kathak footwork study, slowed down.',
        postedAt: _ago(36),
        likes: 640,
        views: 9100,
      ),
      Reel(
        id: 'reel_008',
        professionalId: 'pro_007',
        source: '$_samplelib/sample-5s.mp4',
        poster: SampleMedia.work('studio'),
        caption: 'Scoring session — Carnatic percussion meets strings.',
        postedAt: _ago(44),
        likes: 1105,
        views: 17600,
      ),
      Reel(
        id: 'reel_009',
        professionalId: 'pro_015',
        source: '$_testVideos/bigbuckbunny/mp4/h264/720/Big_Buck_Bunny_720_10s_1MB.mp4',
        poster: SampleMedia.work('road'),
        caption: 'Previs for a chase sequence. Safety first, always.',
        postedAt: _ago(50),
        likes: 702,
        views: 12300,
      ),
      Reel(
        id: 'reel_010',
        professionalId: 'pro_026',
        source: 'https://filesamples.com/samples/video/mp4/sample_640x360.mp4',
        poster: '',
        caption: 'My first audition tape! (posted by my parent)',
        postedAt: _ago(60),
        likes: 488,
        views: 6400,
      ),
    ];
