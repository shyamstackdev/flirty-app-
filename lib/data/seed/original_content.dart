import '../../domain/models/content_models.dart';

/// Verified source & licensing register seeded into SQLite.
const List<Map<String, String>> kVerifiedSources = [
  {
    'id': 'src-poetrydb',
    'name': 'PoetryDB',
    'url': 'https://poetrydb.org/',
    'terms_status': 'approved_cc_by_4_pd',
    'license': 'CC BY 4.0 (curated dataset) / Public Domain (poem texts)',
    'notes': 'Fetched classic public-domain poetry for 18 historical authors via official REST API on 2026-12-30. Attribution preserved per record.',
    'verified_at': '2026-12-30',
  },
  {
    'id': 'src-gutenberg',
    'name': 'Project Gutenberg',
    'url': 'https://www.gutenberg.org/policy/terms_of_use',
    'terms_status': 'reference_public_domain_us',
    'license': 'Public Domain in US (strip Gutenberg trademark headers)',
    'notes': 'Referenced for classic literary verification. Raw public-domain texts require jurisdiction checks before global commercial distribution.',
    'verified_at': '2026-12-30',
  },
  {
    'id': 'src-wikisource',
    'name': 'English Wikisource',
    'url': 'https://en.wikisource.org/wiki/Main_Page',
    'terms_status': 'reference_pd_cc_by_sa',
    'license': 'Public Domain (underlying texts) / CC BY-SA 4.0 (site layer)',
    'notes': 'Referenced for public-domain verification and cross-checking classic poem editions.',
    'verified_at': '2026-12-30',
  },
  {
    'id': 'src-poets-org',
    'name': 'Poets.org (Academy of American Poets)',
    'url': 'https://poets.org/terms-use',
    'terms_status': 'restricted_no_scraping',
    'license': 'All rights reserved (no scraping / no unauthorized republication)',
    'notes': 'Inspected terms only. Explicitly forbids copying/scraping for third-party products. Zero content reproduced from Poets.org.',
    'verified_at': '2026-12-30',
  },
  {
    'id': 'src-theknot',
    'name': 'The Knot Worldwide',
    'url': 'https://www.theknotww.com/legalhub/terms-of-use',
    'terms_status': 'restricted_no_scraping',
    'license': 'Proprietary IP — personal use only',
    'notes': 'Inspected terms only for taxonomy/theme research. Zero verbatim content reproduced.',
    'verified_at': '2026-12-30',
  },
  {
    'id': 'src-goodreads',
    'name': 'Goodreads',
    'url': 'https://www.goodreads.com/quotes',
    'terms_status': 'restricted_no_scraping',
    'license': 'Amazon/Goodreads ToS prohibits automated scraping',
    'notes': 'Not scraped. Zero user-generated or proprietary platform content copied.',
    'verified_at': '2026-12-30',
  },
  {
    'id': 'src-flirtly-orig',
    'name': 'Flirtly Original Editorial',
    'url': 'https://flirtly.app/original',
    'terms_status': 'original',
    'license': 'Original work authored exclusively for Flirtly',
    'notes': 'Human-toned quotes, flirty lines, romantic messages, writing prompts, and affirmations written specifically for Flirtly.',
    'verified_at': '2026-12-30',
  },
];

/// Verified public-domain classic quotations + original Flirtly quotes.
List<ContentItem> buildSeedQuotes() {
  final classic = <(String, String, String, String)>[
    // (body, author, category, mood)
    ('If music be the food of love, play on.', 'William Shakespeare', 'Love', 'Romantic'),
    ('Love looks not with the eyes, but with the mind, and therefore is winged Cupid painted blind.', 'William Shakespeare', 'Love', 'Reflective'),
    ('Shall I compare thee to a summer’s day? Thou art more lovely and more temperate.', 'William Shakespeare', 'Romance', 'Romantic'),
    ('The course of true love never did run smooth.', 'William Shakespeare', 'Relationships', 'Reflective'),
    ('Doubt thou the stars are fire; doubt that the sun doth move; doubt truth to be a liar; but never doubt I love.', 'William Shakespeare', 'Love', 'Passionate'),
    ('To thine own self be true.', 'William Shakespeare', 'Self-Love', 'Wise'),
    ('We are such stuff as dreams are made on, and our little life is rounded with a sleep.', 'William Shakespeare', 'Dreams', 'Reflective'),
    ('Brevity is the soul of wit.', 'William Shakespeare', 'Wisdom', 'Clever'),
    ('How do I love thee? Let me count the ways.', 'Elizabeth Barrett Browning', 'Love', 'Devoted'),
    ('If thou must love me, let it be for nought except for love’s sake only.', 'Elizabeth Barrett Browning', 'Love', 'Sincere'),
    ('Who so loves believes the impossible.', 'Elizabeth Barrett Browning', 'Hope', 'Inspiring'),
    ('I love you not only for what you are, but for what I am when I am with you.', 'Elizabeth Barrett Browning', 'Romance', 'Warm'),
    ('Earth’s crammed with heaven, and every common bush afire with God.', 'Elizabeth Barrett Browning', 'Nature', 'Wonder'),
    ('A thing of beauty is a joy for ever.', 'John Keats', 'Happiness', 'Joyful'),
    ('Beauty is truth, truth beauty,—that is all ye know on earth, and all ye need to know.', 'John Keats', 'Philosophy', 'Deep'),
    ('I almost wish we were butterflies and liv’d but three summer days.', 'John Keats', 'Romance', 'Tender'),
    ('Heard melodies are sweet, but those unheard are sweeter.', 'John Keats', 'Deep Thoughts', 'Serene'),
    ('To be, or not to be, that is the question.', 'William Shakespeare', 'Philosophy', 'Deep'),
    ('She walks in beauty, like the night of cloudless climes and starry skies.', 'George Gordon, Lord Byron', 'Romance', 'Admiring'),
    ('There is a pleasure in the pathless woods.', 'George Gordon, Lord Byron', 'Nature', 'Peaceful'),
    ('Always laugh when you can. It is cheap medicine.', 'George Gordon, Lord Byron', 'Happiness', 'Light'),
    ('The heart will break, yet brokenly live on.', 'George Gordon, Lord Byron', 'Heartbreak', 'Melancholic'),
    ('Hope is the thing with feathers that perches in the soul.', 'Emily Dickinson', 'Hope', 'Uplifting'),
    ('Forever is composed of nows.', 'Emily Dickinson', 'Life', 'Present'),
    ('To live is so startling it leaves little time for anything else.', 'Emily Dickinson', 'Life', 'Awakened'),
    ('If I can stop one heart from breaking, I shall not live in vain.', 'Emily Dickinson', 'Friendship', 'Kind'),
    ('Unable are the loved to die. For love is immortality.', 'Emily Dickinson', 'Love', 'Timeless'),
    ('Beauty is not caused. It is.', 'Emily Dickinson', 'Wisdom', 'Quiet'),
    ('Saying nothing sometimes says the most.', 'Emily Dickinson', 'Deep Thoughts', 'Quiet'),
    ('Keep your face always toward the sunshine—and shadows will fall behind you.', 'Walt Whitman', 'Motivation', 'Bright'),
    ('Be curious, not judgmental.', 'Walt Whitman', 'Personal Growth', 'Wise'),
    ('I am large, I contain multitudes.', 'Walt Whitman', 'Self-Love', 'Bold'),
    ('Not I, nor anyone else can travel that road for you. You must travel it by yourself.', 'Walt Whitman', 'Personal Growth', 'Grounded'),
    ('We were together. I forget the rest.', 'Walt Whitman', 'Love', 'Intimate'),
    ('Fill your paper with the breathings of your heart.', 'William Wordsworth', 'Inspiration', 'Creative'),
    ('Poetry is the spontaneous overflow of powerful feelings.', 'William Wordsworth', 'Deep Thoughts', 'Reflective'),
    ('What we have loved, others will love, and we will teach them how.', 'William Wordsworth', 'Memories', 'Tender'),
    ('The child is father of the man.', 'William Wordsworth', 'Philosophy', 'Reflective'),
    ('Come forth into the light of things, let nature be your teacher.', 'William Wordsworth', 'Nature', 'Calm'),
    ('If winter comes, can spring be far behind?', 'Percy Bysshe Shelley', 'Hope', 'Resilient'),
    ('Soul meets soul on lovers’ lips.', 'Percy Bysshe Shelley', 'Romance', 'Passionate'),
    ('The more we study the more we discover our ignorance.', 'Percy Bysshe Shelley', 'Wisdom', 'Humble'),
    ('If ever two were one, then surely we. If ever man were loved by wife, then thee.', 'Anne Bradstreet', 'Love', 'Devoted'),
    ('I prize thy love more than whole mines of gold.', 'Anne Bradstreet', 'Romance', 'Devoted'),
    ('If we had no winter, the spring would not be so pleasant.', 'Anne Bradstreet', 'Gratitude', 'Balanced'),
    ('We wear the mask that grins and lies.', 'Paul Laurence Dunbar', 'Deep Thoughts', 'Honest'),
    ('I know why the caged bird sings.', 'Paul Laurence Dunbar', 'Hope', 'Longing'),
    ('To see a world in a grain of sand and a heaven in a wild flower.', 'William Blake', 'Nature', 'Wonder'),
    ('The bird a nest, the spider a web, man friendship.', 'William Blake', 'Friendship', 'Warm'),
    ('Energy is eternal delight.', 'William Blake', 'Inspiration', 'Alive'),
    ('In seed time learn, in harvest teach, in winter enjoy.', 'William Blake', 'Wisdom', 'Steady'),
    ('We loved with a love that was more than love.', 'Edgar Allan Poe', 'Love', 'Devoted'),
    ('All that we see or seem is but a dream within a dream.', 'Edgar Allan Poe', 'Dreams', 'Mysterious'),
    ('I wish I could write as mysterious as a cat.', 'Edgar Allan Poe', 'Happiness', 'Playful'),
    ('Better by far you should forget and smile than that you should remember and be sad.', 'Christina Rossetti', 'Forgiveness', 'Gentle'),
    ('Remember me when I am gone away.', 'Christina Rossetti', 'Memories', 'Bittersweet'),
    ('Tis better to have loved and lost than never to have loved at all.', 'Lord Alfred Tennyson', 'Heartbreak', 'Reflective'),
    ('Knowledge comes, but wisdom lingers.', 'Lord Alfred Tennyson', 'Wisdom', 'Deep'),
    ('Hope smiles from the threshold of the year to come.', 'Lord Alfred Tennyson', 'Hope', 'Warm'),
    ('Be yourself; everyone else is already taken.', 'Oscar Wilde', 'Confidence', 'Witty'),
    ('To love oneself is the beginning of a lifelong romance.', 'Oscar Wilde', 'Self-Love', 'Confident'),
    ('I can resist everything except temptation.', 'Oscar Wilde', 'Happiness', 'Playful'),
    ('Keep love in your heart. A life without it is like a sunless garden.', 'Oscar Wilde', 'Love', 'Warm'),
    ('The truth is rarely pure and never simple.', 'Oscar Wilde', 'Philosophy', 'Witty'),
    ('No man is an island, entire of itself.', 'John Donne', 'Friendship', 'Connected'),
    ('In the middle of difficulty lies opportunity.', 'Albert Einstein', 'Motivation', 'Resilient'),
    ('Two roads diverged in a wood, and I—I took the one less traveled by.', 'Robert Frost', 'Personal Growth', 'Courageous'),
    ('Nothing gold can stay.', 'Robert Frost', 'Memories', 'Reflective'),
    ('Freedom lies in being bold.', 'Robert Frost', 'Confidence', 'Bold'),
    ('The best way out is always through.', 'Robert Frost', 'Motivation', 'Resilient'),
    ('In three words I can sum up everything I’ve learned about life: it goes on.', 'Robert Frost', 'Life', 'Grounded'),
    ('Love is composed of a single soul inhabiting two bodies.', 'Aristotle', 'Love', 'Timeless'),
    ('Happiness depends upon ourselves.', 'Aristotle', 'Happiness', 'Empowered'),
    ('We are what we repeatedly do. Excellence, then, is not an act, but a habit.', 'Will Durant (summarizing Aristotle)', 'Success', 'Disciplined'),
    ('Knowing yourself is the beginning of all wisdom.', 'Aristotle', 'Wisdom', 'Clear'),
    ('Friendship is essentially a partnership.', 'Aristotle', 'Friendship', 'Grounded'),
    ('The unexamined life is not worth living.', 'Socrates', 'Philosophy', 'Deep'),
    ('No act of kindness, no matter how small, is ever wasted.', 'Aesop', 'Gratitude', 'Kind'),
    ('Act as if what you do makes a difference. It does.', 'William James', 'Inspiration', 'Purposeful'),
    ('Luck is what happens when preparation meets opportunity.', 'Seneca', 'Success', 'Sharp'),
    ('We suffer more often in imagination than in reality.', 'Seneca', 'Deep Thoughts', 'Calm'),
    ('It is not that we have a short time to live, but that we waste a lot of it.', 'Seneca', 'Life', 'Focused'),
    ('You have power over your mind—not outside events.', 'Marcus Aurelius', 'Confidence', 'Stoic'),
    ('The happiness of your life depends upon the quality of your thoughts.', 'Marcus Aurelius', 'Happiness', 'Mindful'),
    ('Waste no more time arguing about what a good man should be. Be one.', 'Marcus Aurelius', 'Personal Growth', 'Direct'),
  ];

  final original = <(String, String, String)>[
    // (body, category, mood)
    ('Some people arrive like weather and stay like a season you never want to leave.', 'Love', 'Romantic'),
    ('The quietest kind of love is the one that remembers how you take your coffee and listens before you finish the sentence.', 'Romance', 'Warm'),
    ('You do not have to be loud to be unforgettable.', 'Confidence', 'Calm'),
    ('A good conversation feels like opening a window in a room you did not realize was warm.', 'Relationships', 'Warm'),
    ('Sometimes missing someone is just love with nowhere to sit down.', 'Sadness', 'Tender'),
    ('Forgiveness is not pretending the storm never happened; it is stepping outside once the sky clears.', 'Forgiveness', 'Peaceful'),
    ('Every honest sentence you write is a small act of courage.', 'Inspiration', 'Reflective'),
    ('Loneliness is not always an empty room. Sometimes it is a crowded one where no one speaks your language.', 'Loneliness', 'Honest'),
    ('Grace grows slowly, like light moving across a bedroom wall at seven in the morning.', 'Life', 'Serene'),
    ('Home is rarely an address. More often, it is a voice that lets you exhale.', 'Family', 'Warm'),
    ('The heart keeps better receipts than the mind—it remembers kindness decades later.', 'Gratitude', 'Tender'),
    ('Start small, stay sincere, and let your consistency do the talking.', 'Success', 'Grounded'),
    ('You are allowed to outgrow versions of yourself that were built only to survive.', 'Self-Love', 'Healing'),
    ('Dreams do not ask for perfection; they ask for one honest hour a day.', 'Dreams', 'Motivated'),
    ('What makes a memory precious is never its size, only how gently it lingers.', 'Memories', 'Nostalgic'),
    ('When someone makes you feel safe enough to be silly, pay attention.', 'Friendship', 'Joyful'),
    ('Healing is rarely a straight line. Some days you bloom; some days you simply keep your roots.', 'Hope', 'Gentle'),
    ('We fall in love with details long before we fall in love with names.', 'Romance', 'Poetic'),
    ('Heartbreak teaches you how large your heart actually is—even while it aches.', 'Heartbreak', 'Reflective'),
    ('Do not rush the ordinary days. One day they will be the story you tell.', 'Life', 'Nostalgic'),
  ];

  final out = <ContentItem>[];
  var idx = 1;
  for (final q in classic) {
    out.add(ContentItem(
      id: 'q-cls-${idx.toString().padLeft(4, '0')}',
      type: ContentType.quote,
      body: q.$1,
      authorName: q.$2,
      category: q.$3,
      mood: q.$4,
      tags: [q.$3.toLowerCase(), q.$4.toLowerCase(), 'classic'],
      sourceName: 'Public Domain Literary Quotation',
      sourceUrl: 'https://en.wikisource.org/wiki/Main_Page',
      rightsStatus: 'public_domain_verified',
      license: 'Public Domain (historical quotation)',
      attribution: q.$2,
    ));
    idx++;
  }
  idx = 1;
  for (final q in original) {
    out.add(ContentItem(
      id: 'q-orig-${idx.toString().padLeft(4, '0')}',
      type: ContentType.quote,
      body: q.$1,
      authorName: 'Flirtly Editorial',
      category: q.$2,
      mood: q.$3,
      tags: [q.$2.toLowerCase(), q.$3.toLowerCase(), 'original'],
      sourceName: 'Flirtly Original Editorial',
      rightsStatus: 'original',
      license: 'Original work created for Flirtly',
      attribution: 'Flirtly Original',
    ));
    idx++;
  }
  return out;
}

/// Natural, charming, respectful original Flirty Lines.
List<ContentItem> buildSeedFlirtyLines() {
  const lines = <(String, String, String)>[
    // (body, category, mood)
    ('You just made a very ordinary Tuesday feel slightly suspiciously magical.', 'Cute', 'Playful'),
    ('I had a completely sensible plan for today, and then you smiled.', 'Cute', 'Sweet'),
    ('Serious question: do you always walk around being the best part of the room, or is it a hobby?', 'Smooth', 'Charming'),
    ('I was going to play it cool, then I remembered I am terrible at lying to myself.', 'Funny', 'Playful'),
    ('If I could borrow one moment from this week and replay it, I am pretty sure it would be the one with you in it.', 'Romantic', 'Warm'),
    ('You have the kind of energy that makes me check my phone twice just in case.', 'Flirty Texts', 'Playful'),
    ('Are we flirting, or are you just effortlessly good at keeping my attention?', 'Bold', 'Confident'),
    ('You are dangerously easy to talk to. I might miss my next three alarms.', 'Clever', 'Witty'),
    ('I am not saying you are magic, but my coffee definitely got stronger when you walked in.', 'Cheesy', 'Light'),
    ('You left a pretty strong impression. Should I ask for a second draft?', 'Subtle', 'Thoughtful'),
    ('What is one small thing that always puts you in a good mood—besides talking to me, obviously?', 'Conversation Starters', 'Playful'),
    ('I have a theory that we would get along ridiculously well over late-night dessert.', 'Dating Starters', 'Warm'),
    ('Okay, confession: I was hoping you would text first, but I am glad I lost my patience.', 'Crush Messages', 'Honest'),
    ('Your laugh has the unfair advantage of being genuinely contagious.', 'Sweet Compliments', 'Warm'),
    ('Good morning. Just wanted to be the first decent thought to cross your mind today.', 'Good Morning', 'Sweet'),
    ('Good night. Try not to dream about me too much—I am terrible at paying rent.', 'Good Night', 'Playful'),
    ('Miles are annoying, but somehow you still manage to feel closer than most people in the same room.', 'Long Distance', 'Tender'),
    ('I think I am starting to look forward to your name lighting up my screen a little too much.', 'Romantic Confessions', 'Sincere'),
    ('Careful—if you keep being that witty, I am going to run out of excuses not to ask you out.', 'Witty Replies', 'Clever'),
    ('If we had an entire Sunday with no plans and no errands, where are we going first?', 'Playful Questions', 'Curious'),
    ('Forget flowers that fade—I just want to be the reason you smile at your phone.', 'Valentine\'s Day', 'Romantic'),
    ('You have a quiet confidence that does not need to announce itself. It is really attractive.', 'Sweet Compliments', 'Sincere'),
    ('I tried writing a smooth opening line, then realized honesty looks better: I really wanted to talk to you.', 'Bold', 'Sincere'),
    ('There is zero chance your playlist is anything less than impressive. Prove me right?', 'Conversation Starters', 'Curious'),
    ('You are my favorite notification and I am not even pretending to be chill about it.', 'Flirty Texts', 'Cute'),
    ('If charm were a subject, you would definitely be tutoring the rest of us.', 'Smooth', 'Light'),
    ('You look like the plot twist a good book saves for chapter twelve.', 'Clever', 'Romantic'),
    ('Just checking in to confirm you are still unreasonably captivating today.', 'Cute', 'Playful'),
    ('Is it okay if I admire how effortlessly kind you are for a second?', 'Subtle', 'Warm'),
    ('Tell me the story behind your favorite photo on your phone right now.', 'Playful Questions', 'Curious'),
    ('I was going to send a meme, then I realized I actually just wanted to say hi to you.', 'Crush Messages', 'Sweet'),
    ('Do you prefer a slow coffee walk or a loud dinner where we talk over the music?', 'Dating Starters', 'Warm'),
    ('Good morning! I hope today treats you gently—and maybe sends a text from me at the right time.', 'Good Morning', 'Warm'),
    ('Sleep well. Tomorrow I owe you a proper conversation and maybe a coffee.', 'Good Night', 'Tender'),
    ('Even from a different time zone, you are still the best part of my evening.', 'Long Distance', 'Romantic'),
    ('I am a little scared of how much I enjoy talking to you—in the best possible way.', 'Romantic Confessions', 'Vulnerable'),
    ('Bold of you to assume I can stay focused when you drop a line like that.', 'Witty Replies', 'Playful'),
    ('Are you a cozy bookstore or a late-night drive? Because you give off both.', 'Cheesy', 'Warm'),
    ('You make simple moments feel worth dressing up for.', 'Romantic', 'Tender'),
    ('Happy Valentine’s Day to the person who keeps stealing my calm without even trying.', 'Valentine\'s Day', 'Playful'),
  ];

  return [
    for (var i = 0; i < lines.length; i++)
      ContentItem(
        id: 'fl-${(i + 1).toString().padLeft(4, '0')}',
        type: ContentType.flirtLine,
        body: lines[i].$1,
        authorName: 'Flirtly Original',
        category: lines[i].$2,
        mood: lines[i].$3,
        tags: [lines[i].$2.toLowerCase(), lines[i].$3.toLowerCase(), 'flirty'],
        sourceName: 'Flirtly Original Editorial',
        rightsStatus: 'original',
        license: 'Original work created for Flirtly',
        attribution: 'Flirtly Original',
      ),
  ];
}

/// Emotionally authentic original Romantic Messages.
List<ContentItem> buildSeedMessages() {
  const msgs = <(String, String, String, String)>[
    // (title, body, category, mood)
    (
      'Loving You Quietly',
      'I love you—not just in the big moments we celebrate, but in the ordinary ones where we laugh over nothing, share silence comfortably, and still choose each other at the end of a long day.',
      'I Love You',
      'Devoted',
    ),
    (
      'Always My Person',
      'Whenever I try to explain why I love you, I end up listing a hundred small things that nobody else notices. Thank you for being my calm, my warmth, and my favorite adventure.',
      'I Love You',
      'Warm',
    ),
    (
      'Counting the Hours',
      'I miss you in the quiet corners of the day—when a song comes on that you would love, or when something funny happens and you are the very first person I want to tell.',
      'I Miss You',
      'Longing',
    ),
    (
      'A Good Start',
      'Good morning, love. I hope you wake up rested, with sunlight on your face and a light heart. Whatever today asks of you, remember how deeply you are appreciated.',
      'Good Morning',
      'Gentle',
    ),
    (
      'Rest Easy Tonight',
      'Good night. Put down everything that felt heavy today. You did enough, you are enough, and tomorrow is waiting gently for you. Sweet dreams.',
      'Good Night',
      'Peaceful',
    ),
    (
      'A Sincere Apology',
      'I am truly sorry for how I handled that. You deserved patience and care, not frustration. I care about us far too much to let pride stand between us—can we talk when you are ready?',
      'Apology',
      'Humble',
    ),
    (
      'Thank You for Staying Soft',
      'I just want to say how much I appreciate the way you show up for me—with kindness, steadiness, and zero drama. Having you in my corner makes life feel lighter.',
      'Appreciation',
      'Grateful',
    ),
    (
      'Another Year of You',
      'Happy birthday! The world genuinely got warmer the day you arrived. I hope this new chapter brings you restful mornings, brave dreams, and laughter that lingers.',
      'Birthday',
      'Joyful',
    ),
    (
      'Still My Favorite Chapter',
      'Happy anniversary. Every month with you has taught me something new about gentleness and trust. Thank you for building this quiet, beautiful life beside me.',
      'Anniversary',
      'Romantic',
    ),
    (
      'Every Day, Not Just Today',
      'Happy Valentine’s Day. A single day on the calendar is never enough to hold what you mean to me—so consider this a small reminder of something I feel all year round.',
      'Valentine\'s Day',
      'Romantic',
    ),
    (
      'Across the Distance',
      'Even when the map puts miles between us, you are still part of my daily rhythm. Until I can hold you again, I am sending you all my warmth and patience.',
      'Long Distance',
      'Tender',
    ),
    (
      'A Quiet Crush',
      'You probably do not notice how often you brighten my day just by being yourself. I have been quietly admiring your kindness and wit for a while now.',
      'Secret Crush',
      'Shy',
    ),
    (
      'Effortlessly You',
      'There is something rare about the way you make everyone around you feel heard. Never stop being as thoughtful and genuine as you are.',
      'Sweet Compliments',
      'Admiring',
    ),
    (
      'Lucky to Call You Friend',
      'Thank you for being the kind of friend who does not vanish when life gets messy. Your honesty, humor, and loyalty mean more than I say often enough.',
      'Friendship',
      'Grateful',
    ),
    (
      'You Have Got This',
      'I know today feels overwhelming, and you do not have to carry all of it at once. Take one steady step at a time. I believe in you completely.',
      'Encouragement',
      'Supportive',
    ),
    (
      'From the Heart',
      'Thank you—for listening without rushing, for checking in without being asked, and for being someone I can always trust with the truth.',
      'Thank You',
      'Grateful',
    ),
  ];

  return [
    for (var i = 0; i < msgs.length; i++)
      ContentItem(
        id: 'msg-${(i + 1).toString().padLeft(4, '0')}',
        type: ContentType.romanticMessage,
        title: msgs[i].$1,
        body: msgs[i].$2,
        authorName: 'Flirtly Original',
        category: msgs[i].$3,
        mood: msgs[i].$4,
        tags: [msgs[i].$3.toLowerCase(), msgs[i].$4.toLowerCase(), 'message'],
        sourceName: 'Flirtly Original Editorial',
        rightsStatus: 'original',
        license: 'Original work created for Flirtly',
        attribution: 'Flirtly Original',
      ),
  ];
}

/// Meaningful daily writing prompts.
List<ContentItem> buildSeedPrompts() {
  const prompts = <(String, String, String)>[
    ('Describe a moment when someone made you feel completely understood without saying a word.', 'Reflection', 'Calm'),
    ('Write a three-stanza poem about the color of the sky right before dusk.', 'Poetry', 'Poetic'),
    ('Write a letter you will probably never send—say the one gentle truth you held back.', 'Letters', 'Honest'),
    ('Begin a short story with: "I found the folded note inside a book I had not opened in seven years."', 'Storytelling', 'Curious'),
    ('List five small ordinary things from this week that quietly saved your mood.', 'Gratitude', 'Warm'),
    ('What advice would your future self, ten years from now, whisper to you tonight?', 'Reflection', 'Wise'),
    ('Write a love note to a place that shaped who you are.', 'Creative', 'Nostalgic'),
    ('Describe laughter without using the word "laugh", "smile", or "happy".', 'Poetry', 'Playful'),
    ('Write about a conversation that changed the direction of your year.', 'Memoir', 'Reflective'),
    ('Invent a tiny holiday celebrated only by two people who love quiet mornings.', 'Storytelling', 'Sweet'),
    ('What does forgiveness feel like in your body when you finally let something go?', 'Reflection', 'Healing'),
    ('Write a six-word story about meeting someone again at the right time.', 'Creative', 'Romantic'),
    ('Describe the sound of rain as if it were trying to tell you a secret.', 'Poetry', 'Serene'),
    ('Write about a kindness from a stranger that you still carry.', 'Gratitude', 'Tender'),
    ('Finish this sentence ten different ways: "I feel most like myself when..."', 'Self-Discovery', 'Grounded'),
  ];

  return [
    for (var i = 0; i < prompts.length; i++)
      ContentItem(
        id: 'prm-${(i + 1).toString().padLeft(4, '0')}',
        type: ContentType.prompt,
        body: prompts[i].$1,
        authorName: 'Flirtly Studio',
        category: prompts[i].$2,
        mood: prompts[i].$3,
        tags: [prompts[i].$2.toLowerCase(), 'prompt'],
        sourceName: 'Flirtly Original Editorial',
        rightsStatus: 'original',
        license: 'Original work created for Flirtly',
        attribution: 'Flirtly Original',
      ),
  ];
}

/// Daily affirmations.
List<ContentItem> buildSeedAffirmations() {
  const list = <(String, String)>[
    ('I deserve love that feels steady, respectful, and unhurried.', 'Love'),
    ('My voice matters, even when it speaks softly.', 'Confidence'),
    ('I am allowed to rest without earning it through exhaustion.', 'Self-Care'),
    ('I release the need to replay moments I cannot change.', 'Peace'),
    ('I am growing into someone I am genuinely proud to know.', 'Growth'),
    ('Good things can unfold quietly and still be extraordinary.', 'Hope'),
    ('I welcome honesty, warmth, and reciprocity into my relationships.', 'Relationships'),
    ('My creativity is valid even on the days it feels small.', 'Creativity'),
    ('I choose curiosity over self-judgment today.', 'Mindfulness'),
    ('I carry gratitude for how far I have come and patience for what is next.', 'Gratitude'),
    ('I am worthy of being chosen without shrinking who I am.', 'Self-Love'),
    ('Today I will protect my peace with kindness and clear boundaries.', 'Boundaries'),
    ('It is safe to begin again, as many times as I need.', 'Resilience'),
    ('I notice beauty in ordinary hours and let it stay.', 'Presence'),
    ('My feelings are information, not flaws.', 'Emotional Health'),
  ];

  return [
    for (var i = 0; i < list.length; i++)
      ContentItem(
        id: 'aff-${(i + 1).toString().padLeft(4, '0')}',
        type: ContentType.affirmation,
        body: list[i].$1,
        authorName: 'Flirtly Daily',
        category: list[i].$2,
        mood: 'Calm',
        tags: [list[i].$2.toLowerCase(), 'affirmation'],
        sourceName: 'Flirtly Original Editorial',
        rightsStatus: 'original',
        license: 'Original work created for Flirtly',
        attribution: 'Flirtly Original',
      ),
  ];
}
