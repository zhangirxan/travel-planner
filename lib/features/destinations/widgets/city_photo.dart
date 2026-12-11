import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../destination.dart';
import '../photo_repository.dart';

// the city's photo; the fallback (the flag) shows while loading, offline,
// or when Wikipedia has no picture
class CityPhoto extends StatefulWidget {
  const CityPhoto(
    this.place, {
    super.key,
    required this.height,
    this.width = double.infinity,
    this.radius = 16,
    this.large = false,
    required this.fallback,
  });

  // a big header over the detail screens
  CityPhoto.header(Destination place, {Key? key})
    : this(
        place,
        key: key,
        height: 200,
        large: true,
        fallback: _FlagBox(place.flag),
      );

  // edge to edge, behind the PhotoAppBar
  CityPhoto.cover(Destination place, {Key? key})
    : this(
        place,
        key: key,
        height: double.infinity,
        radius: 0,
        large: true,
        fallback: _FlagBox(place.flag, radius: 0),
      );

  // a 48 px circle for list tiles
  CityPhoto.avatar(Destination place, {Key? key})
    : this(
        place,
        key: key,
        height: 48,
        width: 48,
        radius: 24,
        fallback: CircleAvatar(radius: 24, child: Text(place.flag)),
      );

  final Destination place;
  final double height;
  final double width;
  final double radius;
  final bool large;
  final Widget fallback;

  @override
  State<CityPhoto> createState() => _CityPhotoState();
}

class _CityPhotoState extends State<CityPhoto> {
  // set once: a rebuild must not ask Wikipedia again
  late Future<String?> _url;

  @override
  void initState() {
    super.initState();
    _url = _load();
  }

  // optional: screens in widget tests run without it and show the flag
  Future<String?> _load() =>
      context.read<PhotoRepository?>()?.photoFor(widget.place) ??
      Future.value();

  // a list reuses this State for another city (new search, other filter):
  // the old city's photo must not stay
  @override
  void didUpdateWidget(CityPhoto old) {
    super.didUpdateWidget(old);
    if (old.place.id != widget.place.id) _url = _load();
  }

  @override
  Widget build(BuildContext context) {
    final fallback = SizedBox(
      width: widget.width,
      height: widget.height,
      child: widget.fallback,
    );
    return FutureBuilder<String?>(
      future: _url,
      builder: (context, snapshot) {
        final url = snapshot.data;
        if (url == null) return fallback;
        return ClipRRect(
          borderRadius: BorderRadius.circular(widget.radius),
          child: Image.network(
            widget.large ? largePhoto(url) : url,
            width: widget.width,
            height: widget.height,
            fit: BoxFit.cover,
            semanticLabel: 'Photo of ${widget.place.name}',
            // the 960 px copy is missing for small originals: the 330 px one
            errorBuilder: (_, _, _) => widget.large
                ? Image.network(
                    url,
                    width: widget.width,
                    height: widget.height,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => fallback,
                  )
                : fallback,
          ),
        );
      },
    );
  }
}

class _FlagBox extends StatelessWidget {
  const _FlagBox(this.flag, {this.radius = 16});

  final String flag;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c.primary, c.tertiary],
        ),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Center(child: Text(flag, style: const TextStyle(fontSize: 64))),
    );
  }
}
