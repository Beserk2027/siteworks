import 'package:flutter_test/flutter_test.dart';
import 'package:hikaya/content.dart';

void main() {
  test('youtube ids from links', () {
    expect(youtubeId('dQw4w9WgXcQ'), 'dQw4w9WgXcQ');
    expect(youtubeId('https://www.youtube.com/watch?v=dQw4w9WgXcQ&t=3'), 'dQw4w9WgXcQ');
    expect(youtubeId('https://youtu.be/dQw4w9WgXcQ?si=x'), 'dQw4w9WgXcQ');
    expect(youtubeId('https://youtube.com/shorts/dQw4w9WgXcQ'), 'dQw4w9WgXcQ');
    expect(youtubeId('https://m.youtube.com/watch?v=dQw4w9WgXcQ'), 'dQw4w9WgXcQ');
    expect(youtubeId('https://vimeo.com/123'), isNull);
    expect(youtubeId('hello'), isNull);
  });

  test('catalog parsing skips broken entries', () {
    final s = parseCatalog({
      'series': [
        {'id': 'a', 'title': 'A', 'trailer': 'dQw4w9WgXcQ', 'genres': ['romance'], 'added': '2026-12-01'},
        {'id': 'b', 'title': 'B'},
        'junk',
        {'id': 'h', 'title': 'H', 'trailer': 'dQw4w9WgXcQ', 'hidden': true},
        {'id': 'c', 'title': 'C', 'free': [{'title': 'Ep 1', 'youtube': 'dQw4w9WgXcQ'}], 'mature': true, 'added': '2026-12-10', 'episodes': 30, 'buy_url': 'https://x'},
      ]
    });
    expect(s.map((e) => e.id), ['a', 'c']);
    expect(s[1].paidEpisodes, 29);
    expect(s[1].isPaid, isTrue);
    expect(s[1].poster, contains('dQw4w9WgXcQ'));
  });

  test('filtering hides mature content and sorts featured then newest', () {
    final all = [
      const Series(id: '1', title: 'Old love', genres: ['romance'], added: '2026-01-01', trailer: 'x'),
      const Series(id: '2', title: 'New love', genres: ['romance'], added: '2026-06-01', trailer: 'x'),
      const Series(id: '3', title: 'Dark', genres: ['horror'], mature: true, added: '2026-07-01', trailer: 'x'),
      const Series(id: '4', title: 'Star', genres: ['scifi'], featured: true, added: '2025-01-01', trailer: 'x'),
    ];
    expect(filterSeries(all).map((e) => e.id), ['4', '2', '1']);
    expect(filterSeries(all, showMature: true).map((e) => e.id), ['4', '3', '2', '1']);
    expect(filterSeries(all, genre: 'romance', query: 'new').map((e) => e.id), ['2']);
  });

  test('creator share', () {
    expect(creatorShare(10, commissionPct: 20), closeTo(7, 1e-9));
  });
}
