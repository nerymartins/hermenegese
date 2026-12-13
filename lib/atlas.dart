import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'inflate.dart';
import 'library.dart';

class BiblePlace {
  BiblePlace(List row)
    : name = row[0] as String,
      originalName = row[1] as String,
      parent = row[2] as String,
      point = (row[3] as List).isEmpty
          ? null
          : Offset(
              (row[3][1] as num).toDouble(),
              (row[3][0] as num).toDouble(),
            ),
      approximate = row[4] as bool,
      references = List<String>.from(row[5] as List);

  final String name, originalName, parent;
  final Offset? point;
  final bool approximate;
  final List<String> references;
  late final String searchKey = normalize('$name $originalName $parent');
}

class AtlasData {
  AtlasData(Map<String, dynamic> source)
    : places = (source['places'] as List)
          .cast<List>()
          .map(BiblePlace.new)
          .toList(),
      land = [
        for (final polygon in (source['land'] as List).cast<List>())
          [
            for (final ring in polygon.cast<List>())
              [
                for (final point in ring.cast<List>())
                  Offset(
                    (point.first as num).toDouble(),
                    (point.last as num).toDouble(),
                  ),
              ],
          ],
      ];

  final List<BiblePlace> places;
  final List<List<List<Offset>>> land;
}

Future<AtlasData> loadAtlas() async {
  final bytes = await rootBundle.load('assets/corpora/atlas.json.gz');
  final decoded = jsonDecode(
    utf8.decode(
      gunzipBytes(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      ),
    ),
  );
  return AtlasData(decoded as Map<String, dynamic>);
}

class AtlasDialog extends StatefulWidget {
  const AtlasDialog({super.key, required this.data, this.currentReference});

  final AtlasData data;
  final String? currentReference;

  @override
  State<AtlasDialog> createState() => _AtlasDialogState();
}

class _AtlasDialogState extends State<AtlasDialog> {
  final transform = TransformationController();
  String filter = '';
  bool onlyCurrent = false;
  BiblePlace? selected;
  static const region = Rect.fromLTRB(-14, 17, 64, 53);

  @override
  void dispose() {
    transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final needle = normalize(filter);
    final places = widget.data.places
        .where(
          (place) =>
              place.searchKey.contains(needle) &&
              (!onlyCurrent ||
                  place.references.any(
                    (ref) => normalize(ref) == widget.currentReference,
                  )),
        )
        .toList();
    final displayed = places
        .where((place) => place.point != null && region.contains(place.point!))
        .toList();
    return AlertDialog(
      title: const Text('Atlas bíblico'),
      content: SizedBox(
        width: 820,
        height: 575,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Pesquisar lugar',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() {
                filter = value;
                selected = null;
              }),
            ),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (widget.currentReference != null)
                  FilterChip(
                    label: const Text('Lugares do versículo atual'),
                    selected: onlyCurrent,
                    onSelected: (value) => setState(() {
                      onlyCurrent = value;
                      selected = null;
                    }),
                  ),
                TextButton(
                  onPressed: () => transform.value = Matrix4.identity(),
                  child: const Text('Restaurar mapa'),
                ),
              ],
            ),
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LayoutBuilder(
                  builder: (context, dimensions) {
                    final size = Size(
                      dimensions.maxWidth,
                      dimensions.maxHeight,
                    );
                    return InteractiveViewer(
                      transformationController: transform,
                      maxScale: 9,
                      child: GestureDetector(
                        onTapUp: (details) {
                          BiblePlace? nearest;
                          var best = 12.0 / transform.value.getMaxScaleOnAxis();
                          for (final place in displayed) {
                            final distance =
                                (_project(place.point!, region, size) -
                                        details.localPosition)
                                    .distance;
                            if (distance < best) {
                              nearest = place;
                              best = distance;
                            }
                          }
                          if (nearest != null)
                            setState(() => selected = nearest);
                        },
                        child: CustomPaint(
                          size: size,
                          painter: _AtlasPainter(
                            widget.data.land,
                            displayed,
                            selected,
                            region,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              flex: 2,
              child: ListView(
                children: [
                  if (selected case final place?) ...[
                    ListTile(
                      dense: true,
                      title: Text(
                        place.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        place.point == null
                            ? 'Localização indisponível'
                            : '${place.point!.dy.toStringAsFixed(3)}°, ${place.point!.dx.toStringAsFixed(3)}°'
                                  '${place.approximate ? ' · localização aproximada' : ''}',
                      ),
                      trailing: IconButton(
                        tooltip: 'Limpar seleção',
                        onPressed: () => setState(() => selected = null),
                        icon: const Icon(Icons.close),
                      ),
                    ),
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final ref in place.references)
                          ActionChip(
                            label: Text(ref),
                            onPressed: () => Navigator.pop(context, ref),
                          ),
                      ],
                    ),
                  ] else ...[
                    Text(
                      '${places.length} lugares · ${displayed.length} no mapa',
                    ),
                    for (final place in places.take(60))
                      ListTile(
                        dense: true,
                        title: Text(place.name),
                        subtitle: place.parent.isEmpty
                            ? null
                            : Text(place.parent),
                        onTap: () => setState(() => selected = place),
                      ),
                    if (places.length > 60)
                      const Text('Use a busca para localizar mais lugares.'),
                  ],
                ],
              ),
            ),
            const Text('OpenBible.info · CC BY · mapa-base Natural Earth'),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fechar'),
        ),
      ],
    );
  }
}

Offset _project(Offset point, Rect region, Size size) => Offset(
  (point.dx - region.left) * size.width / region.width,
  (region.bottom - point.dy) * size.height / region.height,
);

class _AtlasPainter extends CustomPainter {
  const _AtlasPainter(this.land, this.places, this.selected, this.region);
  final List<List<List<Offset>>> land;
  final List<BiblePlace> places;
  final BiblePlace? selected;
  final Rect region;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = Offset.zero & size;
    canvas.clipRect(frame);
    canvas.drawRect(frame, Paint()..color = const Color(0xffcee5ed));
    final ground = Paint()..color = const Color(0xfff1e7c9);
    for (final polygon in land) {
      final path = Path()..fillType = PathFillType.evenOdd;
      for (final ring in polygon) {
        path.addPolygon(
          ring.map((point) => _project(point, region, size)).toList(),
          true,
        );
      }
      canvas.drawPath(path, ground);
    }
    final marker = Paint()..color = const Color(0xb9146159);
    for (final place in places) {
      canvas.drawCircle(
        _project(place.point!, region, size),
        place.approximate ? 2 : 2.8,
        marker,
      );
    }
    if (selected?.point case final point? when region.contains(point)) {
      canvas.drawCircle(
        _project(point, region, size),
        6,
        Paint()..color = const Color(0xffb03431),
      );
    }
  }

  @override
  bool shouldRepaint(_AtlasPainter oldDelegate) =>
      oldDelegate.land != land ||
      oldDelegate.places != places ||
      oldDelegate.selected != selected;
}
