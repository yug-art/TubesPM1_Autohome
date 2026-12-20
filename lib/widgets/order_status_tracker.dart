import 'package:flutter/material.dart';

import '../models/pesanan.dart';
import '../utils/constants.dart';

/// Indikator progres visual 4 tahap untuk status pesanan montir.
class OrderStatusTracker extends StatelessWidget {
  final String currentStatus;

  const OrderStatusTracker({super.key, required this.currentStatus});

  @override
  Widget build(BuildContext context) {
    const steps = Pesanan.semuaStatus;
    final activeIndex = steps.indexOf(currentStatus);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: List.generate(steps.length * 2 - 1, (index) {
          if (index.isOdd) {
            final stepBefore = index ~/ 2;
            final isPassed = stepBefore < activeIndex;
            return Expanded(
              child: Container(
                height: 3,
                color: isPassed ? kAutoBlue : Colors.grey.shade300,
              ),
            );
          }

          final stepIndex = index ~/ 2;
          final isCompleted = stepIndex <= activeIndex;
          final isCurrent = stepIndex == activeIndex;

          return Column(
            children: [
              CircleAvatar(
                radius: isCurrent ? 14 : 11,
                backgroundColor: isCompleted ? kAutoBlue : Colors.grey.shade300,
                child: Icon(
                  isCompleted ? Icons.check : Icons.circle,
                  size: isCurrent ? 15 : 10,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                width: 64,
                child: Text(
                  _shortLabel(steps[stepIndex]),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                    color: isCompleted ? kAutoBlue : Colors.grey,
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  String _shortLabel(String status) {
    switch (status) {
      case 'menunggu':
        return 'Menunggu';
      case 'diproses':
        return 'Diproses';
      case 'dalam_perjalanan':
        return 'Montir OTW';
      case 'selesai':
        return 'Selesai';
      default:
        return status;
    }
  }
}
