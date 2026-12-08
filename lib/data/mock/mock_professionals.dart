import '../models/professional.dart';
import 'sample_media.dart';

// All people below are fictional. Phone numbers use the 00000 prefix, which is
// not a valid Indian mobile range, and emails use a demo-only domain.

String _w(String n) => SampleMedia.work(n);
DateTime _daysAgo(int d) => DateTime.now().subtract(Duration(days: d, hours: d * 3 % 11));
String _phone(int n) => '+91 00000 ${(10000 + n * 137).toString()}';
String _mail(String name) => '${name.toLowerCase().replaceAll(' ', '.')}@demo.cinemacrew.app';

FeaturedProject _proj(String title, String role, int year, String format, String img) =>
    FeaturedProject(title: title, role: role, year: year, format: format, image: _w(img));

List<Professional> buildMockProfessionals() => _rawProfessionals().map(_withCasting).toList();

/// Casting details: gender, playing-age range, height (cm). Used by the
/// audition matching engine.
const _casting = <String, (Gender, int?, int?, int?)>{
  'pro_001': (Gender.male, 28, 38, 183),
  'pro_002': (Gender.female, 21, 29, 163),
  'pro_003': (Gender.male, null, null, null),
  'pro_004': (Gender.female, null, null, null),
  'pro_005': (Gender.male, null, null, null),
  'pro_006': (Gender.female, null, null, null),
  'pro_007': (Gender.male, null, null, null),
  'pro_008': (Gender.female, 22, 30, 160),
  'pro_009': (Gender.female, 25, 35, 165),
  'pro_010': (Gender.male, null, null, null),
  'pro_011': (Gender.male, null, null, null),
  'pro_012': (Gender.female, null, null, null),
  'pro_013': (Gender.female, null, null, null),
  'pro_014': (Gender.male, null, null, null),
  'pro_015': (Gender.male, 30, 42, 180),
  'pro_016': (Gender.female, null, null, null),
  'pro_017': (Gender.male, null, null, null),
  'pro_018': (Gender.male, null, null, null),
  'pro_019': (Gender.male, null, null, null),
  'pro_020': (Gender.female, null, null, null),
  'pro_021': (Gender.male, null, null, null),
  'pro_022': (Gender.female, 19, 27, 168),
  'pro_023': (Gender.female, null, null, null),
  'pro_024': (Gender.male, null, null, null),
  'pro_025': (Gender.male, null, null, null),
  'pro_026': (Gender.female, 8, 12, 138),
  'pro_027': (Gender.male, 10, 14, 150),
};

Professional _withCasting(Professional p) {
  final c = _casting[p.id];
  if (c == null) return p;
  return p.copyWith(gender: c.$1, playingAgeMin: c.$2, playingAgeMax: c.$3, heightCm: c.$4);
}

List<Professional> _rawProfessionals() => [
      Professional(
        id: 'pro_001',
        name: 'Arjun Mehra',
        craftId: 'actors',
        city: 'Mumbai',
        experienceYears: 9,
        headline: 'Lead actor known for restrained, brooding screen performances.',
        about:
            'Trained at a Mumbai repertory theatre before moving to screen work in 2016. Arjun has played leads in two '
            'streaming thrillers and a festival-circuit feature. He prepares through long-form improvisation with directors '
            'and is comfortable with physically demanding, action-led roles.',
        skills: ['Method acting', 'Dubbing', 'Horse riding', 'Kalaripayattu (basic)', 'Improvisation'],
        languages: ['Hindi', 'English', 'Punjabi'],
        email: _mail('Arjun Mehra'),
        phone: _phone(1),
        photo: SampleMedia.profile(1),
        portfolio: [_w('corridor'), _w('clapper'), _w('theatre'), _w('cinema_neon'), _w('seats_red'), _w('slate')],
        joinedAt: _daysAgo(58),
        isFeatured: true,
        isVerified: true,
        showreel: Showreel(title: 'Acting Reel 2025', durationSeconds: 192, poster: _w('corridor')),
        projects: [
          _proj('Monsoon Ledger', 'Lead — Insp. Kabir Rana', 2024, 'Feature Film', 'street'),
          _proj('The Salt Road', 'Series regular', 2023, 'Web Series', 'road'),
          _proj('Ashes of Sona', 'Lead', 2021, 'Short Film', 'seats_dark'),
        ],
      ),
      Professional(
        id: 'pro_002',
        name: 'Ananya Iyer',
        craftId: 'actors',
        city: 'Chennai',
        experienceYears: 6,
        headline: 'Bilingual actor and trained Bharatanatyam dancer.',
        about:
            'Ananya works across Tamil and Telugu cinema and is equally at home on stage. Her training in classical dance '
            'shapes a precise physical vocabulary on screen. She is currently represented for feature and long-form '
            'series work.',
        skills: ['Bharatanatyam', 'Stage acting', 'Dubbing', 'Improvisation', 'Carnatic vocals'],
        languages: ['Tamil', 'Telugu', 'English', 'Hindi'],
        email: _mail('Ananya Iyer'),
        phone: _phone(2),
        photo: SampleMedia.profile(2),
        portfolio: [_w('dancer'), _w('theatre'), _w('heritage'), _w('neon_sign'), _w('audience')],
        joinedAt: _daysAgo(41),
        isFeatured: true,
        isVerified: true,
        showreel: Showreel(title: 'Showreel — Drama & Dance', durationSeconds: 156, poster: _w('dancer')),
        projects: [
          _proj('Kaaveri Nights', 'Lead — Meenakshi', 2024, 'Feature Film', 'night_sky'),
          _proj('Second Draft', 'Supporting', 2022, 'Web Series', 'desk'),
        ],
      ),
      Professional(
        id: 'pro_003',
        name: 'Vikram Sethi',
        craftId: 'directors',
        city: 'Mumbai',
        experienceYears: 15,
        headline: 'Director of character-driven thrillers and award-winning ad films.',
        about:
            'Vikram began as an assistant director on large-format Hindi features before directing over 120 commercials. '
            'His debut feature premiered at a major Asian film festival. He is drawn to morally grey characters, long takes '
            'and practical locations.',
        skills: ['Feature direction', 'Ad films', 'Actor workshops', 'Shot design', 'Script development'],
        languages: ['Hindi', 'English', 'Marathi'],
        email: _mail('Vikram Sethi'),
        phone: _phone(3),
        photo: SampleMedia.profile(3),
        portfolio: [_w('clapper'), _w('street'), _w('corridor'), _w('city_aerial'), _w('seats_dark'), _w('projector'), _w('skyline')],
        joinedAt: _daysAgo(90),
        isFeatured: true,
        isVerified: true,
        showreel: Showreel(title: 'Director’s Reel', durationSeconds: 248, poster: _w('street')),
        projects: [
          _proj('Monsoon Ledger', 'Director', 2024, 'Feature Film', 'street'),
          _proj('Glass Harbour', 'Director', 2021, 'Feature Film', 'skyline'),
          _proj('Chai & Circuits', 'Director', 2023, 'Ad Film', 'retro_tech'),
        ],
      ),
      Professional(
        id: 'pro_004',
        name: 'Meera Krishnan',
        craftId: 'cinematographers',
        city: 'Kochi',
        experienceYears: 11,
        headline: 'Cinematographer specialising in natural light and landscape-led storytelling.',
        about:
            'Meera has shot four features and several documentaries across the Western Ghats and the Himalaya. She favours '
            'large-format sensors, vintage anamorphic glass and minimal lighting footprints that let performances breathe.',
        skills: ['ARRI Alexa 35', 'Anamorphic lenses', 'Natural light', 'Drone cinematography', 'Colour pipeline'],
        languages: ['Malayalam', 'English', 'Tamil'],
        email: _mail('Meera Krishnan'),
        phone: _phone(4),
        photo: SampleMedia.profile(4),
        portfolio: [
          _w('mountain_shooter'), _w('peaks'), _w('forest'), _w('lake'), _w('road'), _w('night_sky'), _w('valley'),
          _w('camera_lens'),
        ],
        joinedAt: _daysAgo(33),
        isFeatured: true,
        isVerified: true,
        showreel: Showreel(title: 'DOP Reel — Landscapes', durationSeconds: 205, poster: _w('peaks')),
        projects: [
          _proj('The Last Monsoon', 'Director of Photography', 2024, 'Feature Film', 'forest'),
          _proj('High Passes', 'Director of Photography', 2022, 'Documentary', 'peaks'),
          _proj('Backwater Blues', 'Director of Photography', 2020, 'Feature Film', 'lake'),
        ],
      ),
      Professional(
        id: 'pro_005',
        name: 'Rohan Deshpande',
        craftId: 'editors',
        city: 'Pune',
        experienceYears: 8,
        headline: 'Feature and trailer editor with a sharp sense of rhythm.',
        about:
            'Rohan cuts features, documentaries and trailers. He has edited three theatrical trailers that crossed ten '
            'million views and enjoys building tension through sound-led cutting.',
        skills: ['DaVinci Resolve', 'Avid Media Composer', 'Trailer editing', 'Sound-led cutting', 'Conform'],
        languages: ['Marathi', 'Hindi', 'English'],
        email: _mail('Rohan Deshpande'),
        phone: _phone(5),
        photo: SampleMedia.profile(5),
        portfolio: [_w('editing'), _w('desk'), _w('retro_tech'), _w('corridor')],
        joinedAt: _daysAgo(12),
        isVerified: true,
        showreel: Showreel(title: 'Edit Reel 2025', durationSeconds: 138, poster: _w('editing')),
        projects: [
          _proj('Glass Harbour', 'Editor', 2021, 'Feature Film', 'skyline'),
          _proj('Kitchen Republic', 'Editor', 2023, 'Docu-series', 'desk'),
        ],
      ),
      Professional(
        id: 'pro_006',
        name: 'Kavya Reddy',
        craftId: 'screenwriters',
        city: 'Hyderabad',
        experienceYears: 5,
        headline: 'Screenwriter of grounded family dramas and slow-burn mysteries.',
        about:
            'Kavya writes in Telugu and English. Her original screenplay was selected for a national screenwriting lab, and '
            'she has co-written two streaming series. She loves dialogue that reveals class and generational tension.',
        skills: ['Screenplay', 'Dialogue', 'Series bible', 'Story structure', 'Script doctoring'],
        languages: ['Telugu', 'English', 'Hindi'],
        email: _mail('Kavya Reddy'),
        phone: _phone(6),
        photo: SampleMedia.profile(6),
        portfolio: [_w('pen'), _w('desk'), _w('heritage')],
        joinedAt: _daysAgo(6),
        projects: [
          _proj('Second Draft', 'Co-writer', 2022, 'Web Series', 'desk'),
          _proj('Pearl City Mysteries', 'Writer', 2024, 'Web Series', 'heritage'),
        ],
      ),
      Professional(
        id: 'pro_007',
        name: 'Siddharth Kamath',
        craftId: 'music_directors',
        city: 'Bengaluru',
        experienceYears: 12,
        headline: 'Composer blending Carnatic textures with modern orchestral scoring.',
        about:
            'Siddharth has composed for eleven features and numerous independent albums. His scores combine live strings, '
            'Carnatic percussion and analogue synths. He runs his own scoring stage in Bengaluru.',
        skills: ['Film scoring', 'Orchestration', 'Carnatic percussion', 'Logic Pro', 'Live recording'],
        languages: ['Kannada', 'English', 'Tamil', 'Hindi'],
        email: _mail('Siddharth Kamath'),
        phone: _phone(7),
        photo: SampleMedia.profile(7),
        portfolio: [_w('studio'), _w('music_room'), _w('drums'), _w('concert_lights'), _w('dj'), _w('mic')],
        joinedAt: _daysAgo(74),
        isFeatured: true,
        isVerified: true,
        showreel: Showreel(title: 'Score Suite', durationSeconds: 222, poster: _w('studio'), aspect: '16:9'),
        projects: [
          _proj('Kaaveri Nights', 'Composer', 2024, 'Feature Film', 'night_sky'),
          _proj('Raga Machine', 'Composer & Producer', 2023, 'Album', 'concert_lights'),
        ],
      ),
      Professional(
        id: 'pro_008',
        name: 'Priya Menon',
        craftId: 'singers',
        city: 'Kochi',
        experienceYears: 7,
        headline: 'Playback singer with a warm, versatile voice across four languages.',
        about:
            'Priya has recorded more than forty film songs and performs regularly with live orchestras. She is trained in '
            'Hindustani classical music and is known for intimate, emotive ballads.',
        skills: ['Playback singing', 'Hindustani classical', 'Live performance', 'Jingles'],
        languages: ['Malayalam', 'Tamil', 'Hindi', 'English'],
        email: _mail('Priya Menon'),
        phone: _phone(8),
        photo: SampleMedia.profile(8),
        portfolio: [_w('mic'), _w('concert_smoke'), _w('crowd'), _w('neon_sign')],
        joinedAt: _daysAgo(20),
        showreel: Showreel(title: 'Live Session', durationSeconds: 174, poster: _w('concert_smoke'), aspect: '16:9'),
        projects: [_proj('Kaaveri Nights', 'Playback — “Nila”', 2024, 'Feature Film', 'night_sky')],
      ),
      Professional(
        id: 'pro_009',
        name: 'Ishita Kapoor',
        craftId: 'choreographers',
        city: 'Mumbai',
        experienceYears: 10,
        headline: 'Song choreographer known for large-ensemble, single-take numbers.',
        about:
            'Ishita has choreographed over sixty film songs and two stage musicals. Her style blends contemporary, folk and '
            'hip-hop, and she is known for designing complex camera-aware routines.',
        skills: ['Song choreography', 'Contemporary', 'Folk forms', 'Hip-hop', 'Camera blocking'],
        languages: ['Hindi', 'English', 'Gujarati'],
        email: _mail('Ishita Kapoor'),
        phone: _phone(9),
        photo: SampleMedia.profile(9),
        portfolio: [_w('dancer'), _w('ballet'), _w('street_dance'), _w('crowd'), _w('concert_lights')],
        joinedAt: _daysAgo(47),
        isFeatured: true,
        isVerified: true,
        showreel: Showreel(title: 'Choreography Reel', durationSeconds: 181, poster: _w('street_dance'), aspect: '16:9'),
        projects: [
          _proj('Baraat Express', 'Choreographer', 2024, 'Feature Film', 'crowd'),
          _proj('Rhythm House', 'Choreographer', 2022, 'Stage Musical', 'theatre'),
        ],
      ),
      Professional(
        id: 'pro_010',
        name: 'Karthik Subramanian',
        craftId: 'producers',
        city: 'Chennai',
        experienceYears: 14,
        headline: 'Independent producer backing bold, mid-budget regional cinema.',
        about:
            'Karthik runs a boutique production house that has produced nine features, three of which travelled to '
            'international festivals. He specialises in co-productions and festival strategy.',
        skills: ['Line production', 'Co-productions', 'Budgeting', 'Festival strategy', 'Distribution'],
        languages: ['Tamil', 'English', 'Telugu'],
        email: _mail('Karthik Subramanian'),
        phone: _phone(10),
        photo: SampleMedia.profile(10),
        portfolio: [_w('theatre'), _w('audience'), _w('projector'), _w('cinema_neon')],
        joinedAt: _daysAgo(66),
        isVerified: true,
        projects: [
          _proj('The Last Monsoon', 'Producer', 2024, 'Feature Film', 'forest'),
          _proj('Backwater Blues', 'Producer', 2020, 'Feature Film', 'lake'),
        ],
      ),
      Professional(
        id: 'pro_011',
        name: 'Rajan Bhattacharya',
        craftId: 'production_designers',
        city: 'Kolkata',
        experienceYears: 22,
        headline: 'Veteran production designer for period and literary adaptations.',
        about:
            'Rajan has designed worlds for over thirty features, from 1940s Calcutta to imagined futures. He leads large art '
            'departments and is known for meticulous research and hand-built sets.',
        skills: ['Period design', 'Set construction', 'Research', 'Concept sketching', 'Department leadership'],
        languages: ['Bengali', 'Hindi', 'English'],
        email: _mail('Rajan Bhattacharya'),
        phone: _phone(11),
        photo: SampleMedia.profile(11),
        portfolio: [_w('heritage'), _w('corridor'), _w('taj'), _w('india_gate'), _w('paint'), _w('brushes')],
        joinedAt: _daysAgo(120),
        isFeatured: true,
        isVerified: true,
        projects: [
          _proj('City of Lanterns', 'Production Designer', 2023, 'Feature Film', 'heritage'),
          _proj('Tagore Lane', 'Production Designer', 2019, 'Feature Film', 'india_gate'),
        ],
      ),
      Professional(
        id: 'pro_012',
        name: 'Sneha Kulkarni',
        craftId: 'costume_designers',
        city: 'Pune',
        experienceYears: 6,
        headline: 'Costume designer focused on textile research and handloom.',
        about:
            'Sneha designs costumes for period and contemporary dramas, working closely with weaver clusters across '
            'Maharashtra and Karnataka. She builds character through fabric, wear and colour.',
        skills: ['Period costume', 'Textile sourcing', 'Character breakdown', 'Ageing & distressing'],
        languages: ['Marathi', 'Hindi', 'English'],
        email: _mail('Sneha Kulkarni'),
        phone: _phone(12),
        photo: SampleMedia.profile(12),
        portfolio: [_w('wardrobe'), _w('rack'), SampleMedia.still(1), SampleMedia.still(5)],
        joinedAt: _daysAgo(15),
        projects: [_proj('City of Lanterns', 'Costume Designer', 2023, 'Feature Film', 'heritage')],
      ),
      Professional(
        id: 'pro_013',
        name: 'Tanvi Parekh',
        craftId: 'makeup_artists',
        city: 'Ahmedabad',
        experienceYears: 5,
        headline: 'Makeup artist for beauty, character and prosthetic looks.',
        about:
            'Tanvi moved from bridal and editorial work into film in 2020. She designs age-progression and wound effects '
            'and keeps immaculate continuity records on set.',
        skills: ['Beauty makeup', 'Prosthetics', 'Age progression', 'Continuity', 'SFX wounds'],
        languages: ['Gujarati', 'Hindi', 'English'],
        email: _mail('Tanvi Parekh'),
        phone: _phone(13),
        photo: SampleMedia.profile(13),
        portfolio: [_w('makeup'), _w('makeup_brushes'), SampleMedia.still(2), SampleMedia.still(5)],
        joinedAt: _daysAgo(9),
        projects: [_proj('Baraat Express', 'Key Makeup Artist', 2024, 'Feature Film', 'crowd')],
      ),
      Professional(
        id: 'pro_014',
        name: 'Farhan Qureshi',
        craftId: 'vfx_artists',
        city: 'Hyderabad',
        experienceYears: 7,
        headline: 'Compositor and virtual-production artist.',
        about:
            'Farhan supervises compositing teams and has worked on LED-volume shoots for two features. He is passionate about '
            'invisible VFX — set extensions, sky replacements and clean-ups that never draw attention.',
        skills: ['Nuke', 'Unreal Engine', 'Set extensions', 'Virtual production', 'Rotoscoping'],
        languages: ['Urdu', 'Hindi', 'Telugu', 'English'],
        email: _mail('Farhan Qureshi'),
        phone: _phone(14),
        photo: SampleMedia.profile(14),
        portfolio: [_w('retro_tech'), _w('night_sky'), _w('city_aerial'), _w('neon_sign'), _w('corridor')],
        joinedAt: _daysAgo(4),
        isVerified: true,
        showreel: Showreel(title: 'VFX Breakdown', durationSeconds: 117, poster: _w('city_aerial'), aspect: '16:9'),
        projects: [_proj('Glass Harbour', 'Comp Supervisor', 2021, 'Feature Film', 'skyline')],
      ),
      Professional(
        id: 'pro_015',
        name: 'Sameer Khan',
        craftId: 'stunt_coordinators',
        city: 'Mumbai',
        experienceYears: 13,
        headline: 'Action designer focused on safe, grounded hand-to-hand combat.',
        about:
            'Sameer has coordinated action for twenty features and series. A former national-level martial artist, he designs '
            'fights around character and keeps rigorous safety protocols on set.',
        skills: ['Fight choreography', 'Wire work', 'Vehicle stunts', 'Safety protocols', 'Previs'],
        languages: ['Hindi', 'English', 'Urdu'],
        email: _mail('Sameer Khan'),
        phone: _phone(15),
        photo: SampleMedia.profile(15),
        portfolio: [_w('street'), _w('road'), _w('cliffs'), _w('seats_dark')],
        joinedAt: _daysAgo(28),
        isVerified: true,
        projects: [_proj('Monsoon Ledger', 'Action Director', 2024, 'Feature Film', 'street')],
      ),
      Professional(
        id: 'pro_016',
        name: 'Nandini Rao',
        craftId: 'hairstylists',
        city: 'Bengaluru',
        experienceYears: 4,
        headline: 'Hairstylist for period looks, wigs and continuity.',
        about:
            'Nandini specialises in period hair and wig styling for films and music videos. She maintains detailed continuity '
            'books and works quickly under tight shooting schedules.',
        skills: ['Period hair', 'Wig styling', 'Continuity', 'Braiding'],
        languages: ['Kannada', 'English', 'Hindi'],
        email: _mail('Nandini Rao'),
        phone: _phone(16),
        photo: SampleMedia.profile(16),
        portfolio: [SampleMedia.still(2), SampleMedia.still(1), _w('makeup_brushes')],
        joinedAt: _daysAgo(2),
        status: ProfileStatus.pending,
      ),
      Professional(
        id: 'pro_017',
        name: 'Faiz Siddiqui',
        craftId: 'lyricists',
        city: 'Lucknow',
        experienceYears: 9,
        headline: 'Lyricist rooted in Urdu poetry and contemporary Hindi.',
        about:
            'Faiz has written lyrics for more than fifty songs across features and independent albums. His writing draws on '
            'ghazal traditions while staying conversational and modern.',
        skills: ['Lyrics', 'Urdu poetry', 'Ghazal', 'Dialogue polish'],
        languages: ['Urdu', 'Hindi', 'English'],
        email: _mail('Faiz Siddiqui'),
        phone: _phone(17),
        photo: SampleMedia.profile(17),
        portfolio: [_w('pen'), _w('music_room'), _w('neon_sign')],
        joinedAt: _daysAgo(52),
        projects: [_proj('Kaaveri Nights', 'Lyricist — Hindi version', 2024, 'Feature Film', 'night_sky')],
      ),
      Professional(
        id: 'pro_018',
        name: 'Dev Joseph',
        craftId: 'sound_designers',
        city: 'Kochi',
        experienceYears: 8,
        headline: 'Sound designer and re-recording mixer for immersive formats.',
        about:
            'Dev designs soundscapes and mixes in immersive formats. He records his own effects libraries in the backwaters '
            'and forests of Kerala and loves building tension through silence.',
        skills: ['Sound design', 'Foley', 'Immersive mixing', 'Location sound', 'Pro Tools'],
        languages: ['Malayalam', 'English', 'Tamil'],
        email: _mail('Dev Joseph'),
        phone: _phone(18),
        photo: SampleMedia.profile(18),
        portfolio: [_w('mic'), _w('studio'), _w('forest'), _w('beach')],
        joinedAt: _daysAgo(18),
        showreel: Showreel(title: 'Sound Design Reel', durationSeconds: 146, poster: _w('forest')),
        projects: [_proj('The Last Monsoon', 'Sound Designer', 2024, 'Feature Film', 'forest')],
      ),
      Professional(
        id: 'pro_019',
        name: 'Suresh Panicker',
        craftId: 'photographers',
        city: 'Thiruvananthapuram',
        experienceYears: 18,
        headline: 'Stills and poster photographer for over forty films.',
        about:
            'Suresh shoots on-set stills, character portraits and key art. His film posters are recognised for their '
            'painterly light and restraint.',
        skills: ['Unit stills', 'Key art', 'Portraiture', 'Lighting', 'Retouching'],
        languages: ['Malayalam', 'English'],
        email: _mail('Suresh Panicker'),
        phone: _phone(19),
        photo: SampleMedia.profile(19),
        portfolio: [_w('camera_top'), _w('taj'), _w('heritage'), _w('beach'), _w('valley'), _w('street'), _w('top')],
        joinedAt: _daysAgo(80),
        isVerified: true,
        projects: [_proj('Backwater Blues', 'Stills Photographer', 2020, 'Feature Film', 'lake')],
      ),
      Professional(
        id: 'pro_020',
        name: 'Aisha Fernandes',
        craftId: 'public_relations',
        city: 'Mumbai',
        experienceYears: 6,
        headline: 'Film publicist managing festival and theatrical campaigns.',
        about:
            'Aisha runs publicity for independent films and talent, from festival premieres to theatrical releases. She builds '
            'press strategies and manages junkets and media relations.',
        skills: ['Film publicity', 'Press junkets', 'Festival campaigns', 'Talent management'],
        languages: ['English', 'Hindi', 'Konkani'],
        email: _mail('Aisha Fernandes'),
        phone: _phone(20),
        photo: SampleMedia.profile(20),
        portfolio: [_w('audience'), _w('crowd'), _w('cinema_neon'), _w('seats_red')],
        joinedAt: _daysAgo(37),
        projects: [_proj('Glass Harbour', 'Publicist', 2021, 'Feature Film', 'skyline')],
      ),
      Professional(
        id: 'pro_021',
        name: 'Gurpreet Sandhu',
        craftId: 'assistant_directors',
        city: 'Chandigarh',
        experienceYears: 4,
        headline: 'First AD who keeps large units on schedule.',
        about:
            'Gurpreet has worked as second and first AD on Punjabi and Hindi features. He builds detailed shooting schedules '
            'and call sheets and is known for calm, organised sets.',
        skills: ['Scheduling', 'Call sheets', 'Crowd management', 'Movie Magic'],
        languages: ['Punjabi', 'Hindi', 'English'],
        email: _mail('Gurpreet Sandhu'),
        phone: _phone(21),
        photo: SampleMedia.profile(21),
        portfolio: [_w('clapper'), _w('slate'), _w('seats_dark')],
        joinedAt: _daysAgo(1),
        status: ProfileStatus.pending,
      ),
      Professional(
        id: 'pro_022',
        name: 'Zoya Merchant',
        craftId: 'dancers',
        city: 'New Delhi',
        experienceYears: 5,
        headline: 'Contemporary and Kathak dancer for film and stage.',
        about:
            'Zoya trained in Kathak before moving into contemporary dance. She has performed in film songs, stage productions '
            'and music videos, and assists choreographers on rehearsals.',
        skills: ['Kathak', 'Contemporary', 'Ensemble work', 'Assistant choreography'],
        languages: ['Hindi', 'English', 'Urdu'],
        email: _mail('Zoya Merchant'),
        phone: _phone(22),
        photo: SampleMedia.profile(22),
        portfolio: [_w('ballet'), _w('street_dance'), _w('dancer')],
        joinedAt: _daysAgo(3),
        status: ProfileStatus.pending,
      ),
      Professional(
        id: 'pro_023',
        name: 'Neha Joshi',
        craftId: 'writers',
        city: 'New Delhi',
        experienceYears: 7,
        headline: 'Story and dialogue writer for comedy and slice-of-life.',
        about:
            'Neha started as a journalist and now writes stories and dialogue for comedies and family dramas. She runs story '
            'rooms and develops original IP for streaming platforms.',
        skills: ['Story development', 'Dialogue', 'Writers’ room', 'Comedy'],
        languages: ['Hindi', 'English'],
        email: _mail('Neha Joshi'),
        phone: _phone(23),
        photo: SampleMedia.still(9),
        portfolio: [_w('desk'), _w('pen')],
        joinedAt: _daysAgo(24),
        projects: [_proj('Kitchen Republic', 'Writer', 2023, 'Docu-series', 'desk')],
      ),
      Professional(
        id: 'pro_024',
        name: 'Abhishek Rane',
        craftId: 'art_directors',
        city: 'Mumbai',
        experienceYears: 9,
        headline: 'Art director for features, music videos and commercials.',
        about:
            'Abhishek leads set dressing and props teams. His work ranges from hyper-real interiors to stylised music-video '
            'worlds built on tight timelines.',
        skills: ['Set dressing', 'Props', 'SketchUp', 'Budget control'],
        languages: ['Marathi', 'Hindi', 'English'],
        email: _mail('Abhishek Rane'),
        phone: _phone(24),
        photo: SampleMedia.still(6),
        portfolio: [_w('paint'), _w('brushes'), _w('corridor'), _w('neon_sign')],
        joinedAt: _daysAgo(31),
        projects: [_proj('Chai & Circuits', 'Art Director', 2023, 'Ad Film', 'retro_tech')],
      ),
      Professional(
        id: 'pro_025',
        name: 'Manoj Thomas',
        craftId: 'other_technicians',
        city: 'Kochi',
        experienceYears: 16,
        headline: 'Chief lighting technician (gaffer) and key grip.',
        about:
            'Manoj has led lighting crews on more than thirty-five features. He is skilled with large-source night exteriors '
            'and modern LED rigs controlled over DMX.',
        skills: ['Gaffing', 'LED & DMX control', 'Night exteriors', 'Rigging', 'Grip'],
        languages: ['Malayalam', 'Tamil', 'English'],
        email: _mail('Manoj Thomas'),
        phone: _phone(25),
        photo: SampleMedia.still(7),
        portfolio: [_w('projector'), _w('night_sky'), _w('seats_dark')],
        joinedAt: _daysAgo(45),
        projects: [_proj('The Last Monsoon', 'Gaffer', 2024, 'Feature Film', 'forest')],
      ),
      // Child artists: deliberately no photos (initials only). Contact goes
      // through a parent/guardian.
      Professional(
        id: 'pro_026',
        name: 'Aarohi Nair',
        craftId: 'actors',
        city: 'Kochi',
        experienceYears: 2,
        headline: 'Child artist, 10 — ad films and a Malayalam feature.',
        about:
            'Aarohi has appeared in four ad films and played the younger sister in a Malayalam family drama. She is '
            'confident on camera, learns lines quickly and is trained in Mohiniyattam. All bookings go through her parent.',
        skills: ['Ad films', 'Mohiniyattam', 'Dubbing'],
        languages: ['Malayalam', 'English'],
        email: 'guardian.aarohi@demo.cinemacrew.app',
        phone: _phone(26),
        photo: '',
        portfolio: [_w('beach'), _w('valley')],
        joinedAt: _daysAgo(8),
        projects: [_proj('Little Lanterns', 'Child lead', 2024, 'Ad Film', 'beach')],
      ),
      Professional(
        id: 'pro_027',
        name: 'Kabir Malhotra',
        craftId: 'actors',
        city: 'Mumbai',
        experienceYears: 3,
        headline: 'Child artist, 12 — web series and theatre.',
        about:
            'Kabir has a recurring role in a children’s web series and performs with a youth theatre group. Comfortable with '
            'comedy and emotional scenes. All bookings go through his parent.',
        skills: ['Comedy', 'Theatre', 'Improvisation'],
        languages: ['Hindi', 'English', 'Marathi'],
        email: 'guardian.kabir@demo.cinemacrew.app',
        phone: _phone(27),
        photo: '',
        portfolio: [_w('theatre'), _w('audience')],
        joinedAt: _daysAgo(5),
        projects: [_proj('Tiffin Box Detectives', 'Series regular', 2024, 'Web Series', 'desk')],
      ),
    ];

/// Profile that belongs to the "Continue as Demo User" account.
Professional buildDemoUserProfile() => Professional(
      id: 'pro_demo',
      name: 'Aarav Sharma',
      craftId: 'directors',
      city: 'Hyderabad',
      experienceYears: 3,
      headline: 'Emerging director making his first independent feature.',
      about:
          'Aarav is an emerging director who has made four short films and assisted on two features. He is currently '
          'developing his debut independent feature, a coming-of-age story set in old Hyderabad.',
      skills: ['Short films', 'Screenwriting', 'Storyboarding'],
      languages: ['Telugu', 'Hindi', 'English'],
      email: 'demo@cinemacrew.app',
      phone: '+91 00000 12345',
      photo: SampleMedia.still(8),
      portfolio: [SampleMedia.work('clapper'), SampleMedia.work('heritage'), SampleMedia.work('street')],
      joinedAt: DateTime.now().subtract(const Duration(days: 10)),
      isUserCreated: true,
      gender: Gender.male,
      playingAgeMin: 24,
      playingAgeMax: 32,
      heightCm: 178,
      projects: [
        _proj('Charminar at Dawn', 'Writer–Director', 2024, 'Short Film', 'heritage'),
      ],
    );
