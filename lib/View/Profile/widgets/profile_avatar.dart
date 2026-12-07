import 'package:material_ui/material_ui.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.size, this.photo});

  final double size;
  final ImageProvider? photo;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.person_outline,
          color: colors.onSurfaceVariant,
          size: size * 0.44,
          semanticLabel: 'Profile photo placeholder',
        ),
      ),
    );
    final image = photo;

    return SizedBox.square(
      dimension: size,
      child: ClipOval(
        child: image == null
            ? placeholder
            : Image(
                image: image,
                fit: BoxFit.cover,
                semanticLabel: 'Profile photo',
                errorBuilder: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}
