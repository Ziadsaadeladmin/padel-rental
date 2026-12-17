import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/models.dart';
import '../data/store_service.dart';
import '../theme.dart';
import 'brand.dart';
import 'skeletons.dart';
import 'ticket.dart';

const currency = 'EGP';

String money(double value) =>
    '${NumberFormat('#,##0.##').format(value)} $currency';
String formatDate(DateTime d) => DateFormat('d MMM yyyy').format(d);
String formatDateTime(DateTime d) => DateFormat('d MMM yyyy, HH:mm').format(d);
String formatDay(DateTime d) => DateFormat('EEE d MMM').format(d);
String plural(int n, String one) => '$n $one${n == 1 ? '' : 's'}';

String errorText(Object error) {
  if (error is StoreException) return error.message;
  if (error is FirebaseException) {
    return switch (error.code) {
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' => 'Email or password is incorrect.',
      'email-already-in-use' =>
        'This email already has an account. Log in instead.',
      'weak-password' => 'Use a longer password, at least 6 characters.',
      'invalid-email' => 'That email address is not valid.',
      'too-many-requests' =>
        'Too many attempts. Wait a few minutes and try again.',
      'network-request-failed' ||
      'unavailable' => 'No connection. Check your internet and try again.',
      'permission-denied' => 'Your account is not allowed to do this.',
      _ => 'Something went wrong. Try again.',
    };
  }
  return 'Something went wrong. Try again.';
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: ButtonLabel(action),
          ),
        ],
      ),
    ) ??
    false;

/// Runs [onPressed], showing progress and turning failures into a message.
class AsyncButton extends StatefulWidget {
  const AsyncButton({super.key, required this.label, required this.onPressed});

  final String label;
  final Future<void> Function()? onPressed;

  @override
  State<AsyncButton> createState() => _AsyncButtonState();
}

class _AsyncButtonState extends State<AsyncButton> {
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    try {
      await widget.onPressed!();
    } catch (e) {
      if (mounted) showMessage(context, errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: _busy || widget.onPressed == null ? null : _run,
    child: _busy
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          )
        : ButtonLabel(widget.label),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: const BoxDecoration(
              color: AppColors.tint,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 40, color: AppColors.cobalt),
          ),
          const SizedBox(height: 20),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    ),
  );
}

/// Keeps content readable on tablets and wide windows.
class ContentWidth extends StatelessWidget {
  const ContentWidth({
    super.key,
    required this.child,
    this.maxWidth = 720,
    this.shrinkHeight = false,
  });

  final Widget child;
  final double maxWidth;

  /// Take only the child's height instead of filling the space.
  final bool shrinkHeight;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    heightFactor: shrinkHeight ? 1 : null,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  static final _stepStyle = IconButton.styleFrom(
    backgroundColor: AppColors.tint,
    foregroundColor: AppColors.cobaltDeep,
    disabledBackgroundColor: AppColors.canvas,
    disabledForegroundColor: const Color(0xFF9AA3BC),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
  );

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton.filled(
        style: _stepStyle,
        tooltip: 'Less',
        onPressed: value > min ? () => onChanged(value - 1) : null,
        icon: const Icon(Icons.remove),
      ),
      SizedBox(
        width: 40,
        child: Text(
          '$value',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      IconButton.filled(
        style: _stepStyle,
        tooltip: 'More',
        onPressed: value < max ? () => onChanged(value + 1) : null,
        icon: const Icon(Icons.add),
      ),
    ],
  );
}

IconData categoryIcon(String name) {
  final n = name.toLowerCase();
  if (n.contains('racket')) return Icons.sports_tennis;
  if (n.contains('ball')) return Icons.sports_baseball;
  if (n.contains('shoe')) return Icons.directions_run;
  if (n.contains('bag')) return Icons.backpack;
  if (n.contains('cloth') || n.contains('shirt')) return Icons.checkroom;
  return Icons.category;
}

/// The photo if the owner gave one, otherwise the category's icon.
class EquipmentImage extends StatelessWidget {
  const EquipmentImage({
    super.key,
    required this.equipment,
    required this.categoryName,
    this.iconSize = 48,
  });

  final Equipment equipment;
  final String categoryName;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fallback = ColoredBox(
      color: scheme.primaryContainer,
      child: Center(
        child: Icon(
          categoryIcon(categoryName),
          size: iconSize,
          color: scheme.onPrimaryContainer,
        ),
      ),
    );
    if (equipment.imageUrl.isEmpty) return fallback;
    return Image.network(
      equipment.imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback,
      loadingBuilder: (_, child, progress) => progress == null
          ? child
          : const Shimmer(
              child: Bone(
                width: double.infinity,
                height: double.infinity,
                radius: 0,
              ),
            ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill(
    this.text, {
    super.key,
    this.color = AppColors.cobaltDeep,
    this.background = AppColors.tint,
  });

  const Pill.success(this.text, {super.key})
    : color = AppColors.success,
      background = AppColors.successTint;

  const Pill.danger(this.text, {super.key})
    : color = AppColors.danger,
      background = AppColors.dangerTint;

  const Pill.quiet(this.text, {super.key})
    : color = AppColors.muted,
      background = AppColors.canvas;

  final String text;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color),
    ),
  );
}

class StockPill extends StatelessWidget {
  const StockPill(this.equipment, {super.key});

  final Equipment equipment;

  @override
  Widget build(BuildContext context) => equipment.inStock
      ? Pill.success('${equipment.availableQuantity} available')
      : const Pill.danger('Out of stock');
}

class RentalCard extends StatelessWidget {
  const RentalCard({
    super.key,
    required this.rental,
    this.showCustomer = false,
    this.action,
  });

  final Rental rental;
  final bool showCustomer;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final days = plural(rental.days, 'day');
    final rentedAt = formatDateTime(rental.rentedAt);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Ticket(
        top: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    showCustomer ? rental.customerName : rentedAt,
                    style: text.titleMedium,
                  ),
                ),
                const SizedBox(width: 8),
                Headline(money(rental.total), size: 15),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              showCustomer ? '$days, rented $rentedAt' : 'Rented for $days',
              style: text.bodySmall,
            ),
            const SizedBox(height: 10),
            if (rental.isReturned)
              Pill.success('Returned ${formatDateTime(rental.returnedAt!)}')
            else if (rental.isOverdue)
              Pill.danger('Overdue since ${formatDateTime(rental.dueAt)}')
            else
              Pill('Due back ${formatDateTime(rental.dueAt)}'),
          ],
        ),
        bottom: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final item in rental.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text('${item.quantity} × ${item.name}'),
              ),
            if (action != null) ...[const SizedBox(height: 12), action!],
          ],
        ),
      ),
    );
  }
}

/// Subscribes once and covers loading and failure, so screens only describe
/// their data. Give it a new [key] to switch to a different stream.
class StreamView<T> extends StatefulWidget {
  const StreamView({
    super.key,
    required this.create,
    required this.builder,
    required this.loading,
  });

  final Stream<T> Function() create;

  /// Shown until the first data arrives, usually a skeleton.
  final Widget loading;
  final Widget Function(BuildContext context, T data) builder;

  @override
  State<StreamView<T>> createState() => _StreamViewState<T>();
}

class _StreamViewState<T> extends State<StreamView<T>> {
  late final Stream<T> _stream = widget.create();

  @override
  Widget build(BuildContext context) => StreamBuilder<T>(
    stream: _stream,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return EmptyState(
          icon: Icons.cloud_off,
          message: errorText(snapshot.error!),
        );
      }
      if (snapshot.connectionState == ConnectionState.waiting) {
        return widget.loading;
      }
      return widget.builder(context, snapshot.data as T);
    },
  );
}
