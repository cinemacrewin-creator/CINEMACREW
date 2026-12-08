import '../models/opportunity.dart';
import 'sample_media.dart';

// All production houses, projects and postings are fictional.

DateTime _in(int days, [int hour = 18]) {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day, hour).add(Duration(days: days));
}

DateTime _ago(int days) => DateTime.now().subtract(Duration(days: days, hours: 3));

String _w(String n) => SampleMedia.work(n);

/// The demo user's account id (see MockAuthRepository).
const demoUserId = 'user_demo';

List<Opportunity> buildMockOpportunities() => [
      Opportunity(
        id: 'opp_001',
        type: OpportunityType.audition,
        title: 'Lead actress — “Charminar at Dawn”',
        roleName: 'Zara, 24 — a headstrong photographer',
        organiser: 'Aarav Sharma Films',
        postedById: demoUserId,
        poster: _w('heritage'),
        city: 'Hyderabad',
        venue: 'Lamakaan, Banjara Hills',
        description:
            'Independent coming-of-age feature set in the old city of Hyderabad. We are looking for a lead actress who '
            'can carry long, dialogue-heavy takes in Telugu and Hindi. Prepare a 2-minute monologue of your choice; '
            'shortlisted actors will receive scenes one week before the audition.',
        eventDate: _in(12, 10),
        deadline: _in(5),
        postedAt: _ago(3),
        crafts: ['actors'],
        gender: Gender.female,
        ageMin: 20,
        ageMax: 28,
        languages: ['Telugu', 'Hindi'],
        minExperience: 1,
        compensation: 'Paid · ₹8,000 / shoot day',
      ),
      Opportunity(
        id: 'opp_002',
        type: OpportunityType.audition,
        title: 'Male lead — crime thriller series',
        roleName: 'ACP Raghav Desai, 32–38',
        organiser: 'Monsoon Frame Pictures',
        postedById: 'org_monsoon',
        poster: _w('street'),
        city: 'Mumbai',
        venue: 'Studio 4, Andheri West',
        description:
            'Eight-episode streaming thriller. The character is a restrained, physically capable police officer. Actors '
            'should be comfortable with action sequences (choreographed with a stunt team). Self-tapes accepted for the '
            'first round.',
        eventDate: _in(7, 11),
        deadline: _in(2),
        postedAt: _ago(6),
        crafts: ['actors'],
        gender: Gender.male,
        ageMin: 30,
        ageMax: 40,
        languages: ['Hindi'],
        minExperience: 3,
        compensation: 'Paid · per-episode fee',
      ),
      Opportunity(
        id: 'opp_003',
        type: OpportunityType.audition,
        title: 'Young performers for a festive ad film',
        roleName: 'Siblings, 8–16',
        organiser: 'Saffron Slate Media',
        postedById: 'org_saffron',
        poster: _w('crowd'),
        city: 'Bengaluru',
        venue: 'Indiranagar studio',
        description:
            'A warm, festive ad film for a national brand. We are casting children and teens to play siblings. A parent or '
            'guardian must accompany performers under 18.',
        eventDate: _in(10, 9),
        deadline: _in(8),
        postedAt: _ago(2),
        crafts: ['actors', 'dancers'],
        ageMin: 8,
        ageMax: 16,
        compensation: 'Paid · ₹15,000 flat',
      ),
      Opportunity(
        id: 'opp_004',
        type: OpportunityType.crewCall,
        title: 'Director for a Telugu indie music video',
        organiser: 'Deccan Reel Co.',
        postedById: 'org_deccan',
        poster: _w('concert_lights'),
        city: 'Hyderabad',
        venue: 'Shoot across Hyderabad · 2 days',
        description:
            'An independent artist is releasing a four-minute Telugu single and needs a director with a strong visual '
            'voice. Share links to short films or music videos you have directed.',
        eventDate: _in(18, 8),
        deadline: _in(6),
        postedAt: _ago(1),
        crafts: ['directors'],
        languages: ['Telugu'],
        minExperience: 2,
        compensation: 'Fixed fee · ₹1.2 lakh',
      ),
      Opportunity(
        id: 'opp_005',
        type: OpportunityType.crewCall,
        title: 'Second-unit director — action schedule',
        organiser: 'Seventh Take Productions',
        postedById: 'org_seventh',
        poster: _w('road'),
        city: 'Mumbai',
        venue: 'Film City, Goregaon · 12 days',
        description:
            'A second-unit director to lead vehicle and crowd sequences for a Hindi feature, working with the action '
            'director and DOP.',
        eventDate: _in(25, 7),
        deadline: _in(9),
        postedAt: _ago(5),
        crafts: ['directors', 'assistant_directors'],
        languages: ['Hindi'],
        minExperience: 3,
        compensation: 'Paid · weekly rate',
      ),
      Opportunity(
        id: 'opp_006',
        type: OpportunityType.crewCall,
        title: 'DOP for an indie feature (10 shoot days)',
        organiser: 'Ghats & Grain Films',
        postedById: 'org_ghats',
        poster: _w('forest'),
        city: 'Kochi',
        venue: 'Wayanad locations',
        description:
            'A small-crew Malayalam drama shot mostly in natural light in the forests of Wayanad. Kit is provided; share '
            'your reel and a lighting philosophy note.',
        eventDate: _in(30, 6),
        deadline: _in(11),
        postedAt: _ago(4),
        crafts: ['cinematographers'],
        languages: ['Malayalam'],
        minExperience: 5,
        compensation: 'Paid · ₹25,000 / day',
      ),
      Opportunity(
        id: 'opp_007',
        type: OpportunityType.crewCall,
        title: 'Background dancers — song shoot',
        organiser: 'Kaveri Talkies',
        postedById: 'org_kaveri',
        poster: _w('street_dance'),
        city: 'Chennai',
        venue: 'AVM-style floor, Vadapalani · 3 days',
        description: 'Twenty dancers for a high-energy folk-fusion song. Rehearsals start two days before the shoot.',
        eventDate: _in(6, 7),
        deadline: _in(1),
        postedAt: _ago(7),
        crafts: ['dancers', 'choreographers'],
        ageMin: 18,
        ageMax: 30,
        compensation: 'Paid · ₹4,500 / day',
      ),
      Opportunity(
        id: 'opp_008',
        type: OpportunityType.event,
        title: 'Screenwriting workshop with industry mentors',
        organiser: 'Lantern Lane Films',
        postedById: 'org_lantern',
        poster: _w('pen'),
        city: 'Pune',
        venue: 'Koregaon Park · 2-day intensive',
        description:
            'Two days of structure, character and pitching sessions led by working screenwriters, with a pitch round at '
            'the end. Open to all members.',
        eventDate: _in(15, 10),
        deadline: _in(10),
        postedAt: _ago(2),
        compensation: 'Free · 40 seats',
      ),
      Opportunity(
        id: 'opp_009',
        type: OpportunityType.event,
        title: 'Indie screening night & crew meetup',
        organiser: 'Blue Lotus Studios',
        postedById: 'org_bluelotus',
        poster: _w('cinema_neon'),
        city: 'Hyderabad',
        venue: 'Prasad Labs preview theatre',
        description:
            'Screening of three independent shorts followed by an open crew meetup. Bring your showreel QR — producers '
            'and casting directors will attend.',
        eventDate: _in(4, 19),
        deadline: _in(3),
        postedAt: _ago(1),
        compensation: 'Free entry',
      ),
      Opportunity(
        id: 'opp_010',
        type: OpportunityType.event,
        title: 'Masterclass: shooting with natural light',
        organiser: 'Ghats & Grain Films',
        postedById: 'org_ghats',
        poster: _w('camera_lens'),
        city: 'Kochi',
        venue: 'Fort Kochi · half day',
        description: 'A hands-on masterclass on available-light cinematography for cinematographers and stills photographers.',
        eventDate: _in(20, 9),
        deadline: _in(14),
        postedAt: _ago(3),
        crafts: ['cinematographers', 'photographers'],
        compensation: 'Free · 25 seats',
      ),
      // Awaiting admin review — shows up in the admin queue.
      Opportunity(
        id: 'opp_011',
        type: OpportunityType.audition,
        title: 'Voice artists for an animated series',
        organiser: 'Saffron Slate Media',
        postedById: 'org_saffron',
        poster: _w('mic'),
        city: 'Mumbai',
        venue: 'Remote first round',
        description: 'Voice casting for a 26-episode animated series for children. Submit two character voice samples.',
        eventDate: _in(16, 11),
        deadline: _in(12),
        postedAt: _ago(0),
        crafts: ['singers', 'actors'],
        languages: ['Hindi', 'English'],
        compensation: 'Paid · per episode',
        status: PostingStatus.pending,
      ),
    ];

List<Application> buildMockApplications() => [
      // Applicants on the demo user's own casting call.
      Application(
        id: 'app_001',
        opportunityId: 'opp_001',
        professionalId: 'pro_002',
        note: 'Bilingual in Telugu and Hindi — I can share a self-tape this week.',
        status: ApplicationStatus.shortlisted,
        appliedAt: _ago(2),
        updatedAt: _ago(1),
      ),
      Application(
        id: 'app_002',
        opportunityId: 'opp_001',
        professionalId: 'pro_022',
        note: 'Trained dancer moving into acting; comfortable with long takes.',
        appliedAt: _ago(1),
        updatedAt: _ago(1),
      ),
      Application(
        id: 'app_003',
        opportunityId: 'opp_001',
        professionalId: 'pro_008',
        note: 'Theatre background, fluent in Hindi.',
        appliedAt: _ago(0),
        updatedAt: _ago(0),
      ),
      // The demo user's own application, already moving through the pipeline.
      Application(
        id: 'app_004',
        opportunityId: 'opp_005',
        professionalId: 'pro_demo',
        note: 'Assisted on two action-heavy features; happy to share previs.',
        status: ApplicationStatus.shortlisted,
        appliedAt: _ago(4),
        updatedAt: _ago(1),
      ),
      // Other members' activity (for organiser counts).
      Application(id: 'app_005', opportunityId: 'opp_002', professionalId: 'pro_001', appliedAt: _ago(3), updatedAt: _ago(3)),
      Application(id: 'app_006', opportunityId: 'opp_002', professionalId: 'pro_015', appliedAt: _ago(2), updatedAt: _ago(2)),
      Application(id: 'app_007', opportunityId: 'opp_006', professionalId: 'pro_004', appliedAt: _ago(2), updatedAt: _ago(2)),
      Application(id: 'app_008', opportunityId: 'opp_007', professionalId: 'pro_022', appliedAt: _ago(1), updatedAt: _ago(1)),
      Application(id: 'app_009', opportunityId: 'opp_007', professionalId: 'pro_009', appliedAt: _ago(4), updatedAt: _ago(4)),
    ];
