import '../../core/constants/social_images.dart';
import '../models/social/social_models.dart';

/// Seed content for the social app.
///
/// Everything is in-memory for now: this is the seam where a real backend
/// (REST via ApiService, or Firebase/Supabase) would plug in later. The
/// controller only talks to this class, so swapping the source doesn't touch
/// any UI.
///
/// All quotes and captions here are original copy written for this app.
class SocialRepository {
  static const meId = 'me';

  static const categories = ['Discipline', 'Mindset', 'Fitness', 'Hustle', 'Recovery', 'Gratitude'];

  /// Rotates daily on the Daily Fuel card.
  static const dailyFuel = [
    "You don't need a new year. You need a new hour.",
    'Small reps, repeated, become a different person.',
    'The version of you that wins is built on the days nobody is watching.',
    'Tired is a feeling. Done is a decision.',
    'Show up rough. Polish later.',
    'Your future self is watching. Give them something to thank you for.',
    "Don't count the days. Stack them.",
    "Start before you feel ready. Ready is something you become on the way.",
    'One page. One mile. One call. Today.',
    'Rest is part of the program, not a break from it.',
    'Progress hides in boring places.',
    'Keep the promise you made to yourself at 5am.',
  ];

  /// Auto-replies used in the DM demo so conversations feel alive.
  static const encouragements = [
    "Let's go! Proud of you 🔥",
    'Keep stacking those days 💪',
    "Needed this today, thank you 🙏",
    'Same energy tomorrow. No days off from showing up.',
    "You've got this. Check in with me tonight?",
  ];

  static DateTime _ago({int m = 0, int h = 0, int d = 0}) =>
      DateTime.now().subtract(Duration(minutes: m, hours: h, days: d));

  List<AppUser> users() => [
        AppUser(
          id: meId,
          username: 'my.stronghold',
          name: 'You',
          avatar: SocialImages.avatar(12),
          bio: 'Building a stronger me, one day at a time.\nDaily Fuel streak below 👇',
          followers: 214,
          following: 6,
          streak: 6,
          goals: const ['Run a half marathon', 'Read 24 books', 'Wake up at 5:30'],
          highlights: [
            Highlight('Runs', SocialImages.photo('hl-runs', w: 300, h: 300)),
            Highlight('Books', SocialImages.photo('hl-books', w: 300, h: 300)),
            Highlight('Wins', SocialImages.photo('hl-wins', w: 300, h: 300)),
          ],
        ),
        AppUser(
          id: 'ama',
          username: 'ama.lifts',
          name: 'Ama Mensah',
          avatar: SocialImages.avatar(47),
          bio: 'Strength coach. I help busy people get strong in 3 hours a week.\nCoaching ↓',
          followers: 184200,
          following: 312,
          streak: 211,
          verified: true,
          goals: const ['Deadlift 2.5× bodyweight', 'Coach 1,000 clients'],
          highlights: [
            Highlight('Programs', SocialImages.photo('ama-hl1', w: 300, h: 300)),
            Highlight('Clients', SocialImages.photo('ama-hl2', w: 300, h: 300)),
            Highlight('Q&A', SocialImages.photo('ama-hl3', w: 300, h: 300)),
            Highlight('Meals', SocialImages.photo('ama-hl4', w: 300, h: 300)),
          ],
        ),
        AppUser(
          id: 'discipline',
          username: 'daily.discipline',
          name: 'Daily Discipline',
          avatar: SocialImages.avatar(68),
          bio: 'One reminder a day. That is the whole page.',
          followers: 1240000,
          following: 4,
          streak: 1022,
          verified: true,
          goals: const ['Post one reminder every day'],
        ),
        AppUser(
          id: 'kevo',
          username: 'kevo.runs',
          name: 'Kevin Otieno',
          avatar: SocialImages.avatar(13),
          bio: 'Marathoner in training 🏃🏾‍♂️ Nairobi · 4:12 → sub-3:30',
          followers: 8900,
          following: 540,
          streak: 58,
          goals: const ['Sub 3:30 marathon', 'Run every continent'],
          highlights: [
            Highlight('Race day', SocialImages.photo('kevo-hl1', w: 300, h: 300)),
            Highlight('Long runs', SocialImages.photo('kevo-hl2', w: 300, h: 300)),
          ],
        ),
        AppUser(
          id: 'mara',
          username: 'mindset.mara',
          name: 'Mara Lind',
          avatar: SocialImages.avatar(45),
          bio: 'Writing about habits, focus and being kind to yourself while you grow.',
          followers: 62100,
          following: 220,
          streak: 140,
          verified: true,
          goals: const ['Finish book #2', 'Journal every morning'],
        ),
        AppUser(
          id: 'hustle',
          username: 'hustle.house',
          name: 'Hustle House',
          avatar: SocialImages.avatar(59),
          bio: 'Founders, builders, side-project people. Ship something this week.',
          followers: 33400,
          following: 90,
          streak: 87,
        ),
        AppUser(
          id: 'zuri',
          username: 'zuri.reads',
          name: 'Zuri Wanjiku',
          avatar: SocialImages.avatar(44),
          bio: '52 books a year 📚 gratitude lists on Sundays',
          followers: 15200,
          following: 410,
          streak: 33,
          goals: const ['52 books in 2026'],
        ),
        AppUser(
          id: 'tomas',
          username: 'tomas.climbs',
          name: 'Tomás Reyes',
          avatar: SocialImages.avatar(53),
          bio: 'Climber. Afraid of heights. Climbing anyway.',
          followers: 4100,
          following: 380,
          streak: 19,
        ),
        AppUser(
          id: 'fiveam',
          username: 'the.5am.circle',
          name: 'The 5AM Circle',
          avatar: SocialImages.avatar(60),
          bio: 'Morning people and people trying to become one. Daily 5am check-in.',
          followers: 98700,
          following: 12,
          streak: 400,
          verified: true,
        ),
        AppUser(
          id: 'nia',
          username: 'nia.restores',
          name: 'Nia Achieng',
          avatar: SocialImages.avatar(48),
          bio: 'Mobility, breathwork and rest. Recovery is training too.',
          followers: 27600,
          following: 260,
          streak: 75,
        ),
      ];

  List<Post> posts() {
    String p(String seed) => SocialImages.photo(seed);
    String v(String seed) => SocialImages.portrait(seed);
    return [
      Post(
        id: 'p1',
        authorId: 'ama',
        kind: PostKind.photo,
        category: 'Fitness',
        location: 'Westlands, Nairobi',
        images: [p('ama-squat'), p('ama-plates'), p('ama-chalk')],
        caption:
            "6 months ago this bar felt impossible. Nobody saw the 140 sessions in between. Swipe for the boring part, it's the part that actually worked. #strength #consistency",
        baseFuel: 12480,
        createdAt: _ago(h: 2),
      ),
      Post(
        id: 'p2',
        authorId: 'discipline',
        kind: PostKind.quote,
        category: 'Discipline',
        quote: 'Tired is a feeling.\nDone is a decision.',
        quoteBg: 0,
        caption: 'Save this for the 4pm slump. #discipline',
        baseFuel: 88310,
        createdAt: _ago(h: 4),
      ),
      Post(
        id: 'p3',
        authorId: 'kevo',
        kind: PostKind.win,
        category: 'Fitness',
        images: [p('kevo-longrun')],
        winDay: 30,
        winTotal: 100,
        winLabel: '100 days of running',
        location: 'Karura Forest',
        caption: 'Day 30. Legs are cooked, head is clear. 70 to go. Who is running with me tomorrow? 🏃🏾‍♂️',
        baseFuel: 1204,
        createdAt: _ago(h: 6),
      ),
      Post(
        id: 'p4',
        authorId: 'mara',
        kind: PostKind.photo,
        category: 'Mindset',
        images: [p('mara-journal')],
        caption:
            "Three questions I ask every morning:\n1. What would make today a win?\n2. What am I avoiding?\n3. Who can I help?\nWrite them on a sticky note. That's the whole hack.",
        baseFuel: 9340,
        createdAt: _ago(h: 9),
      ),
      Post(
        id: 'p5',
        authorId: 'hustle',
        kind: PostKind.quote,
        category: 'Hustle',
        quote: 'Ship the ugly version.\nThe pretty one only exists after.',
        quoteBg: 2,
        caption: 'What are you shipping this week? Drop it below 👇 #buildinpublic',
        baseFuel: 5120,
        createdAt: _ago(h: 14),
      ),
      Post(
        id: 'p6',
        authorId: 'zuri',
        kind: PostKind.photo,
        category: 'Gratitude',
        images: [p('zuri-books'), p('zuri-tea')],
        caption: 'Sunday gratitude list: slow mornings, a finished book (#31!), and friends who check in. What is on yours?',
        baseFuel: 2210,
        createdAt: _ago(d: 1),
      ),
      Post(
        id: 'p7',
        authorId: 'tomas',
        kind: PostKind.win,
        category: 'Mindset',
        images: [p('tomas-wall')],
        winDay: 12,
        winTotal: 12,
        winLabel: 'Topped the route I fell off for 12 weeks',
        caption: 'Fell off this wall twelve weeks in a row. Week thirteen I stopped looking down. ✅',
        baseFuel: 860,
        createdAt: _ago(d: 1, h: 5),
      ),
      Post(
        id: 'p8',
        authorId: 'nia',
        kind: PostKind.photo,
        category: 'Recovery',
        images: [p('nia-stretch')],
        caption: 'Rest day is not a lazy day. 10 minutes of mobility tonight and your body will thank you tomorrow. #recovery',
        baseFuel: 3140,
        createdAt: _ago(d: 2),
      ),
      Post(
        id: 'p9',
        authorId: 'fiveam',
        kind: PostKind.quote,
        category: 'Discipline',
        quote: 'Keep the promise you made\nto yourself at 5am.',
        quoteBg: 1,
        caption: "Tomorrow's check-in opens at 5:00. Who's in? ☀️",
        baseFuel: 22450,
        createdAt: _ago(d: 2, h: 6),
      ),
      Post(
        id: 'p10',
        authorId: 'me',
        kind: PostKind.win,
        category: 'Discipline',
        images: [p('my-first-week')],
        winDay: 6,
        winTotal: 30,
        winLabel: '30 days of 5:30 wake-ups',
        caption: 'Six days in. Hardest part is the first 30 seconds.',
        baseFuel: 48,
        createdAt: _ago(d: 3),
      ),
      Post(
        id: 'p11',
        authorId: 'me',
        kind: PostKind.quote,
        category: 'Mindset',
        quote: "Don't count the days.\nStack them.",
        quoteBg: 3,
        caption: 'Reminder to myself.',
        baseFuel: 31,
        createdAt: _ago(d: 5),
      ),
      Post(
        id: 'p12',
        authorId: 'me',
        kind: PostKind.photo,
        category: 'Fitness',
        images: [p('my-run')],
        caption: 'First 10K without stopping 🏁',
        baseFuel: 77,
        createdAt: _ago(d: 9),
      ),

      // Sparks — full-screen vertical posts.
      Post(
        id: 's1',
        authorId: 'discipline',
        kind: PostKind.quote,
        category: 'Discipline',
        isSpark: true,
        images: [v('spark-dawn')],
        quote: 'Nobody is coming\nto do it for you.\nGood. That means\nit gets to be yours.',
        caption: 'Watch this before you hit snooze. #discipline',
        audio: 'Original audio · daily.discipline',
        baseFuel: 241000,
        createdAt: _ago(h: 3),
      ),
      Post(
        id: 's2',
        authorId: 'ama',
        kind: PostKind.quote,
        category: 'Fitness',
        isSpark: true,
        images: [v('spark-gym')],
        quote: 'You will never regret\nthe workout you\nalmost skipped.',
        caption: '45 minutes. That is all it takes today. #gymmotivation',
        audio: 'Heavy Morning · ama.lifts',
        baseFuel: 54300,
        createdAt: _ago(h: 8),
      ),
      Post(
        id: 's3',
        authorId: 'mara',
        kind: PostKind.quote,
        category: 'Mindset',
        isSpark: true,
        images: [v('spark-sea')],
        quote: 'Be patient with\nthe person you\nare becoming.',
        caption: 'Growth is slow from the inside. Keep going. 🌊',
        audio: 'Calm Tide · mindset.mara',
        baseFuel: 38900,
        createdAt: _ago(d: 1),
      ),
      Post(
        id: 's4',
        authorId: 'hustle',
        kind: PostKind.quote,
        category: 'Hustle',
        isSpark: true,
        images: [v('spark-city')],
        quote: 'Your 9 to 5 pays the bills.\nYour 5 to 9\nbuilds the dream.',
        caption: 'Tag the friend who is building something on the side.',
        audio: 'Night Shift · hustle.house',
        baseFuel: 17200,
        createdAt: _ago(d: 2),
      ),
      Post(
        id: 's5',
        authorId: 'kevo',
        kind: PostKind.quote,
        category: 'Fitness',
        isSpark: true,
        images: [v('spark-track')],
        quote: 'Slow miles\nare still miles.',
        caption: 'Easy pace counts. Get out the door. 🏃🏾‍♂️',
        audio: 'Original audio · kevo.runs',
        baseFuel: 6100,
        createdAt: _ago(d: 3),
      ),
    ];
  }

  List<Comment> comments() => [
        Comment(id: 'c1', postId: 'p1', authorId: 'kevo', text: 'The 140 sessions part 🔥 needed to hear it', createdAt: _ago(h: 1), likes: 42),
        Comment(id: 'c2', postId: 'p1', authorId: 'zuri', text: 'This is the energy I am taking into Monday', createdAt: _ago(m: 50), likes: 12),
        Comment(id: 'c3', postId: 'p1', authorId: 'nia', text: "Don't forget to deload, legend 😄", createdAt: _ago(m: 20), likes: 8),
        Comment(id: 'c4', postId: 'p2', authorId: 'hustle', text: 'Printing this for the office wall', createdAt: _ago(h: 3), likes: 310),
        Comment(id: 'c5', postId: 'p2', authorId: 'mara', text: 'And sometimes done means rest. Both are decisions 💛', createdAt: _ago(h: 2), likes: 540),
        Comment(id: 'c6', postId: 'p3', authorId: 'ama', text: "I'm in for tomorrow, 6am?", createdAt: _ago(h: 5), likes: 21),
        Comment(id: 'c7', postId: 'p3', authorId: 'tomas', text: '30 days is no joke. Keep going!', createdAt: _ago(h: 4), likes: 5),
        Comment(id: 'c8', postId: 'p4', authorId: 'zuri', text: 'Number 2 got me 😅', createdAt: _ago(h: 7), likes: 88),
        Comment(id: 'c9', postId: 'p10', authorId: 'fiveam', text: 'Welcome to the circle ☀️', createdAt: _ago(d: 2), likes: 3),
      ];

  List<StoryGroup> stories() => [
        StoryGroup(userId: 'ama', stories: [
          Story(id: 'st1', image: SocialImages.portrait('st-ama-1'), createdAt: _ago(h: 1), text: 'Leg day. No excuses.'),
          Story(id: 'st2', image: SocialImages.portrait('st-ama-2'), createdAt: _ago(m: 40)),
        ]),
        StoryGroup(userId: 'fiveam', stories: [
          Story(id: 'st3', image: SocialImages.portrait('st-5am-1'), createdAt: _ago(h: 3), text: '5:00. Check-in is open ☀️'),
        ]),
        StoryGroup(userId: 'kevo', stories: [
          Story(id: 'st4', image: SocialImages.portrait('st-kevo-1'), createdAt: _ago(h: 5), text: 'Day 30 ✅'),
          Story(id: 'st5', image: SocialImages.portrait('st-kevo-2'), createdAt: _ago(h: 4)),
          Story(id: 'st6', image: SocialImages.portrait('st-kevo-3'), createdAt: _ago(h: 2), text: 'Ice bath time 🥶'),
        ]),
        StoryGroup(userId: 'mara', stories: [
          Story(id: 'st7', image: SocialImages.portrait('st-mara-1'), createdAt: _ago(h: 6), text: "Today's question: what are you avoiding?"),
        ]),
        StoryGroup(userId: 'zuri', stories: [
          Story(id: 'st8', image: SocialImages.portrait('st-zuri-1'), createdAt: _ago(h: 8), text: 'Book #31 done 📚'),
        ]),
        StoryGroup(userId: 'hustle', stories: [
          Story(id: 'st9', image: SocialImages.portrait('st-hustle-1'), createdAt: _ago(h: 10), text: 'Shipped > perfect'),
        ]),
        StoryGroup(userId: 'nia', stories: [
          Story(id: 'st10', image: SocialImages.portrait('st-nia-1'), createdAt: _ago(h: 12), text: 'Breathe in 4, hold 4, out 6'),
        ]),
      ];

  List<Activity> activity() => [
        Activity(type: ActivityType.milestone, actorId: meId, createdAt: _ago(m: 30), text: 'You are on a 6-day Daily Fuel streak. One more day for your first 🔥 week badge.'),
        Activity(type: ActivityType.fuel, actorId: 'ama', postId: 'p10', createdAt: _ago(h: 1)),
        Activity(type: ActivityType.follow, actorId: 'tomas', createdAt: _ago(h: 3)),
        Activity(type: ActivityType.comment, actorId: 'fiveam', postId: 'p10', createdAt: _ago(d: 2), text: 'Welcome to the circle ☀️'),
        Activity(type: ActivityType.mention, actorId: 'kevo', postId: 'p3', createdAt: _ago(d: 2), text: 'running with @my.stronghold tomorrow?'),
        Activity(type: ActivityType.follow, actorId: 'nia', createdAt: _ago(d: 3)),
        Activity(type: ActivityType.fuel, actorId: 'zuri', postId: 'p11', createdAt: _ago(d: 4)),
        Activity(type: ActivityType.fuel, actorId: 'mara', postId: 'p12', createdAt: _ago(d: 8)),
        Activity(type: ActivityType.follow, actorId: 'hustle', createdAt: _ago(d: 10)),
      ];

  Map<String, List<Message>> conversations() => {
        'kevo': [
          Message(fromMe: false, text: 'Bro you still on for the 6am run?', at: _ago(h: 2)),
          Message(fromMe: true, text: "Yes! I'll be at the gate 5:50", at: _ago(h: 2)),
          Message(fromMe: false, text: "Let's gooo 🏃🏾‍♂️", at: _ago(h: 1)),
        ],
        'mara': [
          Message(fromMe: true, text: 'Your morning questions post changed my week, thank you', at: _ago(d: 1)),
          Message(fromMe: false, text: 'That makes me so happy 💛 which question hit hardest?', at: _ago(h: 20)),
        ],
        'ama': [
          Message(fromMe: false, text: 'Saw your 10K! Want a strength plan to go with it?', at: _ago(d: 3)),
        ],
        'zuri': [
          Message(fromMe: false, text: 'Reading buddy check-in: what page are you on?', at: _ago(d: 4)),
          Message(fromMe: true, text: '212! Finishing it this weekend', at: _ago(d: 4)),
        ],
      };

  /// Ids of accounts the current user follows at start.
  Set<String> initialFollowing() => {'ama', 'discipline', 'kevo', 'mara', 'zuri', 'fiveam'};
}
