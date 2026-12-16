import 'dart:ui';

import 'package:card_chaos/game/geo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('aucun chevauchement de 2 à 8 joueurs, portrait et paysage', () {
    const sizes = [
      Size(360, 640),
      Size(393, 851),
      Size(411, 914),
      Size(412, 732),
      Size(480, 1040),
      Size(800, 1280),
      Size(560, 900),
      Size(860, 1440),
      Size(720, 1366),
      Size(1080, 1920),
      Size(1440, 2560),
      Size(1440, 3440),
    ];
    final bad = <String>[];
    for (final base in sizes) {
      for (final s in [base, base.flipped]) {
        for (var n = 2; n <= 8; n++) {
          for (final me in [0, n - 1, -1]) {
            final g = TableGeo(s, seats: n, me: me, top: s.height > s.width ? 28 : 0, bottom: 8);
            final screen = Offset.zero & s;
            final boxes = {
              for (var i = 0; i < n; i++)
                if (i != me) 'siège$i': g.seatRects[i],
              'pile': g.pile, 'pioche': g.deck, 'main': g.hand, 'actions': g.actions, 'moi': g.meBox, 'tri': g.sort, //
              if (g.wide) 'menu': const Rect.fromLTWH(0, 0, 52, 52),
              if (g.wide) 'outils': Rect.fromLTWH(s.width - 52, 0, 52, 52),
            };
            final l = boxes.entries.toList();
            for (var i = 0; i < l.length; i++) {
              final inside = screen.inflate(.5).intersect(l[i].value) == l[i].value;
              if (!inside) bad.add('$s n=$n me=$me ${l[i].key} hors écran ${l[i].value}');
              for (var j = i + 1; j < l.length; j++) {
                if (l[i].value.deflate(1).overlaps(l[j].value.deflate(1))) {
                  bad.add('$s n=$n me=$me ${l[i].key}/${l[j].key}');
                }
              }
            }
            if (g.pileW < 38) bad.add('$s n=$n me=$me pile trop petite ${g.pileW}');
          }
        }
      }
    }
    expect(bad, isEmpty, reason: '${bad.length}\n${bad.take(40).join('\n')}');
  });
}
