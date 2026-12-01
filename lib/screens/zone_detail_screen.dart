// OWNER: Hilman — Zone Detail screen, Check in / Check out, Delete dialog, E1 Favourites.
import 'package:flutter/material.dart';

import '../models/study_zone.dart';
import '../theme/app_theme.dart';
import '../widgets/free_seats_chip.dart';
import 'zone_form_screen.dart';

class ZoneDetailScreen extends StatefulWidget {
  final StudyZone zone;
  final ValueChanged<StudyZone>? onUpdate;
  final ValueChanged<StudyZone>? onDelete;

  const ZoneDetailScreen({
    super.key,
    required this.zone,
    this.onUpdate,
    this.onDelete,
  });

  @override
  State<ZoneDetailScreen> createState() => _ZoneDetailScreenState();
}

class _ZoneDetailScreenState extends State<ZoneDetailScreen> {
  late StudyZone _zone;

  @override
  void initState() {
    super.initState();
    _zone = widget.zone;
  }

  Color get _statusColor {
    if (_zone.freeSeats <= 0) return SeatColors.full;
    if (_zone.freeSeats * 10 < _zone.capacity * 3) return SeatColors.low;
    return SeatColors.plenty;
  }

  void _checkIn() {
    if (_zone.inUse < _zone.capacity) {
      setState(() => _zone.inUse += 1);
      widget.onUpdate?.call(_zone);
    }
  }

  void _checkOut() {
    if (_zone.inUse > 0) {
      setState(() => _zone.inUse -= 1);
      widget.onUpdate?.call(_zone);
    }
  }

  void _toggleFavourite() {
    setState(() => _zone.isFavourite = !_zone.isFavourite);
    widget.onUpdate?.call(_zone);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _zone.isFavourite
                ? 'Added ${_zone.zone} to Saved'
                : 'Removed ${_zone.zone} from Saved',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _editZone() async {
    final updated = await Navigator.push<StudyZone>(
      context,
      MaterialPageRoute(builder: (_) => ZoneFormScreen(zone: _zone)),
    );

    if (updated != null) {
      setState(() {
        _zone.zone = updated.zone;
        _zone.type = updated.type;
        _zone.capacity = updated.capacity;
        _zone.inUse = updated.inUse;
        _zone.level = updated.level;
        _zone.isFavourite = updated.isFavourite;
      });
      widget.onUpdate?.call(_zone);
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete study zone?'),
        content: Text(
          'Are you sure you want to remove "${_zone.zone}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      widget.onDelete?.call(_zone);
      Navigator.pop(context, 'delete');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isFull = _zone.inUse >= _zone.capacity;
    final isEmpty = _zone.inUse <= 0;
    final occupancy = _zone.capacity > 0 ? _zone.inUse / _zone.capacity : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(_zone.zone),
        actions: [
          IconButton(
            icon: Icon(
              _zone.isFavourite ? Icons.bookmark : Icons.bookmark_border,
              color: _zone.isFavourite ? theme.colorScheme.primary : null,
            ),
            tooltip: _zone.isFavourite ? 'Remove from Saved' : 'Save zone',
            onPressed: _toggleFavourite,
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit zone',
            onPressed: _editZone,
          ),
          IconButton(
            icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
            tooltip: 'Delete zone',
            onPressed: _confirmDelete,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header Card with FreeSeatsChip (Core item 7)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _zone.zone,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_zone.type} · ${_zone.level}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      FreeSeatsChip(zone: _zone),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: occupancy.clamp(0.0, 1.0),
                      minHeight: 10,
                      color: _statusColor,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_zone.inUse} of ${_zone.capacity} seats in use',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        '${(occupancy * 100).round()}% occupied',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: _statusColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Check in / Check out Controls (Topic Twist + Update of CRUD)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Live Seat Tracker',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isFull
                        ? 'This zone is currently full. Check out a seat when someone leaves.'
                        : 'Update live occupancy when you take or leave a seat.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: isEmpty ? null : _checkOut,
                          icon: const Icon(Icons.logout),
                          label: const Text('Check out'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: isFull ? null : _checkIn,
                          icon: const Icon(Icons.login),
                          label: Text(isFull ? 'Full' : 'Check in'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Zone Information Card
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: const Text('Zone type'),
                  trailing: Text(
                    _zone.type,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.layers_outlined),
                  title: const Text('Floor / Level'),
                  trailing: Text(
                    _zone.level,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.event_seat_outlined),
                  title: const Text('Total capacity'),
                  trailing: Text(
                    '${_zone.capacity} seats',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.people_outline),
                  title: const Text('Currently in use'),
                  trailing: Text(
                    '${_zone.inUse} seats',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.check_circle_outline),
                  title: const Text('Free seats'),
                  trailing: Text(
                    '${_zone.freeSeats} seats',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: _statusColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}