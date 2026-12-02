class ServiceHistorySummary {
  final int completed;
  final int pending;
  final int cancelled;

  const ServiceHistorySummary({
    this.completed = 0,
    this.pending = 0,
    this.cancelled = 0,
  });

  factory ServiceHistorySummary.fromData(dynamic rawData) {
    if (rawData == null) return const ServiceHistorySummary();

    // 1. If backend returns a map of status counts
    if (rawData is Map<String, dynamic>) {
      final map = rawData['data'] is Map<String, dynamic>
          ? rawData['data'] as Map<String, dynamic>
          : rawData;

      if (map['completed'] != null || map['completed_count'] != null || map['pending'] != null) {
        int parseCount(dynamic val) {
          if (val == null) return 0;
          if (val is int) return val;
          return int.tryParse(val.toString()) ?? 0;
        }

        return ServiceHistorySummary(
          completed: parseCount(map['completed'] ?? map['completed_count'] ?? map['completed_service']),
          pending: parseCount(map['pending'] ?? map['pending_count'] ?? map['ongoing'] ?? map['pending_requests']),
          cancelled: parseCount(map['cancelled'] ?? map['cancelled_count'] ?? map['cancelled_requests']),
        );
      }
    }

    // 2. If backend returns a list of bookings/services: count by status
    List<dynamic>? list;
    if (rawData is List) {
      list = rawData;
    } else if (rawData is Map<String, dynamic>) {
      if (rawData['data'] is List) {
        list = rawData['data'] as List<dynamic>;
      } else if (rawData['bookings'] is List) {
        list = rawData['bookings'] as List<dynamic>;
      } else if (rawData['history'] is List) {
        list = rawData['history'] as List<dynamic>;
      }
    }

    if (list != null) {
      int comp = 0;
      int pend = 0;
      int canc = 0;

      for (final item in list) {
        if (item is Map) {
          final status = (item['status'] ?? item['booking_status'] ?? '').toString().toLowerCase().trim();
          if (status == 'completed' || status == 'complete' || status == 'finished') {
            comp++;
          } else if (status == 'cancelled' || status == 'canceled' || status == 'rejected') {
            canc++;
          } else if (status == 'pending' || status == 'ongoing' || status == 'in_progress' || status == 'active') {
            pend++;
          }
        }
      }

      return ServiceHistorySummary(
        completed: comp,
        pending: pend,
        cancelled: canc,
      );
    }

    return const ServiceHistorySummary();
  }
}
