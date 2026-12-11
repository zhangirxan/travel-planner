import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../destination.dart';
import 'city_photo.dart';

// a tall app bar with the city photo that shrinks to a normal one on scroll
class PhotoAppBar extends StatelessWidget {
  const PhotoAppBar({
    super.key,
    required this.place,
    required this.title,
    this.actions,
  });

  final Destination place;
  final String title;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      expandedHeight: 240,
      // white text and icons in both themes, so the bar stays dark when
      // collapsed: in the light theme it was white on mint, unreadable
      foregroundColor: Colors.white,
      backgroundColor: const Color(0xFF17322E),
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      actions: actions,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          title,
          style: const TextStyle(color: Colors.white),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            CityPhoto.cover(place),
            // dark at the top and the bottom: white text is readable on any photo
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black45, Colors.transparent, Colors.black87],
                  stops: [0, 0.4, 1],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
